global class CEL_Batch_Task_From_Campaign implements Database.Batchable<sObject>, Database.Stateful {
    String aDescription;
    String CampaignId;
    String orderBy;
    String filterBy;
    Integer max;
    String assignationRule;
    Campaign camp;
    List<Task> existingTasks = new List<Task>();
    static Map<Id, Account> mapStores = new Map<Id, Account>(
        [SELECT Id, cel_store_code_Y2__c FROM Account WHERE RecordType.name = 'Store' AND cel_store_status__c = 'Open']
    );
    static id ownerTaskID = [SELECT id FROM Group WHERE type = 'Queue' AND developerName = 'cel_cam_task_assignation' LIMIT 1].id;

    public CEL_Batch_Task_From_Campaign(String aDescription, Campaign camp, String orderBy, String filterBy, Integer max, String assignationRule) {
        this.aDescription = aDescription;
        this.camp = camp;
        this.campaignId = camp.Id;
        this.orderBy = orderBy;
        this.filterBy = filterBy;
        this.max = max;
        this.assignationRule = assignationRule;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(buildQuery(CampaignId, orderBy, filterBy));
    }

    global void execute(Database.BatchableContext BC, List<cel_Campaign_Member_Status__c> campaignMembers) {
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        Map<Id, Integer> taskCountByOwner = new Map<Id, Integer>();
        List<Task> tasksList = new List<Task>();
        List<id> myAccounts = new List<id>();
        List<Task> tasksToCalculateOwner = new List<Task>();

        for (cel_Campaign_Member_Status__c myMember : campaignMembers) {
            myAccounts.add(myMember.cel_Member_Name__c);
        }

        existingTasks.addAll(
            [
                SELECT Id, OwnerId, WhatId, Subject, Status, Description, cel_Activity_Closure_Reason__c, cel_Activity_Status__c
                FROM Task
                WHERE WhatId IN :myAccounts AND Subject = :camp.Name AND cel_CAM__c = TRUE AND cel_CAM_ID__c != NULL
            ]
        );

        for (Task aTask : existingTasks) {
            mapOfTaskRelatedToAccount.put(aTask.WhatId, aTask);
            Id ownerId = aTask.OwnerId;
            if (taskCountByOwner.containsKey(ownerId)) {
                taskCountByOwner.put(ownerId, taskCountByOwner.get(ownerId) + 1);
            } else {
                taskCountByOwner.put(ownerId, 1);
            }
        }

        if (campaignMembers.size() > 0) {
            if (max == null) {
                for (cel_Campaign_Member_Status__c member : campaignMembers) {
                    if (!mapOfTaskRelatedToAccount.containsKey(member.cel_Member_Name__c)) {
                        if (
                            assignationRule.equals('OTHER') &&
                            member.cel_Member_Name__r?.cel_customer_nearest_store__c != null &&
                            mapStores.containsKey(member.cel_Member_Name__r?.cel_customer_nearest_store__c) &&
                            ownerTaskID != null
                        ) {
                            Task aTask = CEL_TaskMgr.createTaskFromCampaign(member, camp, aDescription, 'CAM');
                            tasksToCalculateOwner.add(assignTaskToQueue(aTask, ownerTaskID, member));
                        } else {
                            tasksList.add(CEL_TaskMgr.createTaskFromCampaign(member, camp, aDescription, 'CAM'));
                        }
                    }
                }
            } else {
                Map<Id, Integer> maxTaskCreation = getNewMaxBySA(taskCountByOwner, max);
                for (cel_Campaign_Member_Status__c member : campaignMembers) {
                    if (!mapOfTaskRelatedToAccount.containsKey(member.cel_Member_Name__c)) {
                        if (assignationRule.equals('ASSIGNATION CAM')) {
                            Id owner = member.cel_Member_Name__r.OwnerId;
                            if (!maxTaskCreation.containsKey(owner)) {
                                tasksList.add(CEL_TaskMgr.createTaskFromCampaign(member, camp, aDescription, 'CAM'));
                                maxTaskCreation.put(owner, max - 1);
                            } else if (maxTaskCreation.get(owner) > 0 && maxTaskCreation.get(owner) < max) {
                                tasksList.add(CEL_TaskMgr.createTaskFromCampaign(member, camp, aDescription, 'CAM'));
                                maxTaskCreation.put(owner, maxTaskCreation.get(owner) - 1);
                            }
                        }
                        // New owner assignation rule : Assign CAM task to the main SA of the nearest store. JIRA evolution : 3094
                        else if (
                            assignationRule.equals('OTHER') &&
                            member.cel_Member_Name__r?.cel_customer_nearest_store__c != null &&
                            mapStores.containsKey(member.cel_Member_Name__r?.cel_customer_nearest_store__c) &&
                            ownerTaskID != null
                        ) {
                            Task aTask = CEL_TaskMgr.createTaskFromCampaign(member, camp, aDescription, 'CAM');
                            tasksToCalculateOwner.add(assignTaskToQueue(aTask, ownerTaskID, member));
                        }
                    }
                }
            }
        }
        if (tasksToCalculateOwner.size() > 0) {
            insert tasksToCalculateOwner;
        }
        if (tasksList.size() > 0) {
            database.insert(tasksList);
            existingTasks.addAll(tasksList);
        }
    }

    global void finish(Database.BatchableContext BC) {
        // store assignation rule in the campaign
        camp.cel_assignation_rule__c = assignationRule;
        update camp;
    }

    public static Map<Id, Integer> getNewMaxBySA(Map<Id, Integer> countTasksForAnSA, Integer maxTasks) {
        Map<Id, Integer> maxTaskCreation = new Map<Id, Integer>();
        for (Id ownerId : countTasksForAnSA.keySet()) {
            if (countTasksForAnSA.get(ownerId) >= maxTasks) {
                maxTaskCreation.put(ownerId, 0);
            } else {
                maxTaskCreation.put(ownerId, maxTasks - countTasksForAnSA.get(ownerId));
            }
        }
        return maxTaskCreation;
    }

    public static Task assignTaskToQueue(Task atask, id ownerTaskID, cel_Campaign_Member_Status__c member) {
        atask.OwnerId = ownerTaskID;
        atask.cel_owner_store__c = mapStores.get(member.cel_Member_Name__r?.cel_customer_nearest_store__c).cel_store_code_Y2__c;
        return atask;
    }

    public static String buildQuery(Id CampaignId, String orderBy, String filterBy) {
        String order = orderBy == null ? 'ASC' : orderby;
        String query =
            'SELECT ' +
            'id, ' +
            'cel_Member_Name__c, ' +
            'cel_Member_Name__r.OwnerId, ' +
            'cel_Member_Name__r.cel_customer_nearest_store__c, ' +
            'cel_Member_Name__r.Owner.IsActive, ' +
            'cel_Member_Name__r.cel_is_global_contactability__c, ' +
            'cel_Member_Name__r.cel_FLEN_Active__c ' +
            'FROM cel_Campaign_Member_Status__c ' +
            'WHERE ' +
            'cel_Member_Name__r.cel_is_global_contactability__c = TRUE ' +
            'AND cel_Member_Name__r.Owner.IsActive = TRUE ' +
            'AND cel_Member_Name__r.RecordTypeId = \'' +
            CEL_Constants.peronAccountRtID +
            '\' ' +
            'AND cel_Member_Name__r.cel_FLEN_Active__c = FALSE ' +
            'AND cel_Campaign__c = \'' +
            CampaignId +
            '\'';
        if (!String.isEmpty(filterBy)) {
            query += ' ORDER BY cel_Member_Name__r.' + filterBy + ' ' + order + ' NULLS LAST';
        }
        return query;
    }
}