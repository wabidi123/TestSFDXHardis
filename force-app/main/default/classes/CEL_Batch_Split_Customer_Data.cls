global class CEL_Batch_Split_Customer_Data implements Database.Batchable<sObject> {
    String mainStore;
    public List<String> mainStoreList;
    public Integer index;
    private String query = 'SELECT Id, OwnerId, cel_previous_cegid_id__c, cel_ext_account_id__c FROM Account WHERE cel_previous_cegid_id__c != null ';

    public CEL_Batch_Split_Customer_Data() {
    }

    global CEL_Batch_Split_Customer_Data(List<String> mainStoreList) {
        if (mainStoreList != null) {
            this(mainStoreList, 0);
        }
    }

    global CEL_Batch_Split_Customer_Data(List<String> mainStoreList, Integer index) {
        this.mainStoreList = mainStoreList;
        this.index = index;
        mainStore = mainStoreList?.get(index);
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        if (!String.isEmpty(mainStore)) {
            updateQuery('cel_customer_main_store__c = \'' + mainStore + '\'', ' AND ');
        } else {
            updateQuery('cel_customer_main_store__c = null', ' AND ');
        }
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Account> items) {
        Set<String> cegids = new Set<String>();
        List<Task> tasksToUpdate = new List<Task>();
        List<Event> eventsToUpdate = new List<Event>();
        List<Case> casesToUpdate = new List<Case>();
        Map<String, Account> mapAccounts = new Map<String, Account>();

        for (Account anAccount : items) {
            cegids.add(anAccount.cel_previous_cegid_id__c);
        }

        List<Account> accounts = [
            SELECT
                Id,
                cel_previous_cegid_id__c,
                cel_ext_account_id__c,
                (SELECT Id, WhatId, AccountId, OwnerId FROM Tasks),
                (SELECT Id, WhatId, AccountId, OwnerId FROM Events),
                (
                    SELECT Id, CreatedById, AccountId, cel_ccare_claim_source__r.cel_store_code_Y2__c
                    FROM Cases
                    WHERE
                        RecordTypeId = :CEL_Constants.caseCCareID
                        AND (NOT cel_ccare_claim_status__c IN ('CBSA', 'CLCCC'))
                        AND cel_ccare_claim_source__r.cel_store_code_Y2__c LIKE 'CN%'
                )
            FROM Account
            WHERE cel_ext_account_id__c IN :cegids
        ];

        for (Account anAccount : accounts) {
            mapAccounts.put(anAccount.cel_ext_account_id__c, anAccount);
        }

        for (Account anAccount : items) {
            if (mapAccounts.containsKey(anAccount.cel_previous_cegid_id__c)) {
                Account wwAccount = mapAccounts.get(anAccount.cel_previous_cegid_id__c);
                for (Case aCase : wwAccount.Cases) {
                    aCase.AccountId = anAccount.Id;
                    casesToUpdate.add(aCase);
                }
                for (Event anEvent : wwAccount.Events) {
                    if (anEvent.OwnerId == anAccount.OwnerId && anEvent.AccountId != null) {
                        anEvent.WhatId = anAccount.Id;
                        eventsToUpdate.add(anEvent);
                    }
                }
                for (Task aTask : wwAccount.Tasks) {
                    if (aTask.OwnerId == anAccount.OwnerId && aTask.AccountId != null) {
                        aTask.WhatId = anAccount.Id;
                        tasksToUpdate.add(aTask);
                    }
                }
            }
        }

        if (tasksToUpdate.size() > 0) {
            update tasksToUpdate;
        }

        if (eventsToUpdate.size() > 0) {
            update eventsToUpdate;
        }

        if (casesToUpdate.size() > 0) {
            update casesToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
        if (mainStoreList != null && index != null && index < mainStoreList.size() - 1 && mainStoreList.get(index) != null) {
            CEL_Batch_Split_Customer_Data nextBatch = new CEL_Batch_Split_Customer_Data(mainStoreList, index + 1);
            Database.executeBatch(nextBatch, 2000);
        }
    }

    public void updateQuery(String condition, String operator) {
        query = String.join(new List<String>{ query, condition }, operator);
    }
}