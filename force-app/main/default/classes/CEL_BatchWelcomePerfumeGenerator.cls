global class CEL_BatchWelcomePerfumeGenerator implements Database.Batchable<sObject> {

    protected Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    Public Date d = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('welcome_parfum_meta').cel_start_date__c));

    global CEL_BatchWelcomePerfumeGenerator () {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    }
    
     global Database.QueryLocator start(Database.BatchableContext BC) {
     List<User> activeUsersList = [SELECT Id FROM User 
                                  WHERE IsActive = true
                                  AND cel_user_employee_status__c = 'ATE'
                                  AND (NOT NAME LIKE '%Interface User%') 
                                  AND (NOT NAME LIKE '%ssis%')];

  return Database.getQueryLocator([SELECT Id,Name,OwnerId,Owner.LanguageLocaleKey,Owner.cel_Retail_User_Spoken_Language__c, cel_birthdate_day__c,cel_birthdate_month__c, cel_birthdate_year__c, cel_Last_Contact_Date__c,
                                         cel_segmentation__c, cel_last_purchase_date__c, cel_local_customer__c, cel_first_purchase_date__c, cel_automated_tasks_contactability__c,
                                         cel_main_store__c,cel_main_store__r.cel_Seamless_Task_Typology__c, cel_PIPL_contactability__c
                                         FROM Account 
                                         WHERE RecordTypeId = :CEL_Constants.peronAccountRtID
                                         AND cel_first_purchase_date__c =: d
                                         AND cel_main_store__r.cel_Is_Seamless_Active__c = true
                                         AND cel_is_global_contactability__c = true
                                         AND cel_FLEN_Active__c = false
                                         AND cel_is_eco_guest__c = false
                                         AND OwnerId IN :activeUsersList
                                         AND Cel_customer_product_categories__c INCLUDES (:'PER') 
                                         AND cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES (:taskMetadataMap.get('welcome_parfum_meta').cel_task__c)]);
                                        
    
     }
    
    public void execute(Database.BatchableContext BC , List<Account> items) {
        
        new CEL_BatchWelcomePerfumeTasks (items, taskMetadataMap.get('welcome_parfum_meta'));
        
    }
    
    global void finish(Database.BatchableContext BC) {
    }
}