public with sharing class AdyenCustomAdapter implements CommercePayments.PaymentGatewayAsyncAdapter, CommercePayments.PaymentGatewayAdapter {
    public static String TEST_NOTIFICATION_REQUEST_BODY;
    public static String NOTIFICATION_ACCEPTED_RESPONSE = '[accepted]';
    public static Integer HTTP_SUCCESS_CODE = 200;
    public AdyenCustomAdapter() {
    }

    public CommercePayments.GatewayResponse processRequest(CommercePayments.PaymentGatewayContext paymentGatewayContext) {
        throw new AdyenCustomAdapter.GatewayException('Not implemented!!!!!!!!');
    }

    public CommercePayments.GatewayNotificationResponse processNotification(
        CommercePayments.PaymentGatewayNotificationContext gatewayNotificationContext
    ) {
        CommercePayments.PaymentGatewayNotificationRequest paymentGatewayNotificationRequest = Test.isRunningTest()
            ? null
            : gatewayNotificationContext.getPaymentGatewayNotificationRequest();
        String adyenNotificationRequestPayload = Test.isRunningTest()
            ? TEST_NOTIFICATION_REQUEST_BODY
            : paymentGatewayNotificationRequest.getRequestBody().toString();
        AdyenCustomAdapterHelper.notification(adyenNotificationRequestPayload);
        return createAcceptedNotificationResponse(null);
    }

    private static CommercePayments.GatewayNotificationResponse createAcceptedNotificationResponse(String reason) {
        String responseMessage = NOTIFICATION_ACCEPTED_RESPONSE;
        if (!String.isBlank(reason)) {
            responseMessage += ' But not processed, ' + reason;
        }

        CommercePayments.GatewayNotificationResponse gatewayNotificationResponse = new CommercePayments.GatewayNotificationResponse();
        gatewayNotificationResponse.setResponseBody(Blob.valueOf(responseMessage));
        gatewayNotificationResponse.setStatusCode(HTTP_SUCCESS_CODE);
        return gatewayNotificationResponse;
    }

    public class GatewayException extends Exception {
    }
}