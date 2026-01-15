public with sharing class CEL_UnsubscribeTriggerHandler extends TriggerHandler {
    
    private List<CEL_unsubscribe__c> newItems;
    
    public CEL_UnsubscribeTriggerHandler(){
        this.newItems = (List<CEL_unsubscribe__c>) Trigger.new;
    }

    public override String getHandlerName(){
        return 'CEL_UnsubscribeTriggerHandler';
    }

    /**
    * Trigger handle on after insert
    */
    public override void afterInsert() {
        Set<Id> accountsID = new Set<Id>();
        for(CEL_unsubscribe__c un : newItems) {
            accountsID.add(un.cel_account_id__c);
        }
        List<Account> accts = [SELECT ID, cel_do_not_email__c FROM Account WHERE ID IN :accountsID];
        for(Account a : accts) {
            a.cel_do_not_email__c = true;
        }
        update accts;
    }
}