global without sharing class CEL_BatchGoogGradeGenerator implements Database.Batchable<sObject>, Database.Stateful {
    
    protected Map <String, cel_email_task__mdt> taskMetadataMap =  CEL_CustomMetadataMgr.getMapMetadatas();
    Public Date d = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('good_grade_meta').cel_start_date__c));
    
    global CEL_BatchGoogGradeGenerator () {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    }
    
     global Database.QueryLocator start(Database.BatchableContext BC) {
     List<User> activeUsersList = [SELECT Id FROM User 
                                  WHERE IsActive = TRUE 
                                  AND cel_user_employee_status__c = 'ATE'
                                  AND (NOT NAME LIKE '%Interface User%') 
                                  AND (NOT NAME LIKE '%ssis%')];

    return Database.getQueryLocator([SELECT Id,Name,OwnerId,Owner.LanguageLocaleKey, Owner.cel_Retail_User_Spoken_Language__c,cel_birthdate_day__c,cel_birthdate_month__c, cel_birthdate_year__c, cel_Last_Contact_Date__c,
                                         cel_segmentation__c, cel_last_purchase_date__c, cel_local_customer__c, cel_first_purchase_date__c, cel_automated_tasks_contactability__c,
                                         cel_main_store__c,cel_main_store__r.cel_Seamless_Task_Typology__c, cel_PIPL_contactability__c
                                         FROM Account 
                                         WHERE RecordTypeId = :CEL_Constants.peronAccountRtID
                                         AND cel_last_purchase_date__c =: d
                                         AND cel_main_store__r.cel_Is_Seamless_Active__c = true
                                         AND cel_is_global_contactability__c = true
                                         AND cel_FLEN_Active__c = false
                                     	 AND cel_is_eco_guest__c = false
                                         //CELRCU-2582: Clean TODO after target segmentation deployment
                                         AND cel_segmentation__c IN ('DREAMER','EXPLORER','FASHC','BAGLR', 'CRUSHER', 'PREREP','FASHR','COREREP', 'VIC', 'VVIC','ELITE') 
                                         AND OwnerId IN :activeUsersList
                                         AND cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES 
                                            (:taskMetadataMap.get('birthday_vip_meta').cel_task__c, :taskMetadataMap.get('brand_meta').cel_task__c,
                                             :taskMetadataMap.get('welcome_meta').cel_task__c, :taskMetadataMap.get('downgrade_prerep_meta').cel_task__c, 
                                             :taskMetadataMap.get('downgrade_vic_meta').cel_task__c, :taskMetadataMap.get('downgrade_vvic_meta').cel_task__c,
                                             :taskMetadataMap.get('good_grade_meta').cel_task__c, :taskMetadataMap.get('second_visit_meta').cel_task__c)]);
                                        
    
     }
    
    global void execute(Database.BatchableContext BC , List<Account> items) {
        
        CEL_BatchGoodGradeAlertTasks.CEL_createGoodGradeAlertTasks(items, taskMetadataMap.get('good_grade_meta'));
        
    }
    
    global void finish(Database.BatchableContext BC) {
    }
}