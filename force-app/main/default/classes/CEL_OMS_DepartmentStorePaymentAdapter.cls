/**
 * @description       : This adapter is called by the Payment Gateway. Department Store Payment Gateway is not supported!!!
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 19-02-2024
 * @last modified by  : Foued ELGUENBRI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   19-02-2024   Foued ELGUENBRI   Initial Version
 **/
global with sharing class CEL_OMS_DepartmentStorePaymentAdapter implements CommercePayments.PaymentGatewayAdapter, CommercePayments.PaymentGatewayAsyncAdapter {
    global CEL_OMS_DepartmentStorePaymentAdapter() {
    }

    /**
     * @description The entry point for processing payment requests. Returns the response from the payment gateway [NOT Implemented!!!]
     * @author Foued ELGUENBRI | 19-02-2024
     * @param CommercePayments.paymentGatewayContext paymentGatewayContext
     * @return CommercePayments.GatewayResponse
     **/
    global CommercePayments.GatewayResponse processRequest(CommercePayments.paymentGatewayContext paymentGatewayContext) {
        throw new PaymentGatewayNotSupportedException(
            'Department Store Payment Gateway is not supported!!! Request Type: ' + paymentGatewayContext.getPaymentRequestType()
        );
    }

    /**
     * @description Listens to the incoming async notification callback [NOT Implemented!!!]
     * @author Foued ELGUENBRI | 19-02-2024
     * @param CommercePayments.PaymentGatewayNotificationContext gatewayNotificationContext
     * @return CommercePayments.GatewayNotificationResponse
     **/
    global CommercePayments.GatewayNotificationResponse processNotification(
        CommercePayments.PaymentGatewayNotificationContext gatewayNotificationContext
    ) {
        commercepayments.PaymentGatewayNotificationRequest paymentGatewayNotificationRequest = gatewayNotificationContext.getPaymentGatewayNotificationRequest();
        String notificationRequestPayload = paymentGatewayNotificationRequest.getRequestBody().toString();
        throw new PaymentGatewayNotSupportedException(
            'Department Store Payment Gateway is not supported!!! Notification Request Payload: ' + notificationRequestPayload
        );
    }

    // exception class
    public class PaymentGatewayNotSupportedException extends Exception {
    }
}