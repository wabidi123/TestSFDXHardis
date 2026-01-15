/**
 * @description       : Abstract class for all transaction service classes, contains common methods for all service classes
 * Every service class should extend the AbstractTransactionService
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 07-11-2024
 * @last modified by  : Foued ELGUENBRI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   07-11-2024   Foued ELGUENBRI   Initial Version
 **/
public abstract class PaymentTransactionService {
    protected commercepayments.paymentGatewayContext gatewayContext;
    protected PSPResponse pspResponse = new PSPResponse();

    public static final commercepayments.SalesforceResultCodeInfo SUCCESS_SALESFORCE_RESULT_CODE_INFO = new commercepayments.SalesforceResultCodeInfo(
        commercepayments.SalesforceResultCode.Success
    );
    public static final commercepayments.SalesforceResultCodeInfo DECLINE_SALESFORCE_RESULT_CODE_INFO = new commercepayments.SalesforceResultCodeInfo(
        commercepayments.SalesforceResultCode.Decline
    );
    public static final commercepayments.SalesforceResultCodeInfo SYSTEMERROR_SALESFORCE_RESULT_CODE_INFO = new commercepayments.SalesforceResultCodeInfo(
        commercepayments.SalesforceResultCode.SystemError
    );

    /**
     * @description Constructor of PaymentTransactionService
     * @param gatewayContext Context of the transaction
     */
    public PaymentTransactionService(commercepayments.paymentGatewayContext gatewayContext) {
        this.gatewayContext = gatewayContext;
    }

    /**
     * @description Abstract method for building Http request
     * @return `HttpRequest`
     */
    public abstract HttpRequest buildRequest();

    /**
     * @description Abstract method for building Gateway response
     * @param response
     * @return `commercepayments.GatewayResponse`
     */
    public abstract PSPResponse mapResponse(HttpResponse response);

    /**
     * @description Abstract method for building Gateway response
     * @param response
     * @return `commercepayments.GatewayResponse`
     */
    public abstract commercepayments.GatewayResponse buildResponse(PSPResponse pspResponse);

    /**
    * @description build payment event
    * @param PSPResponse pspResponse 
    * @return cel_Payment_Result__e 
    **/
    public virtual cel_Payment_Result__e getPaymentEvent(PSPResponse pspResponse) {
        return null;
    }

    /**
    * @description publish payment event when payment issue
    * @param PSPResponse pspResponse 
    **/
    public void publishEvent(PSPResponse pspResponse) {
        if (!IsSuccess()) {
            cel_Payment_Result__e paymentEvent = getPaymentEvent(pspResponse);
            if (paymentEvent != null) {
                EventBus.publish(paymentEvent);
            }
        }
    }

    /**
    * @description Service local build response (mutualize publishEvent and BuildResponse)
    * @param PSPResponse pspResponse 
    * @return abstract 
    **/
    public virtual commercepayments.GatewayResponse buildServiceResponse(PSPResponse pspResponse) {
        publishEvent(pspResponse);
        return buildResponse(pspResponse);
    }

    /**
     * @description Execute method
     * @return `commercepayments.GatewayResponse`
     */
    public commercepayments.GatewayResponse execute() {
        HttpRequest req;
        try {
            req = buildRequest();
        } catch (Exception e) {
            return buildServiceResponse(PaymentUtils.buildException(pspResponse, e.getMessage()));
        }

        commercepayments.PaymentsHttp http = new commercepayments.PaymentsHttp();
        HttpResponse res = null;

        try {
            res = http.send(req);
        } catch (CalloutException ce) {
            return buildServiceResponse(PaymentUtils.buildException(pspResponse, ce.getMessage()));
        }
        try {
            pspResponse = mapResponse(res);
            return buildServiceResponse(pspResponse);
        } catch (Exception e) {
            return buildServiceResponse(PaymentUtils.buildException(pspResponse, e.getMessage()));
        }
    }

    public Boolean IsSuccess() {
        return pspResponse.operationSuccessful;
    }
}