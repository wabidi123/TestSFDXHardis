global class CEL_BatchEnrichTasksGenerator implements Database.Batchable<sObject>, Schedulable {
    public static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    public Date aDate = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('enrich_followup_meta').cel_start_date__c));
    static Map<String, user> mapContactUser = CEL_UserMgr.getMapContactsUsers();

    public CEL_BatchEnrichTasksGenerator() {

    }

    public CEL_BatchEnrichTasksGenerator(Date startDateIn) {
        aDate = startDateIn;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    id,
                    cel_is_global_contactability__c,
                    cel_main_SA__c,
                    cel_FLEN_active__c,
                    cel_id_check__c,
                    cel_segment_value_label__c,
                    cel_high_potential_score_enrich__c,
                    cel_creation_date__c,
                    OwnerId
                FROM Account
                WHERE
                    recordtypeid =: CEL_Constants.peronAccountRtID
                    AND DAY_ONLY(CreatedDate) = :aDate
                    AND cel_is_global_contactability__c = TRUE
                    AND cel_main_SA__c != NULL
                    AND cel_FLEN_active__c = FALSE
                    AND cel_id_check__c = FALSE
                    AND cel_segmentation__c = 'PR'
                    AND cel_high_potential_score_enrich__c >= 7
                    AND cel_main_store__r.cel_store_distribution_channel__c != 'DIGITAL'
            ]
        );
    }
    public void execute(Database.BatchableContext BC, List<Account> items) {
        set<id> setIds = new Set<id>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        list<task> taskToInsert = new List<task>();

        for (account acc : items) {
            setIds.add(acc.id);
        }

        List<Task> existingTasks = [
            SELECT Id, whatid, cel_Customer_Task_Type__c
            FROM Task
            WHERE WhatId IN :setIds AND (Subject = :taskMetadataMap.get('enrich_followup_meta').cel_task__c OR cel_Customer_Task_Type__c = 'EPR')
        ];

        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        for (account acct : items) {
            User salesAssociate;
            if (mapContactUser.containsKey(acct.cel_main_SA__c)) {
                salesAssociate = mapContactUser.get(acct.cel_main_SA__c);
            }
            if (!mapOfTaskRelatedToAccount.containsKey(acct.id) && salesAssociate != null) {
                Task taskToAdd = CEL_Task_Helper.createTask(
                    taskMetadataMap.get('enrich_followup_meta'),
                    salesAssociate.Id,
                    'EPR',
                    acct.cel_creation_date__c,
                    acct.id,
                    null,
                    null,
                    null,
                    CEL_Constants.TaskClientelingID,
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
        Database.executeBatch(new CEL_BatchEnrichTasksGenerator());
    }

    global static void schedule() {
        System.schedule('Batch to create enrich tasks', '0 0 3 * * ? *', new CEL_BatchEnrichTasksGenerator());
    }
}