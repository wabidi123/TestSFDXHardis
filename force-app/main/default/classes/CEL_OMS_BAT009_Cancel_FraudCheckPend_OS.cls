/**
 * @description       : Cancellation of OrederSummary that was in Fraud Check Pending since 15 days
 * @author            : Ismail Mallek
 * @group             : 
 * @last modified on  : 13-11-2024
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   16-05-2024   Ismail Mallek   Initial Version
**/
global with sharing class CEL_OMS_BAT009_Cancel_FraudCheckPend_OS implements Database.Batchable<sObject>, Schedulable {
    Datetime endDate = System.now().addDays(-15);

    public CEL_OMS_BAT009_Cancel_FraudCheckPend_OS() {
    }

    public CEL_OMS_BAT009_Cancel_FraudCheckPend_OS(Datetime endDate) {
        this.endDate = endDate;
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        return Database.getQueryLocator(
            [
                SELECT Id, CreatedDate, cel_order_summary_id__c
                FROM cel_order_summary_history__c
                WHERE
                    cel_new_value__c = :CEL_OMS_Constants.STATUS_FRAUD_CHECK_PENDING
                    AND cel_order_summary_id__r.Status = :CEL_OMS_Constants.STATUS_FRAUD_CHECK_PENDING
                    AND CreatedDate < :endDate
            ]
        );
    }

    global void execute(Database.BatchableContext bc, List<cel_order_summary_history__c> records) {
        Nebula.Logger.setScenario('Cancel Fraud Check Pending Order Summary');
        Nebula.Logger.info('Start Cancel Fraud Check Pending Order Summary');
        Set<OrderSummary> listOS_ToUpdate = new Set<OrderSummary>();

        // process each batch of records
        for (cel_order_summary_history__c record : records) {
            OrderSummary OSum = new OrderSummary();
            OSum.Id = record.cel_order_summary_id__c;
            OSum.Status = CEL_OMS_Constants.status_canceled;
            listOS_ToUpdate.add(OSum);
        }

        // DML Update OS
        if (listOS_ToUpdate != null && !listOS_ToUpdate.isEmpty()) {
            List<OrderSummary> orderSummarySet = new List<OrderSummary>(listOS_ToUpdate);
            Database.SaveResult[] saveResults = Database.update(orderSummarySet, false);
            CEL_OMS_Utils.logSaveResult(saveResults, 'Cancel OrderSummary');
        }

        Nebula.Logger.info('Finish Cancel Fraud Check Pending Order Summary');
        Nebula.Logger.saveLog();
    }
    global void finish(Database.BatchableContext BC) {
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT009_Cancel_FraudCheckPend_OS b = new CEL_OMS_BAT009_Cancel_FraudCheckPend_OS();
        Database.executeBatch(b, 200);
    }

    global static void schedule() {
        CEL_OMS_BAT009_Cancel_FraudCheckPend_OS batchSch = new CEL_OMS_BAT009_Cancel_FraudCheckPend_OS();
        String cronExp = '0 0 9 * * ?';
        System.schedule('Batch OMS cancel Fraud Check Pending OrderSummary', cronExp, batchSch);
    }
}