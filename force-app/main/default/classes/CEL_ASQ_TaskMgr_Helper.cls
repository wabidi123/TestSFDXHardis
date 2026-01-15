public with sharing class CEL_ASQ_TaskMgr_Helper {
    public static Map<String, String> queuesMetadataMap = CEL_CustomMetadataMgr.getASQSPQueuesMeta();
    public CEL_ASQ_TaskMgr_Helper() {
    }
    
    private static List<User> users = [
        SELECT
            id,
            name,
            cel_C_CARE_repair_centres__c,
            cel_C_CARE_managed_wholesalers__c,
            cel_c_care_retail_stores__c,
            cel_CEGID_Main_Store_Name__c,
            cel_C_CARE_role__c,
            cel_CEGID_Secondary_Stores_Name__c,
            profile.name
        FROM user
        WHERE cel_C_CARE_user__c = TRUE AND cel_C_CARE_role__c != NULL AND isactive = TRUE
    ];

    /**
     * @description getUserStoresFromCCareRole get map of Users and there Stores based on CCare Role
     * @param  ccareRole ccareRole CCare Role to filter on
     * @return           return Map of user and a list of associate stores
     */
    private static Map<User, List<String>> getUserStoresFromCCareRole(String ccareRole) {
        Map<User, List<String>> userStoresMap = new Map<User, List<String>>();
        for (user aUser : users) {
            List<String> listOfStores = new List<String>();
            if (aUser.cel_C_CARE_repair_centres__c != null) {
                listOfStores.addall(aUser.cel_C_CARE_repair_centres__c.split(';'));
            }
            if (aUser.cel_C_CARE_managed_wholesalers__c != null) {
                listOfStores.addall(aUser.cel_C_CARE_managed_wholesalers__c.split(';'));
            }
            if (aUser.cel_c_care_retail_stores__c != null) {
                listOfStores.addall(aUser.cel_c_care_retail_stores__c.split(';'));
            }
            if (ccareRole != null) {
                if (aUser.cel_C_CARE_role__c.contains(ccareRole)) {
                    userStoresMap.put(aUser, listOfStores);
                }
            } else {
                userStoresMap.put(aUser, listOfStores);
            }
        }

        return userStoresMap;
    }

    public static Map<User, List<String>> RCMap() {
        return getUserStoresFromCCareRole('RC');
    }

    public static Map<User, List<String>> ASQManagerMap() {
        return getUserStoresFromCCareRole('ASQM');
    }
    public static Map<User, List<String>> ccareUsersMap() {
        return getUserStoresFromCCareRole(null);
    }
    
    public static Void CloseTask(Case aCase,List<Task> tasksToUpdate) {
        for (Task aTask : aCase.tasks){ 
            if(!String.isEmpty(aTask.cel_claim_status__c) && !(aTask.cel_claim_status__c.equals(aCase.cel_ccare_claim_status__c ))) {
                aTask.cel_Activity_Status__c = 'DONE' ;
                aTask.Status = 'CLOSED';
                tasksToUpdate.add(aTask);
            }
        }
    }
    public static Map<String, id> getASQSPQueuesMap() {
        Map<String, id> asqSpQueuesMap = new Map<String, id>();
        List<Group> queues = [SELECT id, developerName FROM Group WHERE type ='Queue' AND DeveloperName in :queuesMetadataMap.keySet()];
        for(Group queue : queues) {
            if(queuesMetadataMap.containsKey(queue.developerName)){
                asqSpQueuesMap.put(queuesMetadataMap.get(queue.developerName), queue.id);
            }
        }
        return asqSpQueuesMap;
    }
}