global class CEL_BatchProspectGenerator implements Database.Batchable<sObject> {
    
    protected Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    public Date d =	Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('prospect_meta').cel_start_date__c));

    global CEL_BatchProspectGenerator () {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    }
    
     global Database.QueryLocator start(Database.BatchableContext BC) {
     List<User> activeUsersList = [SELECT Id FROM User 
                                  WHERE IsActive = TRUE 
                                  AND (NOT NAME LIKE '%Interface User%') 
                                  AND (NOT NAME LIKE '%ssis%')];

  return Database.getQueryLocator([SELECT Id,Name,OwnerId,Owner.LanguageLocaleKey, cel_birthdate_day__c,cel_birthdate_month__c, cel_birthdate_year__c, cel_Last_Contact_Date__c,
                                         cel_segmentation__c, (select id from Transactions1__r ), cel_last_purchase_date__c, cel_local_customer__c, cel_first_purchase_date__c, cel_automated_tasks_contactability__c,
                                         cel_main_store__c,cel_main_store__r.cel_Seamless_Task_Typology__c, cel_creation_date__c,owner.cel_Retail_User_Spoken_Language__c, cel_PIPL_contactability__c
                                         FROM Account 
                                         WHERE RecordTypeId = :CEL_Constants.peronAccountRtID
                                   		 AND cel_creation_date__c =: d
										 AND cel_main_store__r.cel_Is_Seamless_Active__c = true
                                         AND cel_is_global_contactability__c = true
                                         AND cel_FLEN_Active__c = false
                                         AND cel_is_eco_guest__c = false
                                  		 AND cel_local_customer__c = true
                                         AND cel_segmentation__c = 'PR'
                                         AND OwnerId IN :activeUsersList
                                         AND cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES (:taskMetadataMap.get('prospect_meta').cel_task__c)]);
                                        
    
     }
    
    public void execute(Database.BatchableContext BC , List<Account> items) {
        
        new Cel_BatchProspectTask (items, taskMetadataMap.get('prospect_meta'));
        
    }
    
    global void finish(Database.BatchableContext BC) {
    }

}