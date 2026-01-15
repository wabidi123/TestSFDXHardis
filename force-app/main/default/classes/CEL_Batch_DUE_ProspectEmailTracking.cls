/**
 * @description       :
 * @author            : Omar CHAARI
 * @group             : CELINE
 * @last modified on  : 11-09-2024
 * @last modified by  : Omar CHAARI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   10-09-2024   Omar CHAARI   CELRCU-3330 : [VOC DUE] - Création Trigger Email Tracking - VOC PROSPECT
 **/
global with sharing class CEL_Batch_DUE_ProspectEmailTracking implements Database.Batchable<sObject>, Schedulable {
    Date startDate = date.Today().addDays(-1);
    static Map<String, Account> mapCreationsStores = getCreationStores();
    public CEL_Batch_DUE_ProspectEmailTracking() {
    }
    public CEL_Batch_DUE_ProspectEmailTracking(Date startDateIn) {
        startDate = startDateIn;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    RecordTypeId,
                    cel_segmentation__c,
                    cel_origine__c,
                    cel_main_store__c,
                    cel_main_store__r.cel_store_code_Y2__c,
                    cel_main_store__r.cel_store_type_yext__c,
                    cel_is_global_contactability__c,
                    CreatedDate,
                    Owner.profile.Name,
                    CreatedBy.profile.Name,
                    cel_transactions_nb_calculated__c,
                    cel_customer_store_code_creation__c,
                    PersonContactId
                FROM Account
                WHERE
                    RecordTypeId = :CEL_Constants.peronAccountRtID
                    AND DAY_ONLY(CreatedDate) = :startDate
                    AND cel_origine__c = 'SEA'
                    AND cel_segmentation__c = 'PR'
                    AND cel_transactions_nb_calculated__c = 0
                    AND cel_is_global_contactability__c = TRUE
                    AND CreatedBy.profile.Name != :CEL_Constants.PROFILE_CSC
                    AND Owner.profile.Name != :CEL_Constants.PROFILE_CSC
                    AND cel_customer_store_code_creation__c != NULL
                    AND cel_main_store__c != NULL
                    AND (NOT cel_main_store__r.cel_store_code_Y2__c LIKE 'CN%')
                    AND (NOT cel_customer_store_code_creation__c LIKE 'CN%')
                    AND cel_main_store__r.cel_store_distribution_channel__c IN ('RETAIL', 'OUTLET')
                    AND cel_addr_1_country__c != 'CHN'
                ORDER BY CreatedDate DESC
            ]
        );
    }
    global void execute(Database.BatchableContext BC, List<Account> items) {
        /**
             * VOC prospect tracking emails are created according to these business rules:
             1 Customer origin = SEAMLESS
             2 Segmentation = Prospect (PR)
             3 Number of transactions must be 0
             4 Store type YEXT not CSC
        */
        List<cel_email_tracking__c> emailTrakingToInsert = new List<cel_email_tracking__c>();
        for (Account anAccount : items) {
            Account creationStore = mapCreationsStores.get(anAccount.cel_customer_store_code_creation__c);
            if (
				creationStore != null &&
                anAccount.cel_main_store__c != null &&
                creationStore.cel_store_type_yext__c != null &&
                anAccount.cel_main_store__r.cel_store_type_yext__c != null &&
                !creationStore.cel_store_type_yext__c.contains('CSC') &&
                !anAccount.cel_main_store__r.cel_store_type_yext__c.contains('CSC') &&
                CEL_DUE_Feedback_Service.checkStoreEligibility(anAccount.cel_main_store__r.cel_store_code_Y2__c, CEL_Constants.TEMPLATE_DUE_PROSPECT) &&
                CEL_DUE_Feedback_Service.checkStoreEligibility(creationStore.cel_store_code_Y2__c, CEL_Constants.TEMPLATE_DUE_PROSPECT)
            ) {
                emailTrakingToInsert.add(
                    CEL_DUE_Feedback_Service.createEmailTracking(
                        null,
                        creationStore.Id,
                        anAccount.Id,
                        CEL_Constants.TEMPLATE_DUE_PROSPECT,
                        anAccount.PersonContactId
                    )
                );
            }
        }
        if (emailTrakingToInsert.size() > 0) {
            insert emailTrakingToInsert;
        }
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_DUE_ProspectEmailTracking());
    }
    global void finish(Database.BatchableContext BC) {
        System.debug('================= FINISH ====================');
    }
    global static void schedule() {
        System.schedule('Batch to VOC prospect emails tracking', '0 15 0 * * ? *', new CEL_Batch_DUE_ProspectEmailTracking());
    }
    /**
     * get open stores
     */
    public static Map<String, Account> getCreationStores() {
        Map<String, Account> allStores = new Map<String, Account>();
        List<Account> stores = [
            SELECT Id, cel_store_code_Y2__c, cel_store_type_yext__c, cel_store_distribution_channel__c
            FROM Account
            WHERE RecordType.Name = 'Store'
            AND cel_store_status__c = 'Open'
            AND (NOT cel_store_code_Y2__c LIKE 'CN%')
            AND cel_store_distribution_channel__c IN ('RETAIL', 'OUTLET')
        ];
        for (Account store : stores) {
            allStores.put(store.cel_store_code_Y2__c, store);
        }
        return allStores;
    }
}