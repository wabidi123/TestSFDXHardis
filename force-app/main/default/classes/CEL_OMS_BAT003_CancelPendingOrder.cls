/**
 * @description       : Automatic Cancel Order
 * @author            :
 * @group             :
 * @last modified on  : 02-05-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 **/
global with sharing class CEL_OMS_BAT003_CancelPendingOrder implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    // constructor
    public CEL_OMS_BAT003_CancelPendingOrder() {
    }

    // Batchable Methods :

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        return Database.getQueryLocator(
            [
                SELECT Id, CreatedDate, cel_order_summary_id__c
                FROM cel_order_summary_history__c
                WHERE
                    cel_new_value__c = :CEL_OMS_Constants.status_paymentPending
                    AND cel_order_summary_id__r.status = :CEL_OMS_Constants.status_paymentPending
                    AND cel_order_summary_id__r.cel_sales_channel__c = 'CSC'
                    AND CreatedDate < LAST_N_DAYS:3
            ]
        );
    }

    global void execute(Database.BatchableContext bc, List<cel_order_summary_history__c> records) {
        List<ProcessException> listPEToCreate = new List<ProcessException>();
        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        List<OrderSummary> listOS_ToUpdate = new List<OrderSummary>();

        // process each batch of records
        for (cel_order_summary_history__c record : records) {
            if (record.CreatedDate < Date.today().addDays(-7)) {
                OrderSummary OSum = new OrderSummary();
                OSum.Id = record.cel_order_summary_id__c;
                List<ProcessException> listPEs = CEL_DM009_ProcessExcept.getOpenPEByOrderSummaryIdAndTypes(
                    OSum.Id,
                    new List<String>{ CEL_OMS_Constants.PAYMENT_PENDING_ORDER_PE_TYPE }
                );
                if (listPEs.size() > 0) {
                    for (ProcessException pe : listPEs) {
                        pe.Status = CEL_OMS_Constants.status_resolved;
                        listPEsToUpdate.add(pe);
                    }
                }
                OSum.Status = CEL_OMS_Constants.status_canceled;
                listOS_ToUpdate.add(OSum);
            } else {
                OrderSummary OSum = new OrderSummary();
                OSum.Id = record.cel_order_summary_id__c;

                List<ProcessException> listPEs = CEL_DM009_ProcessExcept.getOpenPEByOrderSummaryIdAndTypes(
                    OSum.Id,
                    new List<String>{ CEL_OMS_Constants.PAYMENT_PENDING_ORDER_PE_TYPE }
                );
                if (listPEs.size() == 0) {
                    //  Create PE if none exist
                    ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                        CEL_OMS_Constants.PAYMENT_PENDING_ORDER_PE_TYPE,
                        String.valueOf(OSum.Id),
                        String.valueOf(OSum.Id)
                    );
                    listPEToCreate.add(processE);
                }
            }
        }

        // DML Update PE
        if (!listPEsToUpdate.isEmpty()) {
            update listPEsToUpdate;
        }
        // DML Update OS
        if (!listOS_ToUpdate.isEmpty()) {
            update listOS_ToUpdate;
        }
        // DML Create PE && !Test.isRunningTest()
        if (!listPEToCreate.isEmpty()) {
            insert listPEToCreate;
        }
    }

    global void finish(Database.BatchableContext bc) {
        // execute any post-processing operations
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT003_CancelPendingOrder b = new CEL_OMS_BAT003_CancelPendingOrder();
        Database.executeBatch(b,200);
    }

    global static void schedule() {
        CEL_OMS_BAT003_CancelPendingOrder batchSch = new CEL_OMS_BAT003_CancelPendingOrder();
        String cronExp = '0 0 9 * * ?';
        System.schedule('Batch OMS Cancel OS pending paiement JOB', cronExp, batchSch);
    }
}