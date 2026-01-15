global class CEL_BatchTaskGenerator implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    
    protected Map <String, cel_email_task__mdt> taskMetadataMap = new Map <String, cel_email_task__mdt> ();
    public void execute(SchedulableContext context) {
        Database.executeBatch(this);
    }
    
    global CEL_BatchTaskGenerator () {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    }
    
    /**
* start: Call when the batch begin
* @param  {BatchableContext} BC
* @return Database.QueryLocator
*/
    global Database.QueryLocator start(Database.BatchableContext BC) {
        List<User> activeUsersList = [SELECT Id FROM User 
                                      WHERE IsActive = TRUE 
                                      AND cel_user_employee_status__c = 'ATE'
                                      AND (NOT NAME LIKE '%Interface User%') 
                                      AND (NOT NAME LIKE '%ssis%')];
        
        return Database.getQueryLocator([SELECT Id,Name,OwnerId,Owner.LanguageLocaleKey,Owner.cel_Retail_User_Spoken_Language__c, Owner.profileId, cel_birthdate_day__c,cel_birthdate_month__c, cel_birthdate_year__c, cel_Last_Contact_Date__c,
                                         cel_segmentation__c, cel_last_purchase_date__c, cel_local_customer__c, cel_first_purchase_date__c, cel_automated_tasks_contactability__c, cel_last_outreach_date__c,
                                         cel_main_store__c,cel_main_store__r.cel_Seamless_Task_Typology__c, cel_PIPL_contactability__c, cel_total_sales_12_months__c, cel_total_sales_full_history__c
                                         FROM Account 
                                         WHERE RecordTypeId = :CEL_Constants.peronAccountRtID
										 AND cel_main_store__r.cel_Is_Seamless_Active__c = true
                                         AND cel_is_global_contactability__c = true
                                         AND cel_FLEN_Active__c = false
                                         AND cel_is_eco_guest__c = false
                                         //CELRCU-2582: Clean TODO after target segmentation deployment
                                         AND cel_segmentation__c IN ('CRUSHER', 'FASHC','BAGLR', 'PREREP','FASHR','COREREP', 'VIC', 'VVIC','ELITE')
                                         AND OwnerId IN :activeUsersList
                                         AND cel_main_store__r.cel_Seamless_Task_Typology__c INCLUDES 
                                         	(:taskMetadataMap.get('birthday_vip_meta').cel_task__c, :taskMetadataMap.get('brand_meta').cel_task__c,
                                             :taskMetadataMap.get('welcome_meta').cel_task__c, :taskMetadataMap.get('downgrade_prerep_meta').cel_task__c, 
                                             :taskMetadataMap.get('downgrade_vic_meta').cel_task__c, :taskMetadataMap.get('downgrade_vvic_meta').cel_task__c,
                                             :taskMetadataMap.get('good_grade_meta').cel_task__c, :taskMetadataMap.get('second_visit_meta').cel_task__c)]);
                                                 
    }
    
    
    /**
* execute: Call when the start method retrieve data
* @param  {BatchableContext} BC
* @param [{LIst<Account>}] items
*/
    global void execute(Database.BatchableContext BC, List<Account> items) {

        
      new CEL_BatchBirthdateTasks(items, taskMetadataMap.get('birthday_vip_meta'));
      new CEL_BatchBrandBirthdayTasks(items, taskMetadataMap.get('brand_meta'));
      new CEL_BatchDowngradeAlertPrerepTasks(items, taskMetadataMap.get('downgrade_prerep_meta'));
      new CEL_BatchDowngradeAlertVicTasks(items, taskMetadataMap.get('downgrade_vic_meta'));
      new CEL_BatchDowngradeAlertVvicTasks(items, taskMetadataMap.get('downgrade_vvic_meta'));
      new CEL_BatchSecondVisitTasks(items, taskMetadataMap.get('second_visit_meta'));
      new CEL_BatchSleepyAlertTasks (items, taskMetadataMap.get('sleepy_meta'));
        
    }
    
    
    /**
* finish: Call at the end of the batch
* @param  {BatchableContext} BC
*/
    global void finish(Database.BatchableContext BC) {
    }
    
}