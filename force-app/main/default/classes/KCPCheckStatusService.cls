public with sharing class KCPCheckStatusService extends PaymentTransactionService {
    protected commercepayments.ReferencedRefundRequest refundRequest;
    protected string ordersummaryId;
    Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
      // API Params
    CEL_WS_Parameter__mdt paramRefund = wsParameters.get(CEL_OMS_Constants.MULESOFT_KCP_CYB_REFUND);

    /**
     * @description Class constructor
     * @param gatewayContext
     */
    public KCPCheckStatusService(commercepayments.paymentGatewayContext gatewayContext) {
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

        KCPCheckStatusRequestWrapper requestWrapper = new KCPCheckStatusRequestWrapper();
        requestWrapper.merchantID = merchantId;
        requestWrapper.merchantReferenceCode = payment.OrderPaymentSummary.OrderSummary.OrderNumber;
        requestWrapper.apInitiateRequestID = payment.GatewayRefNumber;
        requestWrapper.apPaymentType = KCPHelper.getPaymentType(payment);

        HttpRequest request = new HttpRequest();
        request.setEndpoint(paramRefund.CEL_Endpoint__c);
        request.setMethod('POST');
        request.setBody(requestWrapper.toString());

        return request;
    }

    public override PSPResponse mapResponse(HttpResponse response) {
        KCPCheckStatusResponseWrapper responseWrapper = KCPCheckStatusResponseWrapper.parse(response.getBody());

        PSPResponse pspResponse = new PSPResponse();
        pspResponse.status = response.getStatusCode();
        pspResponse.pspReference = responseWrapper.requestID;
        pspResponse.response = JSON.serialize(responseWrapper.apCheckStatusReply);
        String paymentStatus = String.isBlank(responseWrapper?.apCheckStatusReply?.paymentStatus)
            ? ''
            : '[paymentStatus:' + responseWrapper.apCheckStatusReply.paymentStatus + ']';
        pspResponse.message = '[Check][decision:' + responseWrapper.decision + ']' + paymentStatus;
        pspResponse.gatewayResultCodeDescription = JSON.serialize(responseWrapper.apCheckStatusReply);

        if (
            responseWrapper != null &&
            String.isNotBlank(responseWrapper.decision) &&
            responseWrapper.decision == 'ACCEPT' &&
            String.isNotBlank(responseWrapper?.apCheckStatusReply?.paymentStatus) &&
            responseWrapper?.apCheckStatusReply?.paymentStatus == 'COMPLETED'
        ) {
            pspResponse.operationSuccessful = true;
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