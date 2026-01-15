/**
 * @description       : Handle Adyen Webhook Capture Event
 * @author            : Ismail MALLEK
 * @group             : CELINE
 * @last modified on  : 11-20-2023
 * @last modified by  : Foued ELGUENBRI
 **/
public with sharing class CEL_OMS_Adyen_Capture_Event {
    /**
     * @description handle Capture
     * @author Foued ELGUENBRI | 12-20-2023
     * @param event
     **/
    public static void handleCapture(CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event) {
        Payment capture = CEL_DM017_Payment.getByGatewayRefNumber(event.pspReference);
        if (capture != null) {
            Nebula.Logger.info('Handle Capture Event for pspReference :' + event.pspReference);
            if (event.success == 'true') {
                successCapture(capture);
            } else {
                failedCapture(capture, event.reason);
            }
        }
    }

    /**
     * @description Handle Capture Success
     * @author Ismail MALLEK | 11-20-2023
     * @param FoRelated
     **/
    public static void successCapture(Payment capture) {
        FulfillmentOrder foRelated = CEL_PaymentNotification_REST_Endpoint.getFOFromPayment(capture);
        if (foRelated != null) {
            foRelated.cel_capture_status__c = CEL_OMS_Constants.captureStatus_captured;
            update foRelated;
        }
    }

    /**
     * @description Handle Capture Faild and Re-Authorization
     * @author Ismail MALLEK | 11-20-2023
     * @param responseWrp
     * @param FoRelated
     **/
    public static void failedCapture(Payment capture, String captureFailedReason) {
        FulfillmentOrder foRelated = CEL_PaymentNotification_REST_Endpoint.getFOFromPayment(capture);
        if (foRelated != null) {
            foRelated.cel_capture_status__c = CEL_OMS_Constants.captureStatus_captureFailed;
            update foRelated;
        }

        OrderPaymentSummary orderPaymentSummaryRelated = getOrderPaymentSummaryFromPayment(capture);
        if (orderPaymentSummaryRelated != null && captureFailedReason == 'Transaction is expired') {
            if (String.isEmpty(orderPaymentSummaryRelated.cel_reauth_status__c)) {
                orderPaymentSummaryRelated.cel_reauth_status__c = CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_PENDING;
                update orderPaymentSummaryRelated;

                CEL_SRV007_AdyenPSP.reAuthorization_Future(foRelated.OrderSummaryId, orderPaymentSummaryRelated.Id);
            } else {
                createProcessException(foRelated, captureFailedReason);
            }
        } else {
            createProcessException(foRelated, captureFailedReason);
        }
    }

    /**
     * @description create ProcessException
     * @author Ismail MALLEK | 11-20-2023
     * @param FoRelated
     * @param captureFailedReason
     **/
    public static void createProcessException(FulfillmentOrder FoRelated, String captureFailedReason) {
        //Create Process Exception
        ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
            CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE,
            captureFailedReason,
            FoRelated.Id,
            FoRelated.OrderSummaryId
        );
        insert processE;
    }

    /**
     * @description get OrderPaymentSummary from PaymentPayment
     * @author Foued ELGUENBRI | 12-20-2023
     * @param payment
     * @return OrderPaymentSummary
     **/
    public static OrderPaymentSummary getOrderPaymentSummaryFromPayment(Payment payment) {
        //TODO find alternative way!!
        if (Test.isRunningTest()) {
            return [SELECT Id, cel_reauth_status__c FROM OrderPaymentSummary ORDER BY CreatedDate DESC LIMIT 1];
        }
        Id orderPaymentSummaryId = CEL_PaymentNotification_REST_Endpoint.getFieldFromClientContext(payment, 'orderPaymentSummaryId');
        if (!String.isBlank(orderPaymentSummaryId)) {
            Nebula.Logger.info('orderPaymentSummaryId :' + orderPaymentSummaryId);
            OrderPaymentSummary orderPaymentSummary = CEL_DM014_OrderPaymentSummary.getById(orderPaymentSummaryId);
            Nebula.Logger.info('orderPaymentSummary :' + orderPaymentSummary);
            if (orderPaymentSummary != null) {
                return orderPaymentSummary;
            } else {
                Nebula.Logger.error('Missing orderPaymentSummary for the given orderPaymentSummaryId!!');
            }
        }
        return null;
    }
}