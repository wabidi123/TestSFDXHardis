public with sharing class AdyenCustomAdapterHelper {
    // -----------------------------
    // Main Notification Entry Point
    // -----------------------------

    public static void notification(String requestBody) {
        Nebula.Logger.info('Received Webhook Notification: ' + requestBody);

        CEL_WRP007_PaymentNotificationResp webhookEvent;
        try {
            webhookEvent = CEL_WRP007_PaymentNotificationResp.parse(requestBody);
        } catch (Exception ex) {
            Nebula.Logger.error('Failed to parse webhook payload: ' + ex.getMessage());
            Nebula.Logger.saveLog();
            return;
        }

        if (
            webhookEvent.notificationItems.isEmpty() ||
            webhookEvent.notificationItems[0] == null ||
            webhookEvent.notificationItems[0].NotificationRequestItem == null
        ) {
            Nebula.Logger.error('Invalid webhook payload: Missing notification items.');
            Nebula.Logger.saveLog();
            return;
        }

        CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event = webhookEvent.notificationItems[0].NotificationRequestItem;

        if (!isValidEvent(event)) {
            Nebula.Logger.error('Webhook event missing mandatory fields.');
            Nebula.Logger.saveLog();
            return;
        }

        logEventSummary(event);
        Nebula.Logger.setScenario('Handle Adyen Webhook Notification Event : ' + event.pspReference);

        switch on event.eventCode {
            when 'CAPTURE', 'CAPTURE_FAILED' {
                handleCapture(event);
            }
            when 'AUTHORISATION' {
                handleAuthorization(event);
            }
            when else {
                Nebula.Logger.warn('Unsupported event type: ' + event.eventCode);
            }
        }

        Nebula.Logger.info('Completed processing webhook notification.');
        Nebula.Logger.saveLog();
    }

    // -----------------------------
    // Event Handlers
    // -----------------------------

    private static void handleCapture(CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event) {
        Payment capture = CEL_DM017_Payment.getByGatewayRefNumber(event.pspReference);

        if (capture == null) {
            Nebula.Logger.warn('No Payment found for pspReference: ' + event.pspReference);
            return;
        }

        PaymentEventParams params = new PaymentEventParams.Builder()
            .withEvent(event)
            .withRelatedRecordId(capture.Id)
            .withEventType(CEL_OMS_Constants.PAYMENT_EVENT_CAPTURE_TYPE)
            .withProcessExceptionType(CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE)
            .withInvoiceId(PaymentUtils.getFieldFromClientContext(capture, 'invoiceId'))
            .withOrderPaymentSummaryId(capture.OrderPaymentSummaryId)
            .withOrderSummaryId(capture.OrderPaymentSummary.OrderSummaryId)
            .withResult(event.reason)
            .build();

        EventBus.publish(buildPaymentEvent(params));
    }

    private static void handleAuthorization(CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event) {
        PaymentEventParams params = new PaymentEventParams.Builder()
            .withEvent(event)
            .withMessage(event.pspReference)
            .withEventType(CEL_OMS_Constants.PAYMENT_EVENT_AUTHORIZATION_TYPE)
            .withProcessExceptionType(CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE)
            .withResult(event.success == 'true' ? CEL_OMS_Constants.PAYMENT_AUTH_STATUS_PROCESSED : CEL_OMS_Constants.PAYMENT_AUTH_STATUS_FAILED)
            .build();

        EventBus.publish(buildPaymentEvent(params));
    }

    // -----------------------------
    // Helper Methods
    // -----------------------------

    private static cel_Payment_Result__e buildPaymentEvent(PaymentEventParams params) {
        cel_Payment_Result__e result = new cel_Payment_Result__e();
        result.cel_type__c = params.eventType;
        result.cel_processExceptionType__c = params.processExceptionType;
        result.cel_status__c = params.event.success == 'true'
            ? CEL_OMS_Constants.interaction_status_success
            : CEL_OMS_Constants.interaction_status_failed;
        result.cel_event_payload__c = System.JSON.serializePretty(params.event);
        result.cel_invoice__c = params.invoiceId;
        result.cel_order_payment_summary__c = params.orderPaymentSummaryId;
        result.cel_orderSummaryId__c = params.orderSummaryId;
        result.cel_payment__c = params.relatedRecordId;
        result.cel_result__c = params.result;
        result.cel_message__c = params.message;
        return result;
    }

    private static Boolean isValidEvent(CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event) {
        return !String.isBlank(event.eventCode) && !String.isBlank(event.success) && !String.isBlank(event.pspReference);
    }

    private static void logEventSummary(CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event) {
        String logMsg = String.format(
            'Event[{0}] Status[{1}] pspReference[{2}]',
            new List<String>{ event.eventCode, event.success, event.pspReference }
        );

        if (event.success == 'true') {
            Nebula.Logger.info(String.format('Webhook Notification Success: {0}', new List<String>{ logMsg }));
        } else {
            Nebula.Logger.error(String.format('Webhook Notification Failure: {0}', new List<String>{ logMsg }));
        }
    }
}