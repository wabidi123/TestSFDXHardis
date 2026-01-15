global class CEL_BatchAlmostTopClientGenerator implements Database.Batchable<sObject>, Schedulable {
    protected Map<String, cel_email_task__mdt> taskMetadataMap = new Map<String, cel_email_task__mdt>();
    public Date aDate;
    public CEL_BatchAlmostTopClientGenerator() {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
        aDate = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('almost_top_client_meta').cel_start_date__c));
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
                    cel_AccountId__r.Owner.profileId,
                    cel_AccountId__r.cel_last_purchase_date__c,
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
                    AND DAY_ONLY(cel_transaction_real_date__c) = :aDate
                    AND cel_transaction_type__c = 'SAM'
                    AND ((cel_AccountId__r.cel_segmentation__c NOT IN ('VIC', 'VVIC')
                    AND cel_AccountId__r.cel_total_sales_12_months__c >= 9000)
                    OR (cel_AccountId__r.cel_segmentation__c = 'VIC'
                    AND cel_AccountId__r.cel_total_sales_12_months__c >= 48000))
                    AND cel_AccountId__r.cel_main_store__c != NULL
                    AND cel_AccountId__r.cel_main_store__r.cel_Is_Seamless_Active__c = TRUE
                    AND cel_AccountId__r.cel_is_global_contactability__c = TRUE
                    AND cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c != NULL
                    AND cel_AccountId__r.cel_FLEN_Active__c = FALSE
                    AND cel_AccountId__r.cel_is_eco_guest__c = FALSE
                    AND cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES (
                        :taskMetadataMap.get('almost_top_client_meta').cel_task__c
                    )
                ORDER BY cel_AccountId__c
            ]
        );
    }
    public void execute(Database.BatchableContext BC, List<cel_Transaction__c> items) {
        List<Task> taskToInsert = new List<Task>();
        Map<Id, cel_transaction__c> mapTransactions = new Map<Id, cel_transaction__c>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        for (cel_Transaction__c aTrans : items) {
            mapTransactions.put(aTrans.cel_AccountId__c, aTrans);
        }
        List<Task> existingTasks = [
            SELECT Id, whatid, cel_Customer_Task_Type__c
            FROM Task
            WHERE
                WhatId IN :mapTransactions.keySet()
                AND (Subject = :taskMetadataMap.get('almost_top_client_meta').cel_task__c
                OR cel_Customer_Task_Type__c = 'UPG')
                AND createdDate > :System.now().AddDays(-90)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        /**
         * On créé la tâche almost top client pour ces conditions :
         * Si le client est VIC est que le total sales pour les 12 derniers mois 48000 euros ou plus
         * Si le client est ('FASHC','BAGLR', 'PREREP') et que le total sales pour les 12 derniers mois 9000 euros ou plus
         */
        for (Id anId : mapTransactions.keySet()) {
            if (!mapOfTaskRelatedToAccount.containsKey(anId)) {
                Task taskToAdd = CEL_Task_Helper.createTask(
                    taskMetadataMap.get('almost_top_client_meta'),
                    mapTransactions.get(anId).cel_AccountId__r.OwnerId,
                    'UPG',
                    mapTransactions.get(anId).cel_transaction_real_date__c.date(),
                    anId,
                    null,
                    mapTransactions.get(anId).Id,
                    null,
                    null,
                    null
                );
                taskToInsert.add(taskToAdd);
            }
        }
        if (!taskToInsert.isEmpty()) {
            insert taskToInsert;
        }
    }

    global void finish(Database.BatchableContext BC) {
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_BatchAlmostTopClientGenerator());
    }

    global static void schedule() {
        System.schedule('Batch to create Almost top client tasks', '0 0 3 * * ? *', new CEL_BatchAlmostTopClientGenerator());
    }
}