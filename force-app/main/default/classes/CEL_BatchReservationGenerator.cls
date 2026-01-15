global class CEL_BatchReservationGenerator  implements Database.Batchable<sObject> {
    
    protected Map <String, cel_email_task__mdt> taskMetadataMap = new Map <String, cel_email_task__mdt> ();
    Public Date d;

    global CEL_BatchReservationGenerator () {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
        d = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('Reservation_meta').cel_start_date__c));
    }
    
     global Database.QueryLocator start(Database.BatchableContext BC) {
     List<User> activeUsersList = [SELECT Id FROM User 
                                  WHERE IsActive = true
                                  AND cel_user_employee_status__c = 'ATE'
                                  AND (NOT NAME LIKE '%Interface User%') 
                                  AND (NOT NAME LIKE '%ssis%')];

    return Database.getQueryLocator([SELECT Id , CreatedDate ,cel_transaction_date__c, cel_transaction_type__c, cel_AccountId__r.id ,
                                    cel_AccountId__r.cel_FLEN_Active__c , cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c,
                                    cel_AccountId__r.cel_main_store__r.name,
                                    cel_AccountId__r.cel_main_store__r.id,
                                    cel_AccountId__r.cel_id_check__c, (select id , cel_net_value_local_tax_inc_eur__c, cel_sale_associate__c from  Transactions_Line__r  order by cel_net_value_local_tax_inc_eur__c desc limit 1 )
                                    from cel_transaction__c
                                    where cel_transaction_date__c =: d and cel_transaction_type__c = 'RRN' and cel_reservation_sold__c = false  
                                    and cel_AccountId__r.cel_FLEN_Active__c = false and cel_AccountId__r.cel_id_check__c =  false 
                                    and cel_AccountId__r.cel_automated_tasks_contactability__c = true
                                    ]);
                                           
     }
    
    public void execute(Database.BatchableContext BC , List<cel_transaction__c> items) {
        
        new CEL_BatchReservationTasks (items , taskMetadataMap.get('Reservation_meta'));
        
    }
    
    global void finish(Database.BatchableContext BC) {
    }

}