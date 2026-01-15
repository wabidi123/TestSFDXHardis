global with sharing class CEL_Batch_AccountMigrationAfterSync implements Database.Batchable<SObject> {
    global Database.QueryLocator start(Database.BatchableContext dataBC) {
        return Database.getQueryLocator(
            [
                SELECT Id, cel_sync_with_sfmc_exp_limit_date__c, cel_last_tracking_line_creation_date__c
                FROM Account
                WHERE
                    recordtypeId = :CEL_Constants.peronAccountRtID
                    AND cel_last_tracking_line_creation_date__c != null
                    AND cel_sync_with_sfmc_exp_limit_date__c = null
            ]
        );
    }

    global void execute(Database.BatchableContext dataBC, List<Account> accountsList) {
        for (Account acct : accountsList) {
            acct.cel_sync_with_sfmc_exp_limit_date__c = acct.cel_last_tracking_line_creation_date__c.addDays(40);
        }
        if (accountsList.size() > 0) {
            update accountsList;
        }
    }

    global void finish(Database.BatchableContext dataBC) {
    }
}