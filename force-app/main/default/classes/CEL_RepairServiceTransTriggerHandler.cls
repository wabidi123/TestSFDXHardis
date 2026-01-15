public with sharing class CEL_RepairServiceTransTriggerHandler  extends TriggerHandler {
    private List<cel_repair_service_translation__c> newList;
    private Map<Id, cel_repair_service_translation__c> oldMap;

    public CEL_RepairServiceTransTriggerHandler() {
        this.newList = (List<cel_repair_service_translation__c>) Trigger.new;
        this.oldMap = (Map<Id, cel_repair_service_translation__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_RepairServiceTransTriggerHandler';
    }

    public override void beforeInsert() {
        updateExternalId();
    }

    public override void beforeUpdate() {
        updateExternalId();
    }

    private void updateExternalId() {
        for (cel_repair_service_translation__c rsTranslation : newList) {
            rsTranslation.cel_external_id__c = String.join(new List<String>{ rsTranslation.cel_code__c, rsTranslation.cel_language__c }, '_');
        }
    }
}