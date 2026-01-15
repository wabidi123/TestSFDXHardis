public with sharing class CEL_RepairServicePriceTriggerHandler extends TriggerHandler {
    private List<cel_repair_service_price__c> newList;
    private Map<Id, cel_repair_service_price__c> oldMap;

    public CEL_RepairServicePriceTriggerHandler() {
        this.newList = (List<cel_repair_service_price__c>) Trigger.new;
        this.oldMap = (Map<Id, cel_repair_service_price__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_RepairServicePriceTriggerHandler';
    }

    public override void beforeInsert() {
        updateExternalId();
    }

    public override void beforeUpdate() {
        updateExternalId();
    }

    private void updateExternalId() {
        for (cel_repair_service_price__c rsPrice : newList) {
            rsPrice.cel_external_id__c = String.join(new List<String>{ rsPrice.cel_code__c, rsPrice.CurrencyIsoCode }, '_');
        }
    }
}