global with sharing class CEL_OMS_BAT012_RetryDocumentGeneration implements Database.Batchable<sObject>, Database.Stateful, Schedulable, Database.AllowsCallouts {
    List<cel_document__c> docsToUpdate = new List<cel_document__c>();

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    Name,
                    cel_status__c,
                    cel_retry_number__c,
                    cel_document_type__c,
                    cel_parent_email_tracking__r.cel_order_summary__c,
                    RecordType.DeveloperName,
                    (
                        SELECT
                            Id,
                            OwnerId,
                            AttachedToId,
                            CaseId,
                            Message,
                            Category,
                            ExternalReference,
                            OrderSummaryId,
                            Priority,
                            Severity,
                            Status,
                            cel_type__c
                        FROM ProcessExceptions
                    )
                FROM cel_document__c
                WHERE
                    cel_status__c = 'ERROR'
                    AND cel_attachement_url__c = NULL
                    AND RecordType.DeveloperName = 'CEL_DOC_OMS'
                    AND (cel_retry_number__c < 3
                    OR cel_retry_number__c = NULL)
            ]
        );
    }
    public void execute(Database.BatchableContext bc, List<cel_document__c> documents) {
        try {
            List<cel_document__c> docsToUpdate = CEL_SRV012_Document.generateDocument(documents);
            if (docsToUpdate.size() > 0) {
                for (cel_document__c document : docsToUpdate) {
                    document.cel_retry_number__c = (document.cel_retry_number__c == null) ? 1 : document.cel_retry_number__c + 1;
                }
                update docsToUpdate;
            }
        } catch (Exception e) {
            Nebula.Logger.error('Generate Document Exception - Message : ' + e.getMessage());
            Nebula.Logger.error('Generate Document Exception - StackTrace : ' + e.getStackTraceString());
        }
    }

    public void finish(Database.BatchableContext bc) {
    }

    public void execute(SchedulableContext sc) {
        CEL_OMS_BAT012_RetryDocumentGeneration b = new CEL_OMS_BAT012_RetryDocumentGeneration();
        Database.executeBatch(b, 5);
    }

    global static void schedule() {
        CEL_OMS_BAT012_RetryDocumentGeneration batchSch = new CEL_OMS_BAT012_RetryDocumentGeneration();
        String cronExp1 = '0 0 * * * ?';
        String cronExp2 = '0 15 * * * ?';
        String cronExp3 = '0 30 * * * ?';
        String cronExp4 = '0 45 * * * ?';
        System.schedule('Batch OMS Automatic Generate  Document JOB 00', cronExp1, batchSch);
        System.schedule('Batch OMS Automatic Generate  Document JOB 15', cronExp2, batchSch);
        System.schedule('Batch OMS Automatic Generate  Document JOB 30', cronExp3, batchSch);
        System.schedule('Batch OMS Automatic Generate  Document JOB 45', cronExp4, batchSch);
    }
}