/**
 * @description       : Handle Adyen Webhook Authorization Event
 * @author            : Ismail MALLEK
 * @group             : CELINE
 * @last modified on  : 02-10-2024
 * @last modified by  : Quentin Debauaudringhien
 **/
public with sharing class CEL_OMS_Adyen_Authorization_Event {
    /**
     * @description handle ReAuthorization
     * @author Foued ELGUENBRI | 12-20-2023
     * @param event
     **/
    public static void handleAuthorization(
        CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event,
        CEL_WRP007_PaymentNotificationResp webhookEvent
    ) {
        PaymentAuthorization authorization = CEL_DM008_PaymentAuthorization.getByGatewayRefNumberAndStatus(
            event.pspReference,
            CEL_OMS_Constants.PAYMENT_AUTH_STATUS_DRAFT
        );
        if (authorization != null) {
            Nebula.Logger.info('Handle Authorization Event for pspReference :' + event.pspReference);
            if (event.success == 'true') {
                reauthorizationCompleted(authorization, webhookEvent);
            } else {
                reauthorizationFailed(authorization, webhookEvent);
            }
        }
    }

    /**
     * @description reauthorization Completed
     * @author Foued ELGUENBRI | 12-20-2023
     * @param authorization
     * @param webhookEvent
     **/
    public static void reauthorizationCompleted(PaymentAuthorization authorization, CEL_WRP007_PaymentNotificationResp webhookEvent) {
        updateAuthorization(
            authorization,
            webhookEvent,
            CEL_OMS_Constants.PAYMENT_AUTH_STATUS_PROCESSED,
            CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_SUCCESSFUL,
            CEL_OMS_Constants.interaction_status_success
        );
        captureFailedPayments(authorization, webhookEvent);
    }

    /**
     * @description reauthorization Failed
     * @author Foued ELGUENBRI | 12-20-2023
     * @param authorization
     **/
    public static void reauthorizationFailed(PaymentAuthorization authorization, CEL_WRP007_PaymentNotificationResp webhookEvent) {
        updateAuthorization(
            authorization,
            webhookEvent,
            CEL_OMS_Constants.PAYMENT_AUTH_STATUS_FAILED,
            CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_FAILED,
            CEL_OMS_Constants.interaction_status_failed
        );

        CEL_OMS_Utils.createProcessException(
            'ReAuthorization Failed',
            'Payment',
            'High',
            'High',
            System.JSON.serializePretty(webhookEvent),
            authorization.OrderPaymentSummaryId,
            authorization.OrderPaymentSummary.OrderSummaryId,
            null
        );

        // Update fulfillment payment status
        CEL_OMS_Utils.updateFulfillmentPaymentStatus(authorization.GatewayRefNumber, CEL_OMS_Constants.captureStatus_captureFailed);
    }

    /**
     * @description update Authorization, create PaymentGatewayLog and update OrderPaymentSummary with success
     * @author Foued ELGUENBRI | 12-20-2023
     * @param paymentAutoriz
     * @param webhookEvent
     **/
    public static void updateAuthorization(
        PaymentAuthorization paymentAutoriz,
        CEL_WRP007_PaymentNotificationResp webhookEvent,
        String paymentAuthStatus,
        String orderPaymentSummaryReAuthStatus,
        String interactionStatus
    ) {
        Nebula.Logger.info('Update Payment Authorization With ' + paymentAuthStatus + ' Status : ' + paymentAutoriz.GatewayRefNumber);
        paymentAutoriz.Status = paymentAuthStatus;
        update paymentAutoriz;

        //Create Payment gateway log for re-auth completed
        PaymentGatewayLog pGLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
            paymentAutoriz.GatewayAuthCode,
            String.valueOf(paymentAutoriz.OrderPaymentSummaryId),
            String.valueOf(paymentAutoriz.PaymentGatewayId),
            CEL_OMS_Constants.interaction_type_authorization,
            interactionStatus,
            webhookEvent.notificationItems[0].NotificationRequestItem.pspReference, // GatewayRefNumber
            'Re-Auth ' + paymentAuthStatus,
            '',
            System.JSON.serializePretty(webhookEvent)
        );
        pGLog.ReferencedEntityId = paymentAutoriz.Id;

        insert pGLog;

        // Update re-auth status
        OrderPaymentSummary ops = [
            SELECT Id, cel_reauth_status__c
            FROM OrderPaymentSummary
            WHERE Id = :paymentAutoriz.OrderPaymentSummaryId
            LIMIT 1
        ];
        ops.cel_reauth_status__c = orderPaymentSummaryReAuthStatus;
        update ops;
    }

    /**
     * @description retry capture Failed Payments
     * @author Foued ELGUENBRI | 12-20-2023
     * @param paymentAutoriz
     * @param webhookEvent
     **/
    public static void captureFailedPayments(PaymentAuthorization paymentAutoriz, CEL_WRP007_PaymentNotificationResp webhookEvent) {
        //Get Payment from related OPS
        List<Payment> payments = CEL_DM017_Payment.getByOrderPaymentSummaryIdsAndStatus(paymentAutoriz.OrderPaymentSummaryId, 'Failed');

        if (payments.size() > 0) {
            for (Payment payment : payments) {
                FulfillmentOrder foRelated = CEL_PaymentNotification_REST_Endpoint.getFOFromPayment(payment);
                if (foRelated != null) {
                    adyenCapturePayment(foRelated);
                }
            }
        } else {
            Nebula.Logger.error('No Failed Capture Found!!');
        }
    }

    /**
     * @description adyen Capture Payment
     * @author Foued ELGUENBRI | 12-20-2023
     * @param foRelated
     **/
    public static void adyenCapturePayment(FulfillmentOrder foRelated) {
        try {
            Nebula.Logger.info('Start Capture After Re-Authorization');
            List<SObject> recordsToUpdate = new List<SObject>();

            // Store Old invoiceFO number on Invoice before removing it
            recordsToUpdate.add(new Invoice(Id = foRelated.InvoiceId, cel_related_fo__c = foRelated.Id));
            // Remove Invoice number from FO (to be able to generate a new one)
            foRelated.InvoiceId = null;
            recordsToUpdate.add(foRelated);
            if (recordsToUpdate.size() > 0)
                update recordsToUpdate;

            Nebula.Logger.info('Generate new Invoice for fulfillement');
            ConnectApi.FulfillmentOrderInvoiceInputRepresentation input = new ConnectApi.FulfillmentOrderInvoiceInputRepresentation();
            ConnectAPI.FulfillmentOrderInvoiceOutputRepresentation invoice = ConnectApi.FulfillmentOrder.createInvoice(foRelated.Id, input);

            ConnectApi.EnsureFundsAsyncInputRepresentation ensureFundsInput = new ConnectApi.EnsureFundsAsyncInputRepresentation();
            ensureFundsInput.invoiceId = invoice.invoiceId;
            Nebula.Logger.info('Capture - ensureFundsInput: ' + ensureFundsInput);

            ConnectApi.EnsureFundsAsyncOutputRepresentation result = ConnectAPI.OrderSummary.ensureFundsAsync(
                foRelated.OrderSummaryId,
                ensureFundsInput
            );
            CEL_OMS_Adyen_BackgroundOperation_Check.scheduleJob(foRelated.OrderSummaryId, foRelated.Id, result.backgroundOperationId);
            Nebula.Logger.info('Capture - ensureFundsAsync Result: ' + result);
            Nebula.Logger.info('Finishing Capture');
        } catch (Exception e) {
            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE,
                'Capture Failed after re-auth Adyen',
                e.getMessage() + ' ' + e.getStackTraceString(),
                FoRelated.Id,
                FoRelated.OrderSummaryId
            );
            insert processE;
        }
    }
}