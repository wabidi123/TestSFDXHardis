global with sharing class CEL_Batch_ASQ_CreateQuotationTask implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        Date validationDate = date.today().adddays(-2);
        return Database.getQueryLocator(
            [
                SELECT
                    id,
                    cel_ccare_claim_status__c,
                    cel_ccare_claim_validation_date_by_ASQ__c,
                    cel_ccare_client_name__c,
                    cel_ccare_client_SF_name__c,
                    CreatedDate,
                    CaseNumber,
                    cel_product__r.cel_id_sku__c,
                    Origin,
                    OwnerId,
                    cel_ccare_request_type__c,
                    cel_ccare_repair_center_location__c,
                    cel_ccare_claim_source__c,
                    cel_ccare_claim_source__r.name,
                    Account.PersonContactId,
                    (SELECT id, subject, cel_Activity_Status__c FROM tasks WHERE cel_claim_status__c = 'CLCPD')
                FROM case
                WHERE
                    (cel_ccare_claim_validation_date_by_ASQ__c = :validationDate
                    OR cel_ccare_claim_validation_date_by_ASQ__c < :validationDate)
                    AND cel_ccare_claim_status__c = 'CLCPD'
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<Case> scope) {
        List<Task> taskToInsert = new List<Task>();
        for (case aCase : Scope) {
            if (aCase.tasks.size() == 0) {
                taskToInsert.add(CEL_TaskMgr.createQuotationTask(aCase));
            }
        }
        if (taskToInsert.size() > 0) {
            insert taskToInsert;
        }
    }

    global void finish(Database.BatchableContext BC) {
    }
}