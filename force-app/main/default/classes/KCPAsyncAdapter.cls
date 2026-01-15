/**
 * @description       :
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 07-11-2024
 * @last modified by  : Foued ELGUENBRI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   07-11-2024   Foued ELGUENBRI   Initial Version
 **/
public with sharing class KCPAsyncAdapter implements commercepayments.PaymentGatewayAdapter {
    /**
     * @description Send a request to CYB/KCP (Capture or Refund)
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
            KCPCheckStatusService checkStatusService = new KCPCheckStatusService(gatewayContext);
            commercepayments.GatewayResponse checkResponse = checkStatusService.execute();
            if (!checkStatusService.IsSuccess()) {
                return checkResponse;
            } else {
                service = new KCPRefundService(gatewayContext);
            }
        }

        if (service != null) {
            return service.execute();
        } else {
            return new commercepayments.GatewayErrorResponse('400', 'Service not found');
        }
    }
}