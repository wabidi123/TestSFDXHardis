/**
 * @description       : Automatic Export Paiment to Y2 via Talend
 * @author            :
 * @group             :
 * @last modified on  : 21-02-2025
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 **/
global with sharing class CEL_OMS_BAT002_AutomaticPaiementExport implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    // Private Attibute - Struct of Data
    private static final Group queueId = [SELECT Id FROM Group WHERE DeveloperName = :CEL_OMS_Constants.queue_SOM_support];
    private static final Group queueIdCSC = [SELECT Id FROM Group WHERE DeveloperName = :CEL_OMS_Constants.queue_CSC_BO_EU];
    public CEL_SRV004_PaymentStatusCegidNotif nextJob { get; set; }
    // constructor
    public CEL_OMS_BAT002_AutomaticPaiementExport() {
    }

    // Batchable Methods :

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        Integer numberOfRetryLimit = CEL_OMS_Constants.export_retry_limit;
        String query = 'SELECT Id, OrderSummaryId,cel_y2_number__c,cel_y2_stump__c,cel_y2_type__c FROM FulfillmentOrder WHERE (cel_retry_counter_Paiement_export__c < :numberOfRetryLimit OR cel_retry_counter_Paiement_export__c = null)';
        if (!Test.isRunningTest()) {
            query += ' AND cel_capture_status__c != \'\' and cel_capture_status_exported__c = false AND cel_exported__c = true ';
        }

        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<FulfillmentOrder> records) {
        List<CEL_SRV004_PaymentStatusCegidNotif> listQueueable = new List<CEL_SRV004_PaymentStatusCegidNotif>();
        
        // process each batch of records
         for (FulfillmentOrder record : records) {
            if (record.cel_y2_number__c != null && record.cel_y2_stump__c != null && record.cel_y2_type__c != null) {
                CEL_SRV004_PaymentStatusCegidNotif queueable = new CEL_SRV004_PaymentStatusCegidNotif(
                    new List<String>{ record.OrderSummaryId },
                    new List<String>{ record.Id }
                );
                if (!listQueueable.isEmpty()) {
                    CEL_SRV004_PaymentStatusCegidNotif lastQueue = listQueueable.get(listQueueable.size() - 1);
                    lastQueue.nextJob = queueable;                    
                }

                listQueueable.add(queueable);
            }
        }
        if (!listQueueable.isEmpty()) {
            ID jobID = System.enqueueJob(listQueueable.get(0));
        }
        // verification of retry et process exception management
        FulfillmentOrder recordFO = CEL_DM003_FulfillmentOrder.getById(records.get(0).Id);

        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        List<FulfillmentOrder> listFO_ToUpdate = new List<FulfillmentOrder>();

        //Update FO with +1 for the counter reExport
        FulfillmentOrder fo = new FulfillmentOrder();
        fo.Id = recordFO.Id;
        fo.cel_retry_counter_Paiement_export__c = recordFO.cel_retry_counter_Paiement_export__c == null
            ? (1)
            : (recordFO.cel_retry_counter_Paiement_export__c + 1);
        listFO_ToUpdate.add(fo);

        // DML Update PE
        if (!listPEsToUpdate.isEmpty()) {
            update listPEsToUpdate;
        }
        // DML Update FO
        if (!listFO_ToUpdate.isEmpty()) {
            update listFO_ToUpdate;
        }
    }

    global void finish(Database.BatchableContext bc) {
        // execute any post-processing operations
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT002_AutomaticPaiementExport b = new CEL_OMS_BAT002_AutomaticPaiementExport();
        Database.executeBatch(b, 200);
    }

    global static void schedule() {
        CEL_OMS_BAT002_AutomaticPaiementExport batchSch = new CEL_OMS_BAT002_AutomaticPaiementExport();
        String cronExp = '0 0 * * * ?';
        System.schedule('Batch OMS Automatic Paiement ReExport JOB', cronExp, batchSch);
    }
}