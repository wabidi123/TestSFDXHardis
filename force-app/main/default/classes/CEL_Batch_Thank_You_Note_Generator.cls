/**
 * @description       :
 * @author            : Olfa MASMOUDI
 * @group             : CELINE
 * @last modified on  : 08-10-2024
 * @last modified by  : Olfa MASMOUDI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   09-09-2024   Olfa MASMOUDI   CELRCU-3283: CREATE DESKTOP TASK THANK YOU NOTE - CSC ORDERS
 * 1.1   08-10-2024   Olfa MASMOUDI   CELRCU-3377: RETRAIT DE LA RESTRICTION SUR LA CONTACTABILITE
 **/
global class CEL_Batch_Thank_You_Note_Generator implements Database.Batchable<sObject>, Schedulable {
    public static cel_email_task__mdt meta = Cel_Task_Bundle.taskMetadataMap.get('thank_you_note_csc_meta');
    public Date startDate = Date.today().addDays(-Integer.valueOf(meta.cel_start_date__c));

    public CEL_Batch_Thank_You_Note_Generator() {
    }

    public CEL_Batch_Thank_You_Note_Generator(Date inputDate) {
        this.startDate = inputDate;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    cel_transaction_real_date__c,
                    cel_transaction_type__c,
                    cel_AccountId__r.RecordtypeId,
                    cel_AccountId__r.cel_segmentation__c,
                    cel_AccountId__r.Owner.cel_Retail_User_Spoken_Language__c,
                    cel_AccountId__r.Owner.profile.Name,
                    cel_AccountId__r.cel_first_purchase_date__c,
                    cel_AccountId__r.cel_local_customer__c,
                    cel_AccountId__r.cel_last_outreach_date__c,
                    cel_AccountId__r.cel_automated_tasks_contactability__c,
                    cel_AccountId__r.cel_main_store__c,
                    cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c,
                    cel_AccountId__r.cel_PIPL_contactability__c,
                    cel_AccountId__r.cel_total_sales_12_months__c,
                    cel_AccountId__r.cel_total_sales_full_history__c,
                    cel_AccountId__r.cel_FLEN_Active__c,
                    cel_AccountId__r.cel_is_eco_guest__c
                FROM cel_transaction__c
                WHERE
                    cel_AccountId__r.RecordTypeId = :CEL_Constants.peronAccountRtID
                    AND cel_AccountId__r.Owner.profile.Name = :CEL_Constants.PROFILE_CSC
                    AND cel_transaction_type__c = 'SAM'
                    AND DAY_ONLY(cel_transaction_real_date__c) = :startDate
                    AND cel_AccountId__r.cel_FLEN_Active__c = FALSE
                    AND cel_AccountId__r.cel_is_eco_guest__c = FALSE
                    AND cel_Total_Net_Value_local_tax_inc_EUR__c > 0
                    AND cel_AccountId__r.cel_main_store__c != NULL
                    AND cel_AccountId__r.cel_main_store__r.cel_Is_Seamless_Active__c = TRUE
                    AND cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES (:meta.cel_task__c)
                ORDER BY cel_AccountId__c
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_Transaction__c> items) {
        List<Task> taskToInsert = new List<Task>();
        for (cel_Transaction__c aTrans : items) {
            Task taskToAdd = CEL_Task_Helper.createTask(
                meta,
                aTrans.cel_AccountId__r.OwnerId,
                'TYN',
                aTrans.cel_transaction_real_date__c.date(),
                aTrans.cel_AccountId__c,
                null,
                aTrans.Id,
                null,
                null,
                null
            );
            taskToInsert.add(taskToAdd);
        }
        if (!taskToInsert.isEmpty()) {
            insert taskToInsert;
        }
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_Thank_You_Note_Generator());
    }

    global static void schedule() {
        System.schedule('Batch to create THANK YOU NOTE tasks', '0 0 7 * * ? *', new CEL_Batch_Thank_You_Note_Generator());
    }

    global void finish(Database.BatchableContext BC) {
    }
}