public with sharing class CEL_Order_TriggerHandler extends TriggerHandler {
    private List<Order> newList;
    private Map<Id, Order> oldMap;

    public CEL_Order_TriggerHandler() {
        this.newList = (List<Order>) Trigger.new;
        this.oldMap = (Map<Id, Order>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_Order_TriggerHandler';
    }

    public override void beforeInsert() {
        for (Order order : newList) {
            if (order.cel_country__c == '999') {
                order.cel_country__c = null;
            }
            if (order.cel_sales_channel__c == 'NA') {
                order.cel_sales_channel__c = null;
            }
        }
    }
}