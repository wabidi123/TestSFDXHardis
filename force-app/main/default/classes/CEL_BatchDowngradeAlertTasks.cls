global class CEL_BatchDowngradeAlertTasks implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    protected Id masterRecordTypeId;
    protected Integer daysBefore;
    protected Integer daysAfter;
    protected Integer dueDate;
    protected String taskSubject;
    protected String taskTemplate;
    protected Date lastOutreachDate ;
    protected Set<String> concernedSegments;

    protected String emailTaskToBatch;

    public void execute(SchedulableContext context) {
        Database.executeBatch(this);
    }

    global CEL_BatchDowngradeAlertTasks(String emailTask) {
        this.masterRecordTypeId = CEL_Constants.peronAccountRtID;
        this.emailTaskToBatch = emailTask;
    }

    /**
     * start: Call when the batch begin
     * @param  {BatchableContext} BC
     * @return Database.QueryLocator
     */
    global Database.QueryLocator start(Database.BatchableContext BC) {
        cel_email_task__mdt taskCustomMetadata = CEL_CustomMetadataMgr.getRelatedTaskCustomMetadata(emailTaskToBatch);

        //setting the custom metadata to create the task
        this.daysBefore = Integer.valueOf(taskCustomMetadata.cel_start_date__c);
        this.daysAfter = Integer.valueOf(taskCustomMetadata.cel_end_date__c);
        this.taskSubject = taskCustomMetadata.cel_task__c;
        this.dueDate = Integer.valueOf(taskCustomMetadata.cel_due_date__c);
        this.lastOutreachDate = Date.today().addDays(-30);

        this.concernedSegments = CEL_CustomMetadataMgr.getConcernedSegmentSet(taskCustomMetadata.Id);

        this.taskTemplate = taskCustomMetadata.cel_description__c;

        List<User> activeUsersList = [SELECT Id FROM User WHERE IsActive = TRUE AND (NOT NAME LIKE '%Interface User%') AND (NOT NAME LIKE '%ssis%')];

        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    Name,
                    OwnerId,
                    cel_birthdate_day__c,
                    cel_birthdate_month__c,
                    cel_segmentation__c,
                    cel_last_purchase_date__c,
                    cel_local_customer__c
                FROM Account
                WHERE
                    RecordTypeId = :masterRecordTypeId
                    AND cel_segmentation__c IN :concernedSegments
                    AND cel_last_purchase_date__c = :Date.today().addDays(-daysBefore)
                    AND cel_last_outreach_date__c != null
                    AND cel_last_outreach_date__c < :lastOutreachDate
                    AND cel_main_store__r.cel_Is_Seamless_Active__c = TRUE
                    AND cel_is_global_contactability__c = TRUE
                    AND cel_FLEN_Active__c = FALSE
                    AND cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES (:taskSubject)
                    AND OwnerId IN :activeUsersList
            ]
        );
    }

    /**
     * execute: Call when the start method retrieve data
     * @param  {BatchableContext} BC
     * @param [{LIst<Account>}] items
     */
    global void execute(Database.BatchableContext BC, List<Account> items) {
        List<Task> tasksList = new List<Task>();
        cel_email_task__mdt taskCustomMetadata = CEL_CustomMetadataMgr.getRelatedTaskCustomMetadata(emailTaskToBatch);
        for (Integer i = items.size() - 1; i >= 0; i--) {
            if (
                !items.get(i).cel_local_customer__c && items.get(i).cel_segmentation__c.equals('VIC') ||
                !items.get(i).cel_local_customer__c && items.get(i).cel_segmentation__c.equals('PREREP')
            ) {
                items.remove(i);
            }
        }

        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();

        List<Task> existingTasks = [
            SELECT Id, OwnerId, WhatId, Subject, Status, Description, cel_Activity_Closure_Reason__c, cel_Activity_Status__c, createdDate
            FROM Task
            WHERE WhatId IN :items AND Subject = :taskSubject AND createdDate > :System.now().AddDays(-150) AND createdDate < :System.now()
        ];

        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        if (items != null && !items.isEmpty()) {
            for (Account a : items) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    Task taskToAdd = CEL_Task_Helper.createTask(
                        taskCustomMetadata,
                        a.OwnerId,
                        null,
                        a.cel_last_purchase_date__c,
                        a.Id,
                        null,
                        null,
                        null,
                        null,
                        null
                    );
                    tasksList.add(taskToAdd);
                }
            }

            Database.insert(tasksList);
        }
    }

    /**
     * finish: Call at the end of the batch
     * @param  {BatchableContext} BC
     */
    global void finish(Database.BatchableContext BC) {
    }
}