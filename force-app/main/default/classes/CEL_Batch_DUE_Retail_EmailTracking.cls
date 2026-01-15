global class CEL_Batch_DUE_Retail_EmailTracking implements Database.Batchable<sObject>, Schedulable{
    Date startDate = date.Today().addDays(-1);
    Date endDate = date.Today();
    public CEL_Batch_DUE_Retail_EmailTracking() {
    }
    public CEL_Batch_DUE_Retail_EmailTracking(Date startDateIn, Date endDateIn) {
        startDate = startDateIn;
        endDate = endDateIn;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    RecordTypeId,
                    cel_store__c,
                    cel_AccountId__c,
                    cel_AccountId__r.PersonContactId,
                    cel_AccountId__r.OwnerId,
                    cel_transaction_type__c,
                    cel_is_distant_sale__c,
                    cel_store__r.cel_store_type_yext__c,
                    cel_store__r.cel_store_code_Y2__c,
                    (
                        SELECT Id
                        FROM Transactions_Line__r
                        WHERE
                            cel_discount_reason_name__c != NULL
                            OR cel_discount_reason_name_1__c != NULL
                            OR cel_discount_reason_name_2__c != NULL
                            OR cel_discount_reason_name_3__c != NULL
                    ),
                    (SELECT Id FROM Emails_Trackings__r)
                FROM cel_Transaction__c
                WHERE
                    // DELETE 'RE' AFTER mep new store Typology
                    cel_store__r.cel_store_distribution_channel__c IN ('RE', 'RETAIL', 'OUTLET', 'DS')
                    AND cel_AccountId__r.cel_discount_reason__c = NULL
                    AND cel_AccountId__r.cel_addr_1_country__c != 'CHN'
                    AND cel_store__r.cel_is_DUE_VOC_active__c = TRUE
                    AND cel_store__r.cel_is_VOC_active__c = false
                    AND cel_Total_Net_Value_local_tax_inc_EUR__c > 0
                    AND cel_AccountId__r.PersonEmail != NULL
                    AND (NOT (cel_AccountId__r.cel_PersonEmail__c LIKE '%@celine.%' OR cel_AccountId__r.cel_PersonEmail__c LIKE '%@%.celine%'))
                    AND (NOT cel_AccountId__r.cel_customer_main_store__c LIKE 'CN%')
                    AND cel_AccountId__r.cel_FLEN_Active__c = FALSE
                    AND cel_transaction_type__c = 'SAM'
                    AND CreatedDate >= :startDate
                    AND CreatedDate < :endDate
                ORDER BY CreatedDate DESC
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_Transaction__c> items) {
        Set<cel_Transaction__c> transactions = new Set<cel_Transaction__c>();
        for (cel_Transaction__c aTrans : items) {
            if (aTrans.Transactions_Line__r.size() == 0 && aTrans.Emails_Trackings__r.Size() == 0) {
                transactions.add(aTrans);
            }
        }
        CEL_DUE_Feedback_Helper.createRetailEmailTracking(transactions);
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_DUE_Retail_EmailTracking());
    }
    global void finish(Database.BatchableContext BC) {
    }
}