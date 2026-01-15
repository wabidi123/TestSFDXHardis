/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 20-03-2025
 * @last modified by  : Quentin Debauaudringhien
 **/
public with sharing class NAVERRefundService extends PaymentTransactionService {
    protected commercepayments.ReferencedRefundRequest refundRequest;
    protected string ordersummaryId;

    /**
     * @description Class constructor
     * @param gatewayContext
     */
    public NAVERRefundService(commercepayments.paymentGatewayContext gatewayContext) {
        super(gatewayContext);
        this.refundRequest = (commercepayments.ReferencedRefundRequest) gatewayContext.getPaymentRequest();
    }

    /**
     * @description Override the buildRequest abstract method to proceed payment refund
     * @return `HttpRequest`
     */
    public override HttpRequest buildRequest() {
        Payment payment = [
            SELECT Id, OrderPaymentSummary.OrderSummary.Id, GatewayRefNumber, PaymentMethod.ImplementorType
            FROM Payment
            WHERE Id = :this.refundRequest.paymentId
            WITH SYSTEM_MODE
        ];

        ordersummaryId = payment.OrderPaymentSummary.OrderSummary.Id;
        String paymentId = payment.GatewayRefNumber;
        Long cancelAmount = this.refundRequest.amount.longValue();
        Integer cancelRequester = 2;
        String cancelReason = 'Canceled By SOM';
        Long taxScopeAmount = this.refundRequest.amount.longValue();

        HttpRequest request = new HttpRequest();
        request.setEndpoint(
            '/v1/cancel?' +
            'paymentId=' +
            paymentId +
            '&cancelAmount=' +
            cancelAmount +
            '&cancelRequester=' +
            cancelRequester +
            '&cancelReason=' +
            EncodingUtil.urlEncode(cancelReason, 'UTF-8') +
            '&taxScopeAmount=' +
            taxScopeAmount
        );

        // HttpRequest request = new HttpRequest();
        request.setMethod('POST');
        request.setHeader('X-NaverPay-Idempotency-Key', this.refundRequest.idempotencyKey);

        return request;
    }

    public override PSPResponse mapResponse(HttpResponse response) {
        NAVERRefundResponseWrapper responseWrapper = NAVERRefundResponseWrapper.parse(response.getBody());

        PSPResponse pspResponse = new PSPResponse();
        pspResponse.status = response.getStatusCode();
        pspResponse.pspReference = responseWrapper.body.paymentId;
        pspResponse.response = JSON.serialize(responseWrapper);
        String payHistId = String.isBlank(responseWrapper?.body?.payHistId) ? '' : '[payHistId:' + responseWrapper.body.payHistId + ']';
        pspResponse.message = '[Refund][decision:' + responseWrapper.code + '][message: ' + responseWrapper.message + ']' + payHistId;
        pspResponse.gatewayResultCodeDescription = JSON.serialize(responseWrapper.body).substring(0, 254); // cannot be longer

        if (
            responseWrapper != null &&
            String.isNotBlank(responseWrapper.code) &&
            (responseWrapper.code == 'Success' ||
            responseWrapper.code == 'CancelNotComplete')
        ) {
            //Check if Amount Canceled is The one requested
            pspResponse.operationSuccessful = true;
            pspResponse.amount = Double.valueOf(responseWrapper.body.primaryPayCancelAmount) + Double.valueOf(responseWrapper.body.npointCancelAmount);

            if (pspResponse.amount != this.refundRequest.amount) {
                pspResponse.message =
                    '[Refund][decision:' +
                    responseWrapper.code +
                    '] But Amount Canceled is not the same as Amount requested to be Canceled';
            }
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