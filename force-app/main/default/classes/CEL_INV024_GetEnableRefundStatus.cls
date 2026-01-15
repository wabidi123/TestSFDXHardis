/**
 * @description       : 
 * @author            : Ahmed JOUINI
 * @group             : 
 * @last modified on  : 07-01-2025
 * @last modified by  : Ahmed JOUINI 
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   07-01-2025   Ahmed JOUINI   Initial Version
**/
public class CEL_INV024_GetEnableRefundStatus {
    @InvocableMethod(label='Refund : Get Enable Refund Status' description='Get Enable refund status from payment method gateway')
    public static List<Boolean> getEnableRefundStatus(List<CEL_FlowGetPaymentMethodeInput> getPaymentParams) {
        try {
            OrderPaymentSummary orderPaymentSummary = CEL_DM014_OrderPaymentSummary.getById(getPaymentParams[0].orderPaymentSummaryId);

            if (orderPaymentSummary != null && orderPaymentSummary.PaymentMethod != null) {
                if (orderPaymentSummary.PaymentMethod.ImplementorType == CEL_OMS_Constants.paymentMethodType_card) {
                    CardPaymentMethod cardPaymentSum = CEL_DM004_CardPaymentMethod.getById(orderPaymentSummary.PaymentMethodId);
                    if (
                        cardPaymentSum != null &&
                        cardPaymentSum.PaymentGateway != null &&
                        cardPaymentSum.PaymentGateway.cel_enable_refund__c == true
                    ) {
                        return new List<Boolean>{ cardPaymentSum.PaymentGateway.cel_enable_refund__c };
                    }
                }

                if (orderPaymentSummary.PaymentMethod.ImplementorType == CEL_OMS_Constants.paymentMethodType_digitalWallet) {
                    DigitalWallet digitalPaymentSum = CEL_DM010_DigitalWallet.getById(orderPaymentSummary.PaymentMethodId);
                    if (
                        digitalPaymentSum != null &&
                        digitalPaymentSum.PaymentGateway != null &&
                        digitalPaymentSum.PaymentGateway.cel_enable_refund__c == true
                    ) {
                        return new List<Boolean>{ digitalPaymentSum.PaymentGateway.cel_enable_refund__c };
                    }
                }

                if (orderPaymentSummary.PaymentMethod.ImplementorType == CEL_OMS_Constants.paymentMethodType_AlternativePaymentMethod) {
                    AlternativePaymentMethod alternativePaymentMethodSum = CEL_DM018_AlternativePaymentMethod.getById(
                        orderPaymentSummary.PaymentMethodId
                    );
                    if (
                        alternativePaymentMethodSum != null &&
                        alternativePaymentMethodSum.PaymentGateway != null &&
                        alternativePaymentMethodSum.PaymentGateway.cel_enable_refund__c == true
                    ) {
                        return new List<Boolean>{ alternativePaymentMethodSum.PaymentGateway.cel_enable_refund__c };
                    }
                }
            }
        } catch (Exception e) {
            Nebula.Logger.error('Error in getEnableRefundStatus: ' + e.getMessage());
            Nebula.Logger.error('Error in getEnableRefundStatus- StackTrace : ' + e.getStackTraceString());
        }
        Nebula.Logger.saveLog();

        return new List<Boolean>{ false };
    }

    public class CEL_FlowGetPaymentMethodeInput {
        @InvocableVariable
        public String orderPaymentSummaryId;
    }
}