global class CEL_Batch_UpdateKYCForClosedStore implements Database.Batchable<sObject> {
    List<Id> closedStoresIds = new List<Id>();
    public CEL_Batch_UpdateKYCForClosedStore(List<Id> closedStoresIds) {
        this.closedStoresIds = closedStoresIds;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, cel_know_your_client_SA_ID__c, cel_know_your_client__c
                FROM Account
                WHERE
                    RecordTypeId = :CEL_Constants.peronAccountRtID
                    AND cel_main_store__c IN :closedStoresIds
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<Account> items) {
        for (Account anAccount : items){
            if(anAccount.cel_know_your_client_SA_ID__c != null || anAccount.cel_know_your_client__c == true) {
                anAccount.cel_know_your_client_SA_ID__c = null;
                anAccount.cel_know_your_client__c = false;
            }
        }
        update items;
    }
    global void finish(Database.BatchableContext BC) {
    }
}