public with sharing class CEL_TaskFromStore {
    /**
     * saveTasksByStore: Create Task for each user related to the store
     * @param {Task} taskToCreate
     * @param {Id} storeId
     * @return {}
     */
    @AuraEnabled
    public static Map<String, String> saveTasksByStore(Task taskToCreate, Id storeId) {
        Set<String> porfilesLabelFromMetadta = new Set<String>();
        for (cel_profile_concerned_by_task_from_store__mdt metadata : [SELECT Id, label FROM cel_profile_concerned_by_task_from_store__mdt]) {
            porfilesLabelFromMetadta.add(metadata.label);
        }
        Map<Id, Profile> listeProfiles = new Map<Id, Profile>([SELECT id FROM Profile WHERE Profile.name IN :porfilesLabelFromMetadta]);

        Map<String, String> state = new Map<String, String>();
        Account store = [SELECT Id, cel_store_code_Y2__c FROM Account WHERE Id = :storeId];
        List<User> userLists = [
            SELECT Id
            FROM User
            WHERE cel_Code_CGID_of_store__c = :store.cel_store_code_Y2__c AND ProfileId IN :listeProfiles.keySet() AND IsActive = TRUE
        ];
        List<Task> tasksList = new List<Task>();

        if (userLists.size() > 0 && taskToCreate != null && storeId != null) {
            for (User u : userLists) {
                tasksList.add(
                    CEL_TaskMgr.createTaskFromLayout(storeId, u, taskToCreate.Subject, taskToCreate.ActivityDate, taskToCreate.Description)
                );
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
        List<cel_Create_Task_From_Store__mdt> createTaskFromStoreMetdata = [SELECT Id, cel_profile_id__c FROM cel_Create_Task_From_Store__mdt];
        Set<String> listOfProfilesId = new Set<String>();

        if (createTaskFromStoreMetdata != null && !createTaskFromStoreMetdata.isEmpty()) {
            for (cel_Create_Task_From_Store__mdt profileMetdata : createTaskFromStoreMetdata) {
                listOfProfilesId.add(profileMetdata.cel_profile_id__c);
            }
        }
        return listOfProfilesId.contains(profileId);
    }
}