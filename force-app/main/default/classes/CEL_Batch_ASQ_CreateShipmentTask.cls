global with sharing class CEL_Batch_ASQ_CreateShipmentTask implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    id,
                    Status,
                    cel_ccare_claim_source__r.name,
                    Account.PersonContactId,
                    cel_ccare_quotation_claim__c,
                    cel_ccare_client_name__c,
                    cel_ccare_client_SF_name__c,
                    cel_ccare_itacom_id__c,
                    cel_repair_refused_by_client__c,
                    cel_ccare_owner_id_legacy__c,
                    cel_ccare_spare_part_destination__c,
                    cel_ccare_spare_part_origin__c,
                    cel_ccare_repair_center_location__c,
                    cel_ccare_pricing_proposal_P1_local__c,
                    cel_ccare_ASQ_pricing_P2_local__c,
                    cel_ccare_claim_status__c,
                    CreatedDate,
                    CaseNumber,
                    cel_product__r.cel_id_sku__c,
                    recordtypeid,
                    cel_product__c,
                    cel_ccare_client_contacted_date__c,
                    cel_ccare_shipment_to_ASQ__c,
                    OwnerId,
                    cel_ccare_ASQ_pricing_P2__c,
                    cel_ccare_request_type__c,
                    cel_ccare_item_destination__c,
                    cel_ccare_local_destruction__c,
                    cel_ccare_final_destination__c,
                    cel_ccare_claim_source_name__c,
                    Origin,
                    cel_ccare_received_date_by_client__c,
                    cel_ccare_pick_up_date_by_client__c,
                    cel_ccare_repair_decision__c,
                    (SELECT Id, Subject, Status FROM Tasks WHERE Subject = 'ASQ Shipment Decision' and cel_Activity_Status__c != 'DONE')
                FROM Case
                WHERE cel_ccare_claim_status__c = 'CLASD'
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<Case> scope) {
        List<Task> taskToInsert = new List<Task>();
        List<Task> taskToUpdate = new List<Task>();
        for (case aCase : Scope) {
            if (aCase.tasks.size() == 0) {
                taskToInsert.add(CEL_TaskMgr.ClaimTaskCreation(aCase, CEL_ASQ_TaskMgr.getPickListValuesIntoMap()));
            }
        }
        if (taskToInsert.size() > 0) {
            insert taskToInsert;
        }
        List <Task> tasks = [SELECT Id, Subject, Status from Task WHERE Subject = 'Not Repairable' and cel_Activity_Status__c != 'DONE'];
        for (Task aTask : tasks){
            aTask.cel_Activity_Status__c = 'DONE';
        }
        update tasks;
    }

    global void finish(Database.BatchableContext BC) {
    }
}