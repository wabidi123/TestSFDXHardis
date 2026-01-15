public with sharing class CEL_Task_Helper {
    static Map<String, cel_email_task__mdt> emailTaskCustomMetadata = CEL_CustomMetadataMgr.getMapMetadatas();
    static Map<String, Account> RepairCenterMap = CEL_Constants.getRCByCodeRC();
    static Map<String, String> claimStatusLabelMap = getClaimStatusLabel();
    static Map<id, user> mapUsers = CEL_UserMgr.getMapUsers();
    static Map<String, Id> mapTemplates = getMapTemplates();

    public static Task createTask(
        cel_email_task__mdt metadata,
        Id taskOwnerId,
        String taskType,
        Date taskDate,
        Id whatId,
        Id whoId,
        Id aTransactionId,
        Case aCase,
        Id recordtType,
        Id rmId
    ) {
        User taskOwner;
        String taskBundleKey = taskType;
        if (mapUsers.containsKey(taskOwnerId)) {
            taskOwner = mapUsers.get(taskOwnerId);
        }
        //Create Task
        Task aTask = new Task();
        if (recordtType != null) {
            aTask.recordtypeId = recordtType;
        }
        aTask.OwnerId = taskOwnerId;
        aTask.ActivityDate = setDate(taskDate, metadata, 'cel_due_date__c');
        aTask.cel_End_Date__c = ConvertDateWhithinTimeZone(setDate(taskDate, metadata, 'cel_end_date__c'), taskOwnerId);
        aTask.Status = CEL_Constants.taskStatusMap.get('Open_Status');
        aTask.WhatId = whatId;
        aTask.WhoId = whoId;
        aTask.cel_transaction__c = aTransactionId;
        aTask.cel_Customer_Task_Type__c = taskType;
        aTask.cel_reassigned_SA__c = rmId;
        aTask.Subject = metadata != null ? metadata.cel_task__c : null;
        aTask.Description = metadata != null ? metadata.cel_description__c : null;
        if (aCase != null) {
            aTask.cel_ccare_case__c = aCase.Id;
            aTask.cel_ccare_claim_creation_date__c = aCase.CreatedDate.date();
            aTask.cel_ccare_claim_number__c = aCase.CaseNumber;
            aTask.cel_ccare_case_origin__c = aCase.Origin;
            aTask.cel_claim_status__c = aCase.cel_ccare_claim_status__c;
            aTask.cel_ccare_claim_request_type__c = aCase.cel_ccare_request_type__c;
            aTask.cel_ccare_claim_source__c = aCase.cel_ccare_claim_source__r.name;
            aTask.cel_ccare_client_name__c = aCase.cel_ccare_client_name__c != null
                ? aCase.cel_ccare_client_name__c
                : aCase.cel_ccare_client_SF_name__c;
            if (System.Label.cel_SA_Status.contains(aCase.cel_ccare_claim_status__c)) {
                aTask.cel_ccare_claim_unit_assignment__c = aCase.cel_ccare_claim_source__c;
            } else if (System.Label.cel_RC_Status.contains(aCase.cel_ccare_claim_status__c)) {
                if (RepairCenterMap.get(aCase.cel_ccare_repair_center_location__c) != null) {
                    aTask.cel_ccare_claim_unit_assignment__c = RepairCenterMap.get(aCase.cel_ccare_repair_center_location__c).id;
                }
            }
            aTask.Subject = claimStatusLabelMap.get(aCase.cel_ccare_claim_status__c);
            taskBundleKey = aCase.cel_ccare_claim_status__c;
        }

        if (taskOwner != null && taskBundleKey != null) {
            translateTask(aTask, taskOwner.cel_Retail_User_Spoken_Language__c, taskBundleKey, taskOwner.ProfileId);
        }
        return aTask;
    }

    public static cel_email_task__mdt getMetaFromCase(String taskType, String claimStatus) {
        String key = String.join(new List<String>{ taskType, claimStatus }, '_');
        return emailTaskCustomMetadata.get(key);
    }

    public static String getTaskTypeFromCase(String claimStatus) {
        if (claimStatus != null && System.Label.cel_CC_Status.contains(claimStatus)) {
            return 'CCR';
        }
        return null;
    }

    public static Map<String, String> getClaimStatusLabel() {
        Map<String, String> pickListValuesList = new Map<String, String>();
        Schema.DescribeFieldResult fieldResult = Case.cel_ccare_claim_status__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry pickListVal : ple) {
            pickListValuesList.put(pickListVal.getValue(), pickListVal.getLabel());
        }
        return pickListValuesList;
    }

    public static void translateTask(Task aTask, String ownerSpokenLanguage, String taskBundleKey, Id profileId) {
        String subject;
        String description;
        linkTemplateToTask(aTask, taskBundleKey, ownerSpokenLanguage, profileId);
        if (
            !String.isEmpty(ownerSpokenLanguage) &&
            !String.isEmpty(taskBundleKey) &&
            Cel_Task_Bundle.taskTypes.containsKey(taskBundleKey) &&
            Cel_Task_Bundle.taskTypes.get(taskBundleKey).containsKey(ownerSpokenLanguage)
        ) {
            subject = Cel_Task_Bundle.taskTypes.get(taskBundleKey).get(ownerSpokenLanguage).get('subject');
            description = Cel_Task_Bundle.taskTypes.get(taskBundleKey).get(ownerSpokenLanguage).get('description');
        }
        aTask.Subject = !String.isEmpty(subject) ? subject : aTask.Subject;
        aTask.Description = !String.isEmpty(description) ? description : aTask.Description;
    }

    public static void linkTemplateToTask(Task aTask, String taskBundleKey, String ownerSpokenLanguage, Id profileId) {
        String seller = profileId == CEL_Constants.cscProfileID ? 'CSC' : 'RETAIL';
        String key;
        if (String.isEmpty(ownerSpokenLanguage) || !System.Label.cel_task_template_languages.contains(ownerSpokenLanguage)) {
            ownerSpokenLanguage = 'ENG';
        }
        if (!String.isEmpty(taskBundleKey) && !String.isEmpty(ownerSpokenLanguage)) {
            key = String.join(new List<String>{ taskBundleKey, ownerSpokenLanguage, seller }, '_');
        }
        if (!String.isEmpty(key) && mapTemplates.containsKey(key)) {
            aTask.cel_task_template__c = mapTemplates.get(key);
        }
    }

    public static Map<String, Id> getMapTemplates() {
        Map<String, Id> mapTemplates = new Map<String, Id>();
        List<cel_task_template__c> taskTemplates = [SELECT Id, cel_external_id__c, cel_task_template__c FROM cel_task_template__c];
        for (cel_task_template__c aTaskTemp : taskTemplates) {
            mapTemplates.put(aTaskTemp.cel_external_id__c, aTaskTemp.Id);
        }
        return mapTemplates;
    }

    public static date ConvertDateWhithinTimeZone(date dt, Id ownerId) {
        if (mapUsers.containsKey(ownerId) && dt != null) {
            Date ConvertedDate = Date.valueOf(
                Datetime.newInstanceGmt(dt.year(), dt.month(), dt.day(), 0, 0, 0)
                    .format('yyyy-MM-dd', String.valueof(mapUsers.get(ownerId).TimeZoneSidKey))
            );
            return ConvertedDate;
        }
        return dt;
    }

    public static Date setDate(Date taskDate, cel_email_task__mdt metadata, String apiName) {
        if (metadata != null && metadata.get(apiName) != null && taskDate != null) {
            return taskDate.adddays(Integer.valueOf(metadata.get(apiName)));
        }
        return null;
    }
    // Owner assignation for ECOM/ CAM TASK, JIRA Evolution : 3152 / 3094
    public static void assignationRulesForTasks(List<Task> tasksToCalculate) {
        //Store codes from new field owner store in tasks
        List<String> storeCodes = new List<String>();
        //Group usersIds by store code
        Map<String, List<Id>> mapSAByStoreCode = new Map<String, List<Id>>();

        // set contains the ids of sales associates with tasks done
        Set<Id> salesAssociatesWithTasksDone = new Set<Id>();

        // Map to count number of task OPEN for each sales associates
        Map<Id, Integer> countTasksBySA = new Map<Id, Integer>();

        for (Task aTask : tasksToCalculate) {
            storeCodes.add(aTask.cel_owner_store__c);
        }
        List<User> users = CEL_UserMgr.getMainSaEligible(storeCodes);

        for (User aUser : users) {
            String storeCode = aUser.cel_CEGID_Main_Store_Name__c;
            if (!mapSAByStoreCode.containsKey(storeCode)) {
                mapSAByStoreCode.put(storeCode, new List<Id>());
            }
            mapSAByStoreCode.get(storeCode).add(aUser.Id);
        }

        //Done tasks for users that got store codes in scope
        List<Task> allTasksDone = [
            SELECT Id, OwnerId
            FROM Task
            WHERE OwnerId IN :users AND cel_Activity_Status__c = 'DONE' AND cel_task_completion_date__c >= LAST_N_DAYS:7
        ];

        // fill a Set with Done tasks owners
        for (Task aTask : allTasksDone) {
            salesAssociatesWithTasksDone.add(aTask.OwnerID);
        }

        // get the numbber of tasks open for each sales associates
        List<AggregateResult> tasksOpen = [
            SELECT COUNT(Id) aCount, OwnerId
            FROM Task
            WHERE cel_Activity_Status__c IN ('TODO', 'LATE') AND OwnerId IN :users
            GROUP BY OwnerId
            ORDER BY COUNT(Id) ASC
        ];

        // fill the map
        for (AggregateResult result : tasksOpen) {
            countTasksBySA.put((Id) result.get('OwnerId'), (Integer) result.get('aCount'));
        }
        //Set number of tasks at 0 for users not selected in the aggregateResult
        for (User aUser : users) {
            if (!countTasksBySA.containsKey(aUser.id)){
                countTasksBySA.put(aUser.id, 0);
            }
        }
        // Sort the users within each store
        for (String storeCode : mapSAByStoreCode.keySet()) {
            List<Id> userIds = mapSAByStoreCode.get(storeCode);
            userIds.sort(new CEL_TaskCountComparator(countTasksBySA));
            mapSAByStoreCode.put(storeCode, userIds);
        }
        for (Task aTask : tasksToCalculate) {
            if (mapSAByStoreCode.containsKey(aTask.cel_owner_store__c)) {
                //Iterate through owners for each store code
                for (Id anId : mapSAByStoreCode.get(aTask.cel_owner_store__c)) {
                    //Check if owner have a done task in last 7 days
                    if (salesAssociatesWithTasksDone.contains(anId)) {
                        aTask.OwnerId = anId;
                        break;
                    }
                }
                //If owner still queue then all owners don't have a done task --> Assign randomly
                if (CEL_UserMgr.mapQueues.containsKey(aTask.OwnerId) && mapSAByStoreCode.get(aTask.cel_owner_store__c).size() > 0) {
                    aTask.OwnerId = mapSAByStoreCode.get(aTask.cel_owner_store__c).get(0);

                }
                if (!CEL_UserMgr.mapQueues.containsKey(aTask.OwnerId) ){
                    // Increment numbers of tasks after each assignation
                    countTasksBySA.put(aTask.OwnerId, countTasksBySA.get(aTask.OwnerId) + 1);
                //ReSort owners after each assignation
                List<Id> userIds = mapSAByStoreCode.get(aTask.cel_owner_store__c);
                userIds.sort(new CEL_TaskCountComparator(countTasksBySA));
                mapSAByStoreCode.put(aTask.cel_owner_store__c, userIds);
                }
            }
        }
    }
}