/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 27-01-2025
 * @last modified by  : Quentin Debauaudringhien
**/
public with sharing class NAVERSyncAdapter  implements commercepayments.PaymentGatewayAdapter {
       /**
     * @description Send a request to NAVER (Capture or Refund)
     * @author Foued ELGUENBRI | 07-11-2024
     * @param commercepayments.paymentGatewayContext gatewayContext
     * @return commercepayments.GatewayResponse
     **/
    public commercepayments.GatewayResponse processRequest(commercepayments.paymentGatewayContext gatewayContext) {
        if (gatewayContext == null) {
            return new commercepayments.GatewayErrorResponse('400', 'Gateway context cannot be null');
        }

        PaymentTransactionService service;
        commercepayments.RequestType requestType = gatewayContext.getPaymentRequestType();

        if (requestType == commercepayments.RequestType.ReferencedRefund) {            
            service = new NAVERRefundService(gatewayContext);
        }

        if (service != null) {
            return service.execute();
        } else {
            return new commercepayments.GatewayErrorResponse('400', 'Service not found');
        }
    }
}