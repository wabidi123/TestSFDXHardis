public class CEL_TaskMgr {
    static Map<String, Account> RepairCenterMap = CEL_Constants.getRCByCodeRC();
    static Map<String, user> mapContactUser = CEL_UserMgr.getMapContactsUsers();
    static Map<String, cel_email_task__mdt> emailTaskCustomMetadata = CEL_CustomMetadataMgr.getMapMetadatas();
    static Map<id, user> mapUsers = CEL_UserMgr.getMapUsers();

    /**
     * updateTaskToLate: update the task to late
     * @param  {Task}  task
     * @return Task
     */
    public static Task updateTaskToLate(Task task) {
        task.cel_Activity_Status__c = 'LATE';

        return task;
    }

    /**
     * updateTaskToOverdue: update the task to overdue
     * @param  {Task}  task
     * @return Task
     */
    public static Task updateTaskToOverdue(Task task) {
        task.Status = CEL_Constants.taskStatusMap.get('Closed_Status');
        task.cel_Activity_Status__c = 'NOTD';
        task.cel_Activity_Closure_Reason__c = 'CLSA';

        return task;
    }

    /**
     * createTaskFromLayout: create and return the task to add
     * @param  {Id} storeId
     * @param  {User} user
     * @param  {String} Subject
     * @param  {Date} DueDate
     * @param  {String} Description
     * @return Task
     */
    public static Task createTaskFromLayout(Id storeId, User user, String subject, Date dueDate, String description) {
        Task taskToAdd = new Task();
        taskToAdd.OwnerId = user.Id;
        taskToAdd.WhatId = storeId;
        taskToAdd.ActivityDate = dueDate;
        taskToAdd.cel_End_Date__c = dueDate;
        taskToAdd.Subject = subject;
        taskToAdd.Description = description;
        taskToAdd.Status = CEL_Constants.taskStatusMap.get('Open_Status');
        taskToAdd.cel_Activity_Status__c = 'TODO';

        return taskToAdd;
    }

    /**
     * getMapIdUsers: get users byid
     * @param  {Set <id>}  usersId
     * @return Map<id, user>
     */
    public static Map<id, user> getMapIdUsers(set<id> usersId) {
        Map<id, user> users = new Map<id, user>(
            [
                SELECT
                    id,
                    name,
                    IsActive,
                    cel_CEGID_Main_Store_Name__c,
                    cel_Retail_User_Spoken_Language__c,
                    cel_Code_CGID_of_store__c,
                    cel_CEGID_Retail_User_Code__c,
                    cel_CEGID_Secondary_Stores_Name__c,
                    cel_Corporate_Email__c,
                    ContactId,
                    cel_Country_User_Retail__c,
                    cel_user_employee_status__c,
                    cel_Entry_Date__c,
                    LanguageLocaleKey,
                    cel_Main_SA_Contact__c,
                    ProfileId,
                    UserRoleId,
                    cel_UserCube_ID__c
                FROM user
                WHERE id IN :usersId
            ]
        );

        return users;
    }

    /**
     * createTaskFromCampaign : create task from campaign
     * @param  {cel_Campaign_Member_Status__c}  member
     * @param  {Campaign}  camp
     * @param  {String} description
     * @return Task
     */
    public static Task createTaskFromCampaign(cel_Campaign_Member_Status__c member, Campaign camp, String aDescription, String taskType) {
        Task myTask = new Task();
        myTask.WhatId = member.cel_Member_Name__c;
        myTask.Subject = camp.Name;
        myTask.OwnerId = member.cel_Member_Name__r.Ownerid;
        myTask.Description = aDescription;
        if (taskType.equals('CAM')){
            mytask.ActivityDate = camp.cel_Task_Due_Date__c;
            mytask.cel_End_Date__c = camp.cel_Task_End_Date__c;
        } else {
            mytask.ActivityDate = camp.StartDate;
            mytask.cel_End_Date__c = camp.EndDate;
        }
        mytask.cel_recommended_category__c = camp.cel_recommended_category_in_task__c;
        myTask.cel_CAM__c = true;
        myTask.cel_campaign_category__c = camp.cel_Category__c;
        myTask.cel_CAM_ID__c = member.id;
        myTask.cel_Customer_Task_Type__c = taskType;
        if (taskType == 'EVT') {
            myTask.cel_do_not_display__c = true ;
        } 
        return mytask;
    }

    /**
     * createTaskFromClaim : create task from claim
     * @param  {Case}  aCase
     * @param  {map<String, String>}  caseStatusPicklist to remove
     * @return Task
     */
    public static Task ClaimTaskCreation(Case aCase, map<String, String> caseStatusPicklist) {
        String taskType = CEL_Task_Helper.getTaskTypeFromCase(aCase.cel_ccare_claim_status__c);
        if (aCase.OwnerId != null) {
            return CEL_Task_Helper.createTask(
                CEL_Task_Helper.getMetaFromCase(taskType, aCase.cel_ccare_claim_status__c),
                aCase.OwnerId,
                taskType,
                Date.today(),
                aCase.Id,
                acase.Account.PersonContactId,
                null,
                aCase,
                CEL_Constants.TaskCCareID,
                null
            );
        }
        return null;
    }

    /**
     * createQuotationTask : create quotation task
     * @param  {Case}  aCase
     * @return Task
     */
    public static Task createQuotationTask(Case aCase) {
        return ClaimTaskCreation(aCase, null);
    }

    /**
     * createTrackingLineTask : create tracking line task
     * @param  {cel_tracking_line__c}  trakingLine
     * @return Task
     */
    public static Task createTrackingLineTask(cel_tracking_line__c trakingLine) {
        User aUser;
        if (mapUsers.containsKey(trakingLine.OwnerId)){
            aUser = mapUsers.get(trakingLine.OwnerId);
        }
        task aTask = new Task(
            cel_external_id__c = CEL_TrackingLineTriggerHandler.getTaskTrakingKeyFromTrackingLine(trakingLine),
            activitydate = cel_task_helper.setDate(Date.today(), emailTaskCustomMetadata.get('bis_meta'), 'cel_due_date__c'),
            cel_Activity_Status__c = 'TODO',
            cel_CAM__c = false,
            cel_customer_Task_Type__c = 'BIS',
            cel_do_not_display__c = false,
            cel_end_date__c = cel_task_helper.ConvertDateWhithinTimeZone(cel_task_helper.setDate(Date.today(), emailTaskCustomMetadata.get('bis_meta'), 'cel_end_date__c'), trakingLine.OwnerId),
            cel_recommended_category__c = false,
            OwnerID = trakingLine.OwnerId,
            RecordTypeId = CEL_Constants.TaskClientelingID,
            Status = 'OPEN',
            Subject = emailTaskCustomMetadata.get('bis_meta')?.cel_task__c,
            Description = emailTaskCustomMetadata.get('bis_meta')?.cel_description__c,
            Type = 'ADT',
            cel_tracking_line__c = trakingLine.cel_task_tracking_line__c,
            cel_product_sku__c=trakingLine.cel_sku__c
        );
        if (aUser != null){
            cel_task_helper.translateTask(aTask, aUser.cel_Retail_User_Spoken_Language__c, aTask.cel_customer_Task_Type__c, aUser.profileId);        
        }
        return aTask;
    }

    /**
     * closeTrackingLineTask : close tracking line task
     * @param  {Task}  taskToClose
     * @return Task
     */
    public static Task closeTrackingLineTask(Task taskToClose) {
        Task task = new Task(id = taskToClose.Id, cel_external_id__c = null, Status = 'CLOSED', cel_Activity_Status__c = 'DONE');
        return task;
    }
    /**
     * getMapUsersFromCegid : get user by cegid
     * @param  {Set<String>}  saIds
     * @return Map <string, User>
     */
    public static Map<string, User> getMapUsersFromCegid(Set<String> saIds) {
        Map<string, User> mapCEGID_RetailUsers = new Map<string, User>();
        List<user> users = [
            SELECT id, cel_CEGID_Retail_User_Code__c, cel_Retail_User_Spoken_Language__c, cel_local_CRM_manager__c 
            FROM user
            WHERE isactive = TRUE AND cel_CEGID_Retail_User_Code__c IN :saIds
        ];
        for (user u : users) {
            mapCEGID_RetailUsers.put(u.cel_CEGID_Retail_User_Code__c, u);
        }
        return mapCEGID_RetailUsers;
    }
    
    /**
     * closeCase : Close cases when request type equal to Repair In Store
     * @param {Set<Id>} caseIds
     */
    public static void closeCase(List<Case> casesToClose) {
        List<Case> casesToUpdate = new List<Case>();
        for (Case aCase : casesToClose) {
            Case closedCase = new Case(Id = aCase.Id, cel_ccare_claim_status__c = 'CLCCC',cel_ccare_claim_closing_date__c = date.today());
            casesToUpdate.add(closedCase);
        }
        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }
    }
     /**
     * createEventTaskFromCampaign : Create event tasks for event campaign
     * @param {List<Campaign>} activeEventCampaigns
     * @return {void} creation of event tasks
     */
    public static void createEventTaskFromCampaign(List<cel_Campaign_Member_Status__c> activeEventCampaignsMembers) {
        List<Task> eventTaskToInsert = new List<Task>();
        Set<Id> campaignMemberStatusIds = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();
        Set<Id> campaignIds = new set<Id>();
        Map<String, Task> existingTasksMap = new Map<String, Task>();
        for (cel_Campaign_Member_Status__c member : activeEventCampaignsMembers) {
            campaignMemberStatusIds.add(member.Id);
            accountIds.add(member.cel_Member_Name__c);
            campaignIds.add(member.cel_Campaign__c);
        }
        Map<Id,Campaign> eventCampaigns = new Map<Id, Campaign>([
            SELECT Id, Name, StartDate, EndDate, Description, cel_recommended_category_in_task__c, cel_Category__c, cel_event_script__c
            FROM Campaign
            WHERE Id IN :campaignIds
        ]);
        for (Task existingTask : [
            SELECT Id, Subject, cel_CAM_ID__c, cel_Customer_Task_Type__c
            FROM Task
            WHERE WhatId IN :accountIds AND cel_Customer_Task_Type__c = 'EVT' AND cel_CAM_ID__c IN :campaignMemberStatusIds
        ]) {
            String key = String.join(new List<String>{ existingTask.Subject, existingTask.cel_CAM_Id__c }, '_');
            existingTasksMap.put(key, existingTask);
        }
        for (cel_Campaign_Member_Status__c member : activeEventCampaignsMembers) {
            String key = String.join(new List<String>{ member.cel_Campaign__r.Name, member.Id }, '_');
            if (!existingTasksMap.containsKey(key)) {
                eventTaskToInsert.add(
                    createTaskFromCampaign(
                        member,
                        eventCampaigns.get(member.cel_Campaign__c),
                        eventCampaigns.get(member.cel_Campaign__c).cel_event_script__c,
                        'EVT'
                    )
                );
            }
        }
        if (!eventTaskToInsert.isEmpty()) {
            insert eventTaskToInsert;
        }
    }
}