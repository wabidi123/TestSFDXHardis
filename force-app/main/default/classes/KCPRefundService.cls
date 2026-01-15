/**
 * @description Service class for managing paypal payment refund
 */
public with sharing class KCPRefundService extends PaymentTransactionService {
    protected commercepayments.ReferencedRefundRequest refundRequest;
    protected string ordersummaryId;
    Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
      // API Params
    CEL_WS_Parameter__mdt paramRefund = wsParameters.get(CEL_OMS_Constants.MULESOFT_KCP_CYB_REFUND);

    /**
     * @description Class constructor
     * @param gatewayContext
     */
    public KCPRefundService(commercepayments.paymentGatewayContext gatewayContext) {
        super(gatewayContext);
        this.refundRequest = (commercepayments.ReferencedRefundRequest) gatewayContext.getPaymentRequest();
    }

    /**
     * @description Override the buildRequest abstract method to proceed payment refund
     * @return `HttpRequest`
     */
    public override HttpRequest buildRequest() {
        Payment payment = [
            SELECT
                Id,
                GatewayRefNumber,
                OrderPaymentSummary.OrderSummary.Id,
                OrderPaymentSummary.OrderSummary.OrderNumber,
                PaymentMethod.ImplementorType,
                CurrencyIsoCode
            FROM Payment
            WHERE Id = :this.refundRequest.paymentId
            WITH SYSTEM_MODE
        ];
        ordersummaryId = payment.OrderPaymentSummary.OrderSummary.Id;
        String merchantId = 'celine_ecommerce_kr';
        KCPRefundRequestWrapper requestWrapper = new KCPRefundRequestWrapper();
        requestWrapper.merchantID = merchantId;
        requestWrapper.merchantReferenceCode = payment.OrderPaymentSummary.OrderSummary.OrderNumber;
        requestWrapper.apInitiateRequestID = payment.GatewayRefNumber;
        requestWrapper.apPaymentType = KCPHelper.getPaymentType(payment);
        requestWrapper.grandTotalAmount = String.valueOf(this.refundRequest.amount);
        requestWrapper.celCurrency = payment.CurrencyIsoCode;

        HttpRequest request = new HttpRequest();
        request.setEndpoint(paramRefund.CEL_Endpoint__c);
        request.setMethod('POST');
        request.setBody(requestWrapper.toString());

        return request;
    }

    public override PSPResponse mapResponse(HttpResponse response) {
        KCPRefundResponseWrapper responseWrapper = KCPRefundResponseWrapper.parse(response.getBody());

        PSPResponse pspResponse = new PSPResponse();
        pspResponse.status = response.getStatusCode();
        pspResponse.pspReference = responseWrapper.requestID;
        pspResponse.response = JSON.serialize(responseWrapper);
        String processorTransactionID = String.isBlank(responseWrapper?.apRefundReply?.processorTransactionID)
            ? ''
            : '[processorTransactionID:' + responseWrapper.apRefundReply.processorTransactionID + ']';
        pspResponse.message = '[Refund][decision:' + responseWrapper.decision + ']' + processorTransactionID;
        pspResponse.gatewayResultCodeDescription = JSON.serialize(responseWrapper.apRefundReply);

        if (responseWrapper != null && String.isNotBlank(responseWrapper.decision) && responseWrapper.decision == 'ACCEPT') {
            pspResponse.operationSuccessful = true;
            pspResponse.amount = Double.valueOf(responseWrapper.apRefundReply.amount);
        } else {
            pspResponse.operationSuccessful = false;
        }
        return pspResponse;
    }

    /**
     * @description Override the buildResponse abstract method to proceed payment refund
     * @param response
     * @return `commercepayments.GatewayResponse`
     */
    public override commercepayments.GatewayResponse buildResponse(PSPResponse pspResponse) {
        return PaymentUtils.buildRefundResponse(pspResponse);
    }

    /**
     * @description override the getPaymentEvent abstract method to proceed payment refund
     * @return cel_Payment_Result__e
     **/
    public override cel_Payment_Result__e getPaymentEvent(PSPResponse pspResponse) {
        return PaymentUtils.buildRefundKoEvent(pspResponse, ordersummaryId);
    }
}