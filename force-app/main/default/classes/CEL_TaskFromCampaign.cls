public class CEL_TaskFromCampaign {
    public static List<cel_campaign_task_filter__mdt> getPicklistMeta = [SELECT Id, Label, cel_filter_value__c FROM cel_campaign_task_filter__mdt];
    
    /**
     * saveTasksByStore: Create Task for each user related to the store
     * @param {String} taskComment
     * @param {Id} campaignID
     * @param {String} filter by
     * @param {String} order by
     * @param {Integer} max tasks
     */
    @AuraEnabled
        public static void saveTasksByCampaign(String aDescription, Id CampaignId, String orderBy, String filterBy, Integer maxTasks, String assigantionRule) {
        Campaign camp = [
            SELECT id, name, cel_Task_Due_Date__c, cel_Task_End_Date__c, cel_recommended_category_in_task__c, cel_Category__c, cel_assignation_rule__c
            FROM Campaign
            WHERE Id = :CampaignId
        ];
            System.debug('hello omar ' + assigantionRule);
            Database.executeBatch(new CEL_Batch_Task_From_Campaign(aDescription, camp, orderBy, filterBy, maxTasks, assigantionRule));
    }
    @AuraEnabled
    public static String getDueDateValidation(String CampaignId) {
        Campaign camp = [SELECT Id, cel_Task_Due_Date__c, cel_Task_End_Date__c FROM Campaign WHERE Id = :CampaignId];
        if (camp.cel_Task_Due_Date__c <= date.today()){
            return System.Label.cel_task_invalid_due_date;
        } 
        else if (camp.cel_Task_Due_Date__c == null){
            return System.Label.cel_task_null_due_date;
        }
        else if (camp.cel_Task_End_Date__c == null){
            return System.Label.cel_task_null_end_date;
        }
        else {
            return System.Label.cel_task_success;
        }
    }

    @AuraEnabled
    public static Map<String, String> getPicklistValues() {
        Map<String, String> aMap = new Map<String, String>();
        for (cel_campaign_task_filter__mdt aMeta : getPicklistMeta) {
            aMap.put(aMeta.cel_filter_value__c, aMeta.Label);
        }
        return aMap;
    }   
}