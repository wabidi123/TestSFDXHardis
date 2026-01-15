public with sharing class AdyenAuthorizationQueuable implements Queueable {
    // Attributes
    private cel_Payment_Result__e event;

    
    // Constructors
    public AdyenAuthorizationQueuable(cel_Payment_Result__e event) {
        this.event = event;
    }

    // Execute Method Queable
    public void execute(QueueableContext context) {
        PaymentAuthorization authorization = CEL_DM008_PaymentAuthorization.getByGatewayRefNumberAndStatus(
            event.cel_message__c,
            CEL_OMS_Constants.PAYMENT_AUTH_STATUS_DRAFT
        );

        if (authorization == null) {
            Nebula.Logger.warn('No Authorization found for pspReference: ' + event.cel_message__c);
            return;
        }
        cel_Payment_Result__e newEvent = event.clone(false);
        newEvent.cel_payment__c = authorization.Id;
        newEvent.cel_order_payment_summary__c = authorization.OrderPaymentSummaryId;
        newEvent.cel_orderSummaryId__c = authorization.OrderPaymentSummary.OrderSummaryId;
        EventBus.publish(newEvent);
        Nebula.Logger.info('Published Authorization Event for Authorization : ' + authorization.GatewayRefNumber);
        Nebula.Logger.saveLog();
    }
}