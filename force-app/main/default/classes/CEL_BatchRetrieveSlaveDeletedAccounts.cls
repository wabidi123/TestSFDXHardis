global with sharing class CEL_BatchRetrieveSlaveDeletedAccounts implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    /**
     * start: Call when the batch begin
     * @param  {BatchableContext} BC
     * @return Database.QueryLocator
     */
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, MasterRecordId, cel_master_account_id__c
                FROM Account
                WHERE isDeleted = TRUE AND (MasterRecordId != NULL OR cel_master_account_id__c != NULL) AND LastModifiedDate >= Last_N_Days:15
                ALL ROWS
            ]
        );
    }

    /**
     * execute
     * @param {SchedulableContext} sc
     */
    global void execute(SchedulableContext sc) {
        CEL_BatchRetrieveSlaveDeletedAccounts b = new CEL_BatchRetrieveSlaveDeletedAccounts();
        database.executebatch(b);
    }

    /**
     * execute: Call when the start method retrieve data
     * @param  {BatchableContext} BC
     * @param [{LIst<Account>}] items
     */
    global void execute(Database.BatchableContext BC, List<Account> items) {
        if (items != null && !items.isEmpty()) {
            //to save masterRecordId since it will be to null after undelete
            Map<String, String> mapDeletedAccountAndMaster = new Map<String, String>();
            for (Account act : items) {
                String masterRecordIdValue = String.isNotBlank(act.MasterRecordId) ? act.MasterRecordId : act.cel_master_account_id__c;
                mapDeletedAccountAndMaster.put(act.Id, masterRecordIdValue);
            }

            List<String> errors = new List<String>();
            try {
                Database.undelete(items, false);
            } catch (Exception ex) {
                // Catching errors and moving to next items
                errors.add(ex.getMessage());
                errors.add(ex.getStackTraceString());
            }

            if (errors.size() > 0) {
                // Send errors trace by email to Celine support
                String body = '';
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.toaddresses = new List<String>{ 'support.salesforce@celine.fr' };
                mail.setSubject('Batch Retrieve Log');
                for (String err : errors) {
                    body += err + '\n';
                }
                mail.setPlainTextBody(body);
                if (!Test.isRunningTest()) {
                    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
                }
            }

            List<Account> accountsToUpdate = [
                SELECT Id, RecordTypeId, MasterRecordId, cel_master_account_id__c, cel_desactivation_date__c, cel_is_active__pc
                FROM Account
                WHERE Id IN :items
            ];
            for (Account a : accountsToUpdate) {
                // Change recordType to Slave
                a.RecordTypeId = CEL_Constants.slavePersonAccountRtID;
                a.cel_master_account_id__c = mapDeletedAccountAndMaster.get(a.Id);
                a.cel_desactivation_date__c = Date.today();
                a.cel_is_active__pc = false;
            }

            Database.update(accountsToUpdate);
        }
    }

    /**
     * finish: Call at the end of the batch
     * @param  {BatchableContext} BC
     */
    global void finish(Database.BatchableContext BC) {
    }
}