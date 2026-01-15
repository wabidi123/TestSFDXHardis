public with sharing class CEL_WRP008_AdyenReAuthRequest {
    public cls_amount amount;
    public String reference;
    public cls_paymentMethod paymentMethod;
    public String shopperReference;
    public String returnUrl;
    public String merchantAccount;
    public String shopperInteraction;
    public String recurringProcessingModel;
    
    public class cls_amount {
        public String cel_currency;
        public Double value;
    }
    public class cls_paymentMethod {
        public String type;
        public String storedPaymentMethodId;
    }
}