public class CEL_TaskTriggerHandler extends TriggerHandler {
    private List<Task> newItems;
    private Map<Id, Task> oldItemMap;
    private Map<Id, Task> itemMap;
    static Map<String, cel_content_omni_task__mdt> TaskOmniContent = CEL_CustomMetadataMgr.getMapOmniMetadata();
    static Map<id, user> mapUsers = CEL_UserMgr.getMapUsers();

    public CEL_TaskTriggerHandler() {
        this.newItems = (List<Task>) Trigger.new;
        this.oldItemMap = (Map<Id, Task>) Trigger.oldMap;
        this.itemMap = (Map<Id, Task>) Trigger.newMap;
    }
    public override String getHandlerName() {
        return 'CEL_TaskTriggerHandler';
    }
    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        Set<id> accountIds = new Set<Id>();
        List<Task> tasksToCalculateOwner = new List<Task>();
        List<Task> tasksToTranslate = new List<Task>();
        List<Account> accountsList = new List<Account>();
        //Task Omi Traduction
        for (Task aTask : newItems) {
            if (aTask.cel_customer_task_type__c == 'OMN' && String.isEmpty(aTask.cel_action_type__c)) {
                String aTaskStatus = null;

                String OrderId = aTask.cel_omni_order_id__c != null ? aTask.cel_omni_order_id__c : '';
                if (!String.isEmpty(OrderId)) {
                    aTaskStatus =
                        aTask.cel_order_status__c.tolowercase() +
                        '_' +
                        string.valueOf(aTask.cel_is_suborder__c) +
                        '_' +
                        OrderId.substring(0, 3);
                }

                if (String.isEmpty(aTaskStatus) || !TaskOmniContent.containskey(aTaskStatus)) {
                    aTaskStatus = aTask.cel_order_status__c.tolowercase() + '_' + string.valueOf(aTask.cel_is_suborder__c);
                }

                if (TaskOmniContent.containskey(aTaskStatus)) {
                    String DescriptionCMT = TaskOmniContent.get(aTaskStatus).cel_description_EN__c;
                    String Subject = TaskOmniContent.get(aTaskStatus).cel_subject_EN__c;
                    if (mapUsers.containskey(aTask.OwnerId) && mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c != null) {
                        if (mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c == 'JPN') {
                            DescriptionCMT = TaskOmniContent.get(aTaskStatus).cel_description_JP__c;
                            Subject = TaskOmniContent.get(aTaskStatus).cel_subject_JP__c;
                        } else if (mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c == 'ZHO') {
                            DescriptionCMT = TaskOmniContent.get(aTaskStatus).cel_description_CHI_S__c;
                            Subject = TaskOmniContent.get(aTaskStatus).cel_subject_CHI_S__c;
                        } else if (mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c == 'CHT') {
                            DescriptionCMT = TaskOmniContent.get(aTaskStatus).cel_description_CHI_TR__c;
                            Subject = TaskOmniContent.get(aTaskStatus).cel_subject_CHI_TR__c;
                        } else if (mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c == 'KOR') {
                            DescriptionCMT = TaskOmniContent.get(aTaskStatus).cel_description_KOR__c;
                            Subject = TaskOmniContent.get(aTaskStatus).cel_subject_KOR__c;
                        }
                    }
                    aTask.Description = !String.isEmpty(DescriptionCMT) ? DescriptionCMT.replaceAll('\\[' + '.*' + '\\]', OrderId) : null;
                    aTask.subject = subject;
                }
            }
            if (aTask.whatid != null) {
                accountIds.add(aTask.whatid);
            }
            // Owner assignation for jira evolution 3094
            // Get all task that have cel_owner_store__c not null AND a queue owner to calculate the new SA
            if (String.isNotEmpty(aTask.cel_owner_store__c) && CEL_UserMgr.mapQueues.containsKey(aTask.OwnerId)) {
                tasksToCalculateOwner.add(aTask);
                if (aTask.cel_origin__c == 'SOM') {
                    tasksToTranslate.add(aTask);
                }
            }
        }

        if (accountIds.size() > 0) {
            Map<Id, Account> accountMap = new Map<Id, Account>(
                [
                    SELECT id, cel_customer_main_store__c, cel_local_customer__c, cel_main_SA__c, cel_segmentation__c
                    FROM account
                    WHERE id IN :accountIds
                ]
            );
            if (!accountMap.isEmpty()) {
                for (Task aTask : newItems) {
                    Account relatedAccount = accountMap.get(aTask.whatid);
                    if (relatedAccount != null) {
                        aTask.cel_ms_tracking__c = relatedAccount.cel_customer_main_store__c;
                        aTask.cel_msa_tracking__c = relatedAccount.cel_main_SA__c;
                        aTask.cel_segmentation_tracking__c = relatedAccount.cel_segmentation__c;
                        aTask.cel_local_tourist_tracking__c = relatedAccount.cel_local_customer__c;
                    }
                }
            }
        }
        if (tasksToCalculateOwner.size() > 0) {
            CEL_Task_Helper.assignationRulesForTasks(tasksToCalculateOwner);
        }
        if (tasksToTranslate.size() > 0) {
            CEL_OMS_Task_Helper.translateTaskFromList(tasksToTranslate);
        }
    }
    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        set<id> AccountIds = new Set<Id>();
        for (Task aTask : newItems) {
            if (aTask.AccountId != null && aTask.cel_Activity_Status__c == 'DONE') {
                AccountIds.add(aTask.AccountId);
            }
        }
        if (AccountIds.size() > 0) {
            updateLastOutreachDate(AccountIds, newItems);
        }

        if (System.IsBatch() == false && System.isFuture() == false && !Test.isRunningTest()) {
            CEL_PlatformEvent_Helper.getTasksForSeamlessNotifications(itemMap.keySet());
        }
    }

    /**
     * Trigger handle on before update
     */
    public override void beforeUpdate() {
        set<id> AccountIds = new Set<Id>();
        set<id> OwnerId = new Set<Id>();

        List<Account> accountToUpdate = new List<Account>();
        List<Task> tasksToTranslate = new List<Task>();
        Map<id, user> systemUsers = CEL_UserMgr.getSystemUsers();
        Date today = Date.today();
        for (Task aTask : newItems) {
            if (
                (oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'DONE' && oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'NOTD') &&
                (aTask.cel_Activity_Status__c == 'DONE' ||
                aTask.cel_Activity_Status__c == 'NOTD')
            ) {
                aTask.Status = 'CLOSED';
                OwnerId.add(aTask.ownerid);
                aTask.cel_task_completion_date__c = today;
            }

            if (
                oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'DONE' &&
                oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'NOTD' &&
                aTask.cel_Activity_Status__c == 'DONE'
            ) {
                AccountIds.add(aTask.WhatId);
            }
            if (oldItemMap.get(aTask.ID).OwnerId != aTask.ownerId && !systemUsers.containskey(userinfo.getUserId())) {
                aTask.cel_manually_reallocated__c = true;
            }
            if (aTask.Status == 'CLOSED' && aTask.RecordTypeId == CEL_Constants.TaskClientelingID && aTask.cel_customer_Task_Type__c == 'BIS') {
                aTask.cel_external_id__c = null;
                aTask.cel_Activity_Status__c = 'DONE';
            }
            Id oldOwnerId = oldItemMap.get(aTask.ID)?.OwnerId;
            if (
                aTask.cel_origin__c == 'SOM' &&
                oldOwnerId != aTask.OwnerId &&
                mapUsers.get(oldOwnerId)?.cel_Retail_User_Spoken_Language__c != mapUsers.get(aTask.OwnerId)?.cel_Retail_User_Spoken_Language__c
            ) {
                tasksToTranslate.add(aTask);
            }
        }
        if (tasksToTranslate.size() > 0) {
            CEL_OMS_Task_Helper.translateTaskFromList(tasksToTranslate);
        }

        //Tracking Store of the task's owner
        if (OwnerId.size() > 0) {
            Map<id, user> mapOfOwners = CEL_TaskMgr.getMapIdUsers(OwnerId);
            for (Task aTask : newItems) {
                if (mapOfOwners.get(aTask.OwnerId) != null) {
                    if (mapOfOwners.get(aTask.OwnerId).cel_CEGID_Main_Store_Name__c != null) {
                        aTask.cel_task_completion_store__c = mapOfOwners.get(aTask.OwnerId).cel_CEGID_Main_Store_Name__c;
                    }
                }
            }
        }
    }

    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
        List<Task> tasks = new List<Task>();
        set<id> CampaignMemberIds = new Set<Id>();
        List<cel_reassigned_SA__c> reassignedMainToUpdate = new List<cel_reassigned_SA__c>();
        set<id> reassignedMainIds = new Set<Id>();
        for (Task aTask : newItems) {
            if (
                (oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'DONE' && oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'NOTD') &&
                (aTask.cel_Activity_Status__c == 'DONE' ||
                aTask.cel_Activity_Status__c == 'NOTD')
            ) {
                if (aTask.cel_Activity_Closure_Reason__c == 'CLSA' && aTask.cel_reassigned_SA__c != null) {
                    reassignedMainIds.add(aTask.cel_reassigned_SA__c);
                }
            }
            if (
                aTask.cel_CAM_ID__c != null &&
                aTask.cel_CAM__c &&
                oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'DONE' &&
                aTask.cel_Activity_Status__c == 'DONE'
            ) {
                CampaignMemberIds.add(aTask.cel_CAM_ID__c);
            }
        }
        // RecommendedMain Top Client Update
        if (reassignedMainIds.size() > 0) {
            Map<id, cel_reassigned_SA__c> mapReasignedMains = new Map<id, cel_reassigned_SA__c>(
                [
                    SELECT id, cel_main_sa_final__c, cel_main_sa_recommended__c
                    FROM cel_reassigned_SA__c
                    WHERE id IN :reassignedMainIds AND cel_main_sa_final__c = NULL
                ]
            );
            for (Task aTask : newItems) {
                if (mapReasignedMains.containskey(aTask.cel_reassigned_SA__c)) {
                    reassignedMainToUpdate.add(CEL_ReassignedSATriggerHandler.closeRecommendation(mapReasignedMains.get(aTask.cel_reassigned_SA__c)));
                }
            }
            updateReassignedSA(reassignedMainToUpdate);
        }

        set<id> AccountIds = new Set<Id>();
        Map<Id, Account> accountsListToUpdate = new Map<Id, Account>();

        for (Task aTask : newItems) {
            if (
                aTask.AccountId != null &&
                ((oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'DONE' && aTask.cel_Activity_Status__c == 'DONE') ||
                (oldItemMap.get(aTask.ID).cel_customer_task_type__c != aTask.cel_customer_task_type__c))
            ) {
                AccountIds.add(aTask.AccountId);
            }
            // If root cause or action taken are updated ==> Call DUE external API to send values (for bad grade tasks)
            // If task is DONE and (good grade task) == > CALL DUE external API to resolve feedback
            if (
                !FeatureManagement.checkPermission('cel_due_user_update_task') &&
                aTask.cel_customer_Task_Type__c != null &&
                ((System.Label.cel_task_type_bad_grade.contains(aTask.cel_customer_Task_Type__c) &&
                (oldItemMap.get(aTask.Id).cel_action_taken__c == null &&
                aTask.cel_action_taken__c != null) &&
                (oldItemMap.get(aTask.Id).cel_root_cause__c == null &&
                aTask.cel_root_cause__c != null)) ||
                (System.Label.cel_task_type_good_grade.contains(aTask.cel_customer_Task_Type__c) &&
                (oldItemMap.get(aTask.ID).cel_Activity_Status__c != 'DONE' &&
                aTask.cel_Activity_Status__c == 'DONE')))
            ) {
                tasks.add(aTask);
            }
        }
        if (AccountIds.size() > 0) {
            updateLastOutreachDate(AccountIds, newItems);
        }
        if (tasks.size() > 0) {
            List<List<Task>> chunks = split(tasks);
            for (List<Task> chunk : chunks) {
                CEL_DUE_PatchFeedback_Helper.getFeedbacksFromTasks(json.serialize(tasks));
            }
        }
        // CampaignMemberStatus Update
        if (CampaignMemberIds.size() > 0) {
            updateCampaignMemberStatus(CampaignMemberIds);
        }
    }
    /**
     * Trigger handle update reassignedSA
     */
    void updateReassignedSA(List<cel_reassigned_SA__c> reassignedSAList) {
        MAP<Id, cel_reassigned_SA__c> reassignedSAMap = new Map<Id, cel_reassigned_SA__c>();
        reassignedSAMap.putall(reassignedSAList);
        if (reassignedSAMap.size() > 0) {
            update reassignedSAMap.values();
        }
    }

    /**
     * updateLastOutreachDate : Update last Outreach date based on Task cel_task_completion_date__c
     * @param {Set<Id>} accountIds
     * @param {List<Task>} tasks
     */
    public static void updateLastOutreachDate(Set<Id> accountIds, List<Task> tasks) {
        Map<Id, Account> accountsListToUpdate = new Map<Id, Account>();
        Map<id, Account> accounts = new Map<id, Account>(
            [SELECT id, cel_Last_interaction_Date__c, cel_last_outreach_date__c FROM account WHERE id IN :accountIds]
        );
        for (Task aTask : tasks) {
            Account aAccount = accounts.get(aTask.whatid);
            if (aAccount != null) {
                if (aTask.cel_customer_task_type__c != 'OMN' && aTask.cel_customer_task_type__c != 'PSN' && aTask.cel_customer_task_type__c != 'RE') {
                    CEL_Utils.checkDate(
                        aAccount,
                        aTask.cel_Activity_Status__c == 'DONE' ? aTask.cel_task_completion_date__c : null,
                        'cel_last_outreach_date__c',
                        accountsListToUpdate
                    );
                }
            }
        }
        if (accountsListToUpdate.size() > 0) {
            ObjectUtilDuplicated.UpdateComingFromInsert = true;
            CEL_Utils.updateLastOutreachDate(accountsListToUpdate);
        }
    }

    public static List<List<Task>> split(List<Task> taskToProceed) {
        List<List<Task>> chunks = new List<List<Task>>();
        List<Task> chunk = new List<Task>();
        for (Task aTask : taskToProceed) {
            if (chunk.size() == 100) {
                chunks.add(chunk);
                chunk = new List<Task>();
            }
            chunk.add(aTask);
        }
        if (!chunk.isEmpty()) {
            chunks.add(chunk);
        }
        return chunks;
    }

    @Future
    public static void updateCampaignMemberStatus(Set<Id> CampaignMemberIds) {
        List<cel_Campaign_Member_Status__c> CampaignMemberToUpdate = new List<cel_Campaign_Member_Status__c>();
        List<cel_Campaign_Member_Status__c> campaignMembers = [
            SELECT id, cel_Contacted__c, cel_date_of_contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE id IN :CampaignMemberIds
        ];
        for (cel_Campaign_Member_Status__c aCampaginMemeber : campaignMembers) {
            aCampaginMemeber.cel_Contacted__c = true;
            aCampaginMemeber.cel_date_of_contact__c = Date.today();
            CampaignMemberToUpdate.add(aCampaginMemeber);
        }
        if (CampaignMemberToUpdate.size() > 0) {
            update CampaignMemberToUpdate;
        }
    }
}