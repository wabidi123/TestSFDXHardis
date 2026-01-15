global class CEL_BatchPerfumeGenerator implements Database.Batchable<sObject>  {
    
    protected Map <String, cel_email_task__mdt> taskMetadataMap = new Map <String, cel_email_task__mdt> ();
    Public Date d =	Date.today().addDays(-5);

    global CEL_BatchPerfumeGenerator () {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    }
    
     global Database.QueryLocator start(Database.BatchableContext BC) {
     List<User> activeUsersList = [SELECT Id FROM User 
                                  WHERE IsActive = true
                                  AND cel_user_employee_status__c = 'ATE'
                                  AND (NOT NAME LIKE '%Interface User%') 
                                  AND (NOT NAME LIKE '%ssis%')];

  	return Database.getQueryLocator([select id , cel_sale_associate__c,createddate,cel_transaction_real_date__c,
                                    cel_transaction__r.cel_AccountId__c,
                                    cel_transaction__r.cel_AccountId__r.OwnerId,
                                    cel_transaction__r.cel_AccountId__r.id, cel_product_type__c,cel_product_activity_name__c,
                                    cel_transaction__r.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c
                                    from cel_Transaction_Line__c
                                    where cel_product_activity_name__c = 'Perfume'  
                                    and cel_transaction_date__c =:d 
                                    and  (cel_product_type__c = 'Sample' or cel_product_type__c = 'Miniature' ) 
                         			and cel_transaction__r.cel_AccountId__r.cel_local_customer__c = true 
                                    and cel_transaction__r.cel_AccountId__r.cel_FLEN_Active__c = false 
                                    and cel_transaction__r.cel_AccountId__r.cel_id_check__c =  false 
                                    and cel_transaction__r.cel_AccountId__r.cel_is_eco_guest__c = false
                                    and cel_transaction__r.cel_AccountId__r.cel_automated_tasks_contactability__c = true
                                    and cel_transaction__r.cel_AccountId__r.cel_customer_product_categories__c  EXCLUDES ('PER')
                                    and cel_transaction__r.cel_AccountId__r.cel_segmentation__c != 'PR'
                                    AND cel_transaction__r.cel_AccountId__r.OwnerId IN :activeUsersList
                                   	]);
                                           
     }
    
    public void execute(Database.BatchableContext BC , List<cel_Transaction_Line__c> items) {
        //Garder l'unicité des Account
       
        Map<id,cel_Transaction_Line__c> AccountDoublonMap =  new Map <id,cel_Transaction_Line__c>();       
        
        for( cel_Transaction_Line__c aTrasationLine : items) {
            AccountDoublonMap.put(aTrasationLine.cel_transaction__r.cel_AccountId__r.id ,  aTrasationLine);
         }
        
        new CEL_BatchPerfumeTasks (AccountDoublonMap.values() , taskMetadataMap.get('parfum_meta'), AccountDoublonMap.keyset() );
        
    }
    
    global void finish(Database.BatchableContext BC) {
    }

}