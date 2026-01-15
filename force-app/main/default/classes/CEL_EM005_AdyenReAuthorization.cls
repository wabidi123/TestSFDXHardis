/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 09-01-2025
 * @last modified by  : Quentin Debauaudringhien
**/
public class CEL_EM005_AdyenReAuthorization {
    public static CEL_WRP008_AdyenReAuthRequest buildAdyenReAuthorizationRequest(PaymentAuthorization paymentAutoriz, OrderSummary orderSum) {
        CEL_WRP008_AdyenReAuthRequest reAuthRequestWR = new CEL_WRP008_AdyenReAuthRequest();

        PaymentAuthorization pAuthReq = [Select OrderPaymentSummary.OrderSummary.SalesChannel.cel_ext_id__c from PaymentAuthorization Where Id = :paymentAutoriz.Id][0];

        // Amount Information
        CEL_WRP008_AdyenReAuthRequest.cls_amount amountDetails = new CEL_WRP008_AdyenReAuthRequest.cls_amount();
        amountDetails.cel_currency = paymentAutoriz.CurrencyIsoCode;
        amountDetails.value = paymentAutoriz.Amount  * 100;
        
        // PaymentMethod Information
        CEL_WRP008_AdyenReAuthRequest.cls_paymentMethod paymentMethodDetails = new CEL_WRP008_AdyenReAuthRequest.cls_paymentMethod();

        //check if cardPaymentMethod or digital wallet
        if (paymentAutoriz.PaymentMethod.ImplementorType == CEL_OMS_Constants.paymentMethodType_card) {
        	CardPaymentMethod cardPaymentSum = CEL_DM004_CardPaymentMethod.getById(paymentAutoriz.PaymentMethodId);
        	paymentMethodDetails.storedPaymentMethodId = cardPaymentSum.GatewayToken;
        	paymentMethodDetails.type = 'scheme';
        } else if (paymentAutoriz.PaymentMethod.ImplementorType == CEL_OMS_Constants.paymentMethodType_digitalWallet){
        	DigitalWallet digitalPaymentSum = CEL_DM010_DigitalWallet.getById(paymentAutoriz.PaymentMethodId);
        	paymentMethodDetails.storedPaymentMethodId = digitalPaymentSum.GatewayToken;
        	paymentMethodDetails.type = digitalPaymentSum.Type.toLowerCase();
        }
        
        reAuthRequestWR.amount = amountDetails;
        reAuthRequestWR.reference = orderSum.cel_merchant_reference__c;
        reAuthRequestWR.paymentMethod = paymentMethodDetails;
        reAuthRequestWR.shopperReference = paymentAutoriz.PaymentIntentGuid;
        reAuthRequestWR.returnUrl = CEL_OMS_Constants.ADYEN_RETURN_URL;
        reAuthRequestWR.merchantAccount = pAuthReq.OrderPaymentSummary.OrderSummary.SalesChannel.cel_ext_id__c;
        reAuthRequestWR.shopperInteraction = CEL_OMS_Constants.REAUTH_ADYEN_SHOPPER_INTERACTION;
        reAuthRequestWR.recurringProcessingModel = CEL_OMS_Constants.REAUTH_ADYEN_RECURRING_PROCESSING_MODEL;
        return reAuthRequestWR;
    }
}