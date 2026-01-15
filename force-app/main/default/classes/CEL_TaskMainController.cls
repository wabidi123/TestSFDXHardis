public class CEL_TaskMainController {
    static List<cel_Profile_concerned_by_global_task__mdt> profilesConcernedMetadataRecords = [
        SELECT Id, label, cel_Profile_Id_concerned_global_task__c
        FROM cel_Profile_concerned_by_global_task__mdt
    ];

    /**
     * saveTasksByStore: Create Task for each user related to the store
     * @param {Task,Id } taskToCreate,storeId
     * @return {}
     */
    @AuraEnabled
    public static Map<String, String> saveTasksByStore(Task taskToCreate, String storesList) {
        Map<String, String> state = new Map<String, String>();
        Map<String, List<User>> storeCodeUsersMap = new Map<String, List<User>>();
        Set<String> porfilesConcerned = new Set<String>();
        List<Task> tasksList = new List<Task>();

        if (profilesConcernedMetadataRecords.size() > 0) {
            for (cel_Profile_concerned_by_global_task__mdt profileConcerned : profilesConcernedMetadataRecords) {
                porfilesConcerned.add(profileConcerned.label);
            }
        }
        // Get all stores available
        List<String> storesIds = String.isNotBlank(storesList) ? storesList.split(';') : new List<String>();
        List<Account> allStores = CEL_AccountMgr.getStoresByIds(storesIds);
        Set<String> storeCodes = new Set<String>();
        if (allStores != null && !allStores.isEmpty()) {
            for (Account store : allStores) {
                if (store.cel_store_code_Y2__c != null) {
                    storeCodes.add(store.cel_store_code_Y2__c);
                }
            }

            if (!storeCodes.isEmpty()) {
                List<User> allUsers = [
                    SELECT Id, cel_Code_CGID_of_store__c
                    FROM User
                    WHERE cel_Code_CGID_of_store__c IN :storeCodes AND Profile.Name IN :porfilesConcerned AND IsActive = TRUE
                ];
                if (!allUsers.isEmpty()) {
                    for (User user : allUsers) {
                        if (!storeCodeUsersMap.containsKey(user.cel_Code_CGID_of_store__c)) {
                            storeCodeUsersMap.put(user.cel_Code_CGID_of_store__c, new List<User>());
                        }
                        storeCodeUsersMap.get(user.cel_Code_CGID_of_store__c).add(user);
                    }
                }
            }
            for (Account store : allStores) {
                if (storeCodeUsersMap.containsKey(store.cel_store_code_Y2__c) && taskToCreate != null) {
                    for (User u : storeCodeUsersMap.get(store.cel_store_code_Y2__c)) {
                        tasksList.add(
                            CEL_TaskMgr.createTaskFromLayout(store.Id, u, taskToCreate.Subject, taskToCreate.ActivityDate, taskToCreate.Description)
                        );
                    }
                }
            }
        }

        if (tasksList.size() > 0) {
            try {
                insert tasksList;
                state.put('result', 'true');
                state.put('message', System.Label.cel_task_create_success);
            } catch (DmlException e) {
                state.put('result', 'false');
                state.put('message', e.getMessage());
            }
        } else {
            state.put('result', 'false');
            state.put('message', System.Label.cel_task_create_no_users_msg);
        }

        return state;
    }
    /**
     * getUserAccess: check if the user profile is store manager or no to have access to the create task from store
     * @return {Boolean}
     */
    @AuraEnabled
    public static Boolean getUserAccess() {
        Id profileId = UserInfo.getProfileId();
        List<cel_Create_global_task__mdt> createGlobalTaskMetdata = [SELECT Id, cel_Profile_Id_global_task__c FROM cel_Create_global_task__mdt];
        Set<String> listOfProfilesId = new Set<String>();

        if (createGlobalTaskMetdata.size() > 0) {
            for (cel_Create_global_task__mdt profileMetdata : createGlobalTaskMetdata) {
                listOfProfilesId.add(profileMetdata.cel_Profile_Id_global_task__c);
            }
        }
        return listOfProfilesId.contains(profileId);
    }

    /**
     * getAvailableList: get available List
     * @return {Map<String, List<Map<String, String>>>}
     */
    @AuraEnabled
    public static Map<String, List<Map<String, String>>> getAvailableList() {
        return new Map<String, List<Map<String, String>>>{ 'availableStores' => CEL_AccountMgr.getAvailableStoresList() };
    }
}