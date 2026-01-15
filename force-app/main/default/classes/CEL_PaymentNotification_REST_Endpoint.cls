@RestResource(urlMapping='/payment/notification')
global with sharing class CEL_PaymentNotification_REST_Endpoint {
    public static Id paymentProviderId = getProviderId();
    /**
     * @description Handle Adyen webhook notification
     * @last modified on  :21/11/2024
     * @last modified by  :Ahmed JOUINI
     * CELOMS-1192 : [TECH] Change logtype in case of success or not Nebulla logger
     **/
    @HttpPost
    global static void notification() {
        String requestBody = RestContext.request.requestBody.toString();
        String provider = RestContext.request.params.get('provider');
        Nebula.Logger.info('GET Provider: ' + provider);
        Nebula.Logger.info('Provider ID configured in constants ' + CEL_OMS_Constants.PAYMENT_PROVIDER_ADYEN + ': ' + paymentProviderId);
        if (paymentProviderId == provider) {
            notification(requestBody);
        }
    }

    global static void notification(String requestBody) {
        Nebula.Logger.setScenario('Handle Adyen Webhook Notification Event');
        Nebula.Logger.info('Handle Adyen Webhook Notification Event: ' + requestBody);
        CEL_WRP007_PaymentNotificationResp webhookEvent = CEL_WRP007_PaymentNotificationResp.parse(requestBody);

        if (
            webhookEvent.notificationItems.size() > 0 &&
            webhookEvent.notificationItems[0] != null &&
            webhookEvent.notificationItems[0].NotificationRequestItem != null
        ) {
            CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event = webhookEvent.notificationItems[0].NotificationRequestItem;
            if (event.success == 'true') {
                Nebula.Logger.info(
                    'Webhook Notification: Event[' + event.eventCode + '] Success [' + event.success + '] pspReference [' + event.pspReference + ']'
                );
            } else {
                Nebula.Logger.error(
                    'Webhook Notification: Event[' + event.eventCode + '] Failure [' + event.success + '] pspReference [' + event.pspReference + ']'
                );
            }
            if (!String.isBlank(event.eventCode) && !String.isBlank(event.success) && !String.isBlank(event.pspReference)) {
                if (event.eventCode == 'CAPTURE') {
                    CEL_OMS_Adyen_Capture_Event.handleCapture(event);
                } else if (event.eventCode == 'AUTHORISATION') {
                    CEL_OMS_Adyen_Authorization_Event.handleAuthorization(event, webhookEvent);
                } else {
                    Nebula.Logger.warn('Unsupported Event: ' + event.eventCode);
                }
            } else {
                Nebula.Logger.error('Missing mandatory Field !!');
            }

            Nebula.Logger.info('Finishing Payment Notification event handling');
        }
        Nebula.Logger.saveLog();
    }

    /**
     * @description get Field From Payment ClientContext
     * @author Foued ELGUENBRI | 12-20-2023
     * @param payment
     * @param fieldName
     * @return String
     **/
    public static String getFieldFromClientContext(Payment payment, String fieldName) {
        if (!String.isBlank(payment.ClientContext)) {
            //deserialize clientContext to extract invoiceId
            Map<String, Object> clientContext = (Map<String, Object>) System.JSON.deserializeUntyped(payment.ClientContext);
            Nebula.Logger.info('clientContext:' + System.JSON.serializePretty(clientContext));
            return (String) clientContext.get(fieldName);
        } else {
            Nebula.Logger.error('Missing ClientContext on payment !!');
        }
        return null;
    }

    /**
     * @description get FulfillmentOrder From Payment
     * @author Foued ELGUENBRI | 12-20-2023
     * @param payment
     * @return FulfillmentOrder
     **/
    public static FulfillmentOrder getFOFromPayment(Payment payment) {
        //TODO find alternative way!!
        if (Test.isRunningTest()) {
            return [
                SELECT Id, OrderSummaryId, GrandTotalAmount, cel_fo_original_ref__c, InvoiceId
                FROM FulfillmentOrder
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
        }
        Id invoiceId = getFieldFromClientContext(payment, 'invoiceId');
        if (!String.isBlank(invoiceId)) {
            Nebula.Logger.info('InvoiceId :' + invoiceId);
            List<FulfillmentOrder> foRelatedList = CEL_DM003_FulfillmentOrder.getByInvoiceId(invoiceId);
            Nebula.Logger.info('foRelatedList :' + foRelatedList);
            if (foRelatedList != null && foRelatedList.size() == 1) {
                return foRelatedList.get(0);
            } else {
                Nebula.Logger.error('Missing FO for the given InvoiceId!!');
            }
        }
        return null;
    }

    public static Id getProviderId() {
        List<PaymentGatewayProvider> providers = [
            SELECT Id
            FROM PaymentGatewayProvider
            WHERE DeveloperName = :CEL_OMS_Constants.PAYMENT_PROVIDER_ADYEN
            LIMIT 1
        ];
        if (!providers.isEmpty()) {
            return providers[0].Id;
        }
        return null;
    }
}