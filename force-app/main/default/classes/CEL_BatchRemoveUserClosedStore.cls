global with sharing class CEL_BatchRemoveUserClosedStore implements Database.Batchable<sObject> {
    static List<Id> usersId = new List<Id>();

    static List<Account> storeToRemove = [
        SELECT id, cel_store_code_Y2__c
        FROM Account
        WHERE cel_store_status__c = 'Closed' AND RecordType.Name = 'Store'
    ];

    public CEL_BatchRemoveUserClosedStore() {
    }

    public CEL_BatchRemoveUserClosedStore(List<Id> users) {
        usersId.addAll(users);
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query =
            'SELECT id, cel_CEGID_Secondary_Stores_Name__c FROM User WHERE cel_CEGID_Secondary_Stores_Name__c != NULL AND isActive = TRUE' +
            (usersId.size() > 0 ? ' AND Id IN (\'' + String.join(usersId, '\',\'') + '\')' : '');
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<User> scope) {
        List<User> usersToUpdate = new List<User>();

        for (User user : scope) {
            string strPickListValue = user.cel_CEGID_Secondary_Stores_Name__c;
            List<string> lstPicklistValues = strPickListValue.split(';');
            for (Account str : storeToRemove) {
                if (lstPicklistValues.contains(str.cel_store_code_Y2__c)) {
                    lstPicklistValues.remove(lstPicklistValues.indexOf(str.cel_store_code_Y2__c));
                }
                user.cel_CEGID_Secondary_Stores_Name__c = String.join(lstPicklistValues, ';');
            }
            if (user.cel_CEGID_Secondary_Stores_Name__c != strPickListValue) {
                usersToUpdate.add(user);
            }
        }

        if (usersToUpdate.size() > 0) {
            update usersToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
        Database.executeBatch(new CEL_Batch_ClaimOwner_Inactive());
    }
}