/**
 * @File Name          : CEL_Batch_SFMC_Sync_limit_date.cls
 * @Description        : This Batch is used to force desynchronisation
 * @Group              : SFSC
 * @Jira               :CELRCU-2747
 */
global class CEL_Batch_SFMC_Sync_limit_date implements Database.Batchable<sObject>, Schedulable {
    date startDate;

    public CEL_Batch_SFMC_Sync_limit_date() {
        startDate = date.today().addDays(-1);
    }

    public CEL_Batch_SFMC_Sync_limit_date(Date batchDate) {
        startDate = batchDate;
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_SFMC_Sync_limit_date());
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    id,
                    cel_segmentation__c,
                    cel_segmentation_best__c,
                    PersonEmail,
                    PersonDoNotCall,
                    cel_optin_sms__c,
                    cel_creation_date__c,
                    recordtypeId,
                    cel_is_sfmc_optin__pc,
                    cel_is_sfmc_optin__c,
                    cel_sync_with_sfmc_exp_limit_date__c
                FROM Account
                WHERE RecordType.Name = 'Master' AND cel_is_sfmc_optin__pc = TRUE AND cel_sync_with_sfmc_exp_limit_date__c = :startDate
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<Account> items) {
        List<Account> accountsToUpdate = new List<Account>();
        for (Account anAccount : items) {
            anAccount.cel_is_sfmc_optin__pc = false;
            anAccount.cel_is_sfmc_optin__c = false;
            accountsToUpdate.add(anAccount);
        }
        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }
    global void finish(Database.BatchableContext BC) {
    }
}