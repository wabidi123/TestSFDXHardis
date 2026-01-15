global class CEL_BatchWelcomeGenerator implements Database.Batchable<sObject>, Schedulable {

    protected Map <String, cel_email_task__mdt> taskMetadataMap =  CEL_CustomMetadataMgr.getMapMetadatas();
    Public Date aDate = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('welcome_meta').cel_start_date__c));

    global CEL_BatchWelcomeGenerator() {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    cel_AccountId__c,
                    cel_Total_Net_Value_local_tax_inc_EUR__c,
                    cel_transaction_real_date__c,
                    cel_AccountId__r.cel_local_customer__c,
                    cel_AccountId__r.RecordTypeId,
                    cel_AccountId__r.OwnerId,
                    cel_AccountId__r.Owner.cel_CEGID_Retail_User_Code__c,
                    cel_AccountId__r.cel_transactions_nb_calculated__c,
                    (SELECT Id, cel_sale_associate__r.cel_ext_sale_associate_code__c  
                    FROM Transactions_Line__r 
                    WHERE cel_sale_associate__r.cel_ext_sale_associate_code__c != null
                    ORDER BY CreatedDate desc LIMIT 1 )
                FROM cel_Transaction__c
                WHERE
                    cel_AccountId__r.RecordTypeId = :CEL_Constants.peronAccountRtID
                    AND DAY_ONLY(cel_transaction_real_date__c) = :aDate
                    AND cel_Total_Net_Value_local_tax_inc_EUR__c > 500
                    AND cel_transaction_type__c = 'SAM'
                    AND cel_AccountId__r.cel_main_store__c != NULL
                    AND cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c != NULL
                    AND cel_AccountId__r.cel_main_store__r.cel_Is_Seamless_Active__c = TRUE
                    AND cel_AccountId__r.cel_is_global_contactability__c = TRUE
                    AND cel_AccountId__r.cel_FLEN_Active__c = FALSE
                    AND cel_AccountId__r.cel_is_eco_guest__c = FALSE
                    AND cel_AccountId__r.Owner.cel_Main_SA_Eligible__c = TRUE
                    AND cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES (:taskMetadataMap.get('welcome_meta').cel_task__c)
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_Transaction__c> items) {
        Set<Id> accountsIds = new Set<Id>();
        List<Task> taskToInsert = new List<Task>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();

        for (cel_Transaction__c aTrans : items) {
            accountsIds.add(aTrans.cel_AccountId__c);
        }

        List<Task> existingTasks = [
            SELECT Id, WhatId, cel_Customer_Task_Type__c
            FROM Task
            WHERE
                WhatId IN :accountsIds
                AND (Subject = :taskMetadataMap.get('welcome_meta').cel_task__c
                OR cel_Customer_Task_Type__c = 'WE')
                AND CreatedDate > :System.now().addDays(-90)
                AND CreatedDate < :System.now()
        ];

        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        for (cel_Transaction__c aTrans : items) {
            /**
             * On créé la tâche thank you note pour ces conditions :
             * Si le client est local est que le prix de la transaction est 2000 euros ou plus
             * Si le client est local et que c'est un premier achat de plus de 500 euros
             * Si le client est tourist est que c'est un premier achat de plus de 2000 euros
             *
             * if the Sales Associate related to the task is the same as the client’s main sales Associate.
             */
            if (
                !mapOfTaskRelatedToAccount.containsKey(aTrans.cel_AccountId__c) &&
                ((!aTrans.cel_AccountId__r.cel_local_customer__c &&
                aTrans.cel_AccountId__r.cel_transactions_nb_calculated__c == 1 &&
                aTrans.cel_Total_Net_Value_local_tax_inc_EUR__c >= 2000) ||
                (aTrans.cel_AccountId__r.cel_local_customer__c &&
                ((aTrans.cel_AccountId__r.cel_transactions_nb_calculated__c == 1 && aTrans.cel_Total_Net_Value_local_tax_inc_EUR__c >= 500) ||
                (aTrans.cel_AccountId__r.cel_transactions_nb_calculated__c != 1 && aTrans.cel_Total_Net_Value_local_tax_inc_EUR__c >= 2000))))
                && !aTrans.Transactions_Line__r.isEmpty()
                && aTrans.cel_AccountId__r.Owner.cel_CEGID_Retail_User_Code__c == aTrans.Transactions_Line__r[0].cel_sale_associate__r.cel_ext_sale_associate_code__c
            ) {
                Task taskToAdd = CEL_Task_Helper.createTask(
                    taskMetadataMap.get('welcome_meta'),
                    aTrans.cel_AccountId__r.OwnerId,
                    'WE',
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
        }

        if (!taskToInsert.isEmpty()) {
            insert taskToInsert;
        }
    }

    global void finish(Database.BatchableContext BC) {
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_BatchWelcomeGenerator());
    }

    global static void schedule() {
        System.schedule('Batch to create Thank you tasks', '0 0 3 * * ? *', new CEL_BatchWelcomeGenerator());
    }
}