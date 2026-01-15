/**
 * @description       : Automatic export Allocation to ALGO
 * @author            :
 * @group             :
 * @last modified on  : 15-01-2025
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 **/
global with sharing class CEL_OMS_BAT001_AutomaticFulfilmentExport implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    // Private Attibute - Struct of Data
    private Map<String, List<String>> orderIdFulfillmentIdsMap = new Map<String, List<String>>();
    // constructor
    public CEL_OMS_BAT001_AutomaticFulfilmentExport() {
        List<FulfillmentOrder> lstFOs = CEL_DM003_FulfillmentOrder.getByStatus(CEL_OMS_Constants.status_created);
        for (FulfillmentOrder fo : lstFOs) {
            if (
                !fo.cel_exported__c &&
                fo.OrderSummary.cel_allocation_done__c == true &&
                fo.OrderSummary.Status == CEL_OMS_Constants.status_validated &&
                fo.Status != CEL_OMS_Constants.status_ignored &&
                (fo.cel_retry_counter_export__c < CEL_OMS_Constants.export_retry_limit ||
                fo.cel_retry_counter_export__c == null)
            ) {
                if (orderIdFulfillmentIdsMap.containsKey(fo.orderSummaryId)) {
                    orderIdFulfillmentIdsMap.get(fo.orderSummaryId).add(fo.Id);
                } else {
                    orderIdFulfillmentIdsMap.put(fo.orderSummaryId, new List<String>{ fo.Id });
                }
            }
        }
    }

    // Batchable Methods :

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        Integer numberOfRetryLimit = CEL_OMS_Constants.export_retry_limit;
        Set<String> orderSumIds = orderIdFulfillmentIdsMap.keySet();
        String query = 'SELECT Id FROM OrderSummary WHERE Id IN (SELECT OrderSummaryId FROM FulfillmentOrder WHERE status = \'Created\' AND cel_exported__c != true AND OrderSummary.cel_allocation_done__c = true AND OrderSummary.Status = \'Validated\' AND (cel_retry_counter_export__c < :numberOfRetryLimit OR cel_retry_counter_export__c = null)  )';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<OrderSummary> records) {
        // process each batch of records
        for (OrderSummary record : records) {
            CEL_SRV002_TALEND exportInterface = new CEL_SRV002_TALEND(new List<String>{ record.Id }, orderIdFulfillmentIdsMap.get(record.Id));
            exportInterface.execute();
        }
        // verification of retry et process exception management
        OrderSummary newOrderSum = CEL_DM001_OrderSummary.getById(records.get(0).Id);
        // Process Exception Management
        Map<String, List<ProcessException>> FulfillmentOrderIdListProcessExceptionMap = new Map<String, List<ProcessException>>();
        List<ProcessException> listPEs = CEL_DM009_ProcessExcept.getOpenPE_ByFulfillmentIdsAndType(
            orderIdFulfillmentIdsMap.get(newOrderSum.Id),
            CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE
        );
        for (ProcessException pe : listPEs) {
            if (FulfillmentOrderIdListProcessExceptionMap.containsKey(pe.AttachedToId)) {
                FulfillmentOrderIdListProcessExceptionMap.get(pe.AttachedToId).add(pe);
            } else {
                FulfillmentOrderIdListProcessExceptionMap.put(pe.AttachedToId, new List<ProcessException>{ pe });
            }
        }
        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        List<FulfillmentOrder> listFO_ToUpdate = new List<FulfillmentOrder>();
        List<ProcessException> listPEToCreate = new List<ProcessException>();
        for (FulfillmentOrder newFO : newOrderSum.FulfillmentOrders) {
            //Update FO with +1 for the counter reExport
            FulfillmentOrder fo = new FulfillmentOrder();
            fo.Id = newFO.Id;
            fo.cel_retry_counter_export__c = newFO.cel_retry_counter_export__c == null ? (1) : (newFO.cel_retry_counter_export__c + 1);
            listFO_ToUpdate.add(fo);

            // verification of export and update PE
            if (newFO.cel_exported__c == true) {
                if (FulfillmentOrderIdListProcessExceptionMap.get(newFO.Id) != null) {
                    for (ProcessException pe : FulfillmentOrderIdListProcessExceptionMap.get(newFO.Id)) {
                        pe.Status = CEL_OMS_Constants.status_resolved;
                        listPEsToUpdate.add(pe);
                    }
                }
            } else {
                // Create PE for FO who reached the max auto reExport
                if (fo.cel_retry_counter_export__c == CEL_OMS_Constants.export_retry_limit) {
                    List<Integer> parameters = new List<Integer>();
                    parameters.add(CEL_OMS_Constants.export_retry_limit);
                    if (FulfillmentOrderIdListProcessExceptionMap.get(newFO.Id) != null) {
                        for (ProcessException pe : FulfillmentOrderIdListProcessExceptionMap.get(newFO.Id)) {
                            pe.cel_action__c = String.valueOf(String.format(System.Label.cel_message_max_auto_export, parameters));
                            listPEsToUpdate.add(CEL_OMS_Utils.assignQueue(pe));
                        }
                    } else {
                        // Create PE if none exist
                        ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                            CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE,
                            String.valueOf(String.format(System.Label.cel_message_max_auto_export, parameters)),
                            String.valueOf(newFO.Id),
                            String.valueOf(newFO.OrderSummaryId)
                        );
                        listPEToCreate.add(processE);
                    }
                }
            }
        }
        // DML Update PE
        if (!listPEsToUpdate.isEmpty()) {
            update listPEsToUpdate;
        }
        // DML Update FO
        if (!listFO_ToUpdate.isEmpty()) {
            update listFO_ToUpdate;
        }
        // DML Create PE
        if (!listPEToCreate.isEmpty()) {
            insert listPEToCreate;
        }
    }

    global void finish(Database.BatchableContext bc) {
        // execute any post-processing operations
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT001_AutomaticFulfilmentExport b = new CEL_OMS_BAT001_AutomaticFulfilmentExport();
        Database.executeBatch(b, 1);
    }

    global static void schedule() {
        CEL_OMS_BAT001_AutomaticFulfilmentExport batchSch = new CEL_OMS_BAT001_AutomaticFulfilmentExport();
        String cronExp = '0 0 * * * ?';
        System.schedule('Batch OMS Automatic Fulfillment ReExport JOB', cronExp, batchSch);
    }
}