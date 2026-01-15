/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 10-10-2024
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   08-10-2024   Ahmed JOUINI   Initial Version
 **/
global with sharing class CEL_OMS_BAT011_LinkFoToTransaction implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    public static Integer BATCH_SIZE = 200;
    public static Integer QUERY_LIMIT = 10000;

    public CEL_OMS_BAT011_LinkFoToTransaction() {
    }

    public CEL_OMS_BAT011_LinkFoToTransaction(Integer batchSizeIn, Integer queryLimitIn) {
        BATCH_SIZE = batchSizeIn;
        QUERY_LIMIT = queryLimitIn;
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    cel_fulfillment_transaction_sid__c,
                    cel_fulfillment_order_external_id__c,
                    cel_delivery_datetime__c,
                    OrderSummary.cel_purchase_store__c,
                    OrderSummary.cel_sales_channel__c,
                    OrderSummary.OrderNumber
                FROM FulfillmentOrder
                WHERE
                    Status IN ('Ready for Pickup', 'Shipped', 'Delivered')
                    AND cel_transaction_linked__c = FALSE
                    AND cel_fulfillment_transaction_sid__c != NULL
                LIMIT :QUERY_LIMIT
            ]
        );
    }

    global void execute(Database.BatchableContext bc, List<FulfillmentOrder> scope) {
        Set<String> fulfillmentSIDs = new Set<String>();
        for (FulfillmentOrder fulfillment : scope) {
            fulfillmentSIDs.add(fulfillment.cel_fulfillment_transaction_sid__c);
        }

        List<cel_Transaction__c> matchingTransactions = [
            SELECT Id, cel_transaction_sid__c
            FROM cel_Transaction__c
            WHERE cel_fulfillment__c = NULL AND cel_transaction_sid__c IN :fulfillmentSIDs
        ];

        Map<String, FulfillmentOrder> sidToFulfillmentMap = new Map<String, FulfillmentOrder>();
        for (FulfillmentOrder fulfillment : scope) {
            sidToFulfillmentMap.put(fulfillment.cel_fulfillment_transaction_sid__c, fulfillment);
        }

        List<cel_Transaction__c> transactionsToUpdate = new List<cel_Transaction__c>();
        List<FulfillmentOrder> fulfillmentsToUpdate = new List<FulfillmentOrder>();

        for (cel_Transaction__c trans : matchingTransactions) {
            FulfillmentOrder matchingFulfillment = sidToFulfillmentMap.get(trans.cel_transaction_sid__c);
            if (matchingFulfillment != null) {
                trans.cel_fulfillment__c = matchingFulfillment.Id;
                trans.cel_fulfillment_order_number__c = matchingFulfillment.cel_fulfillment_order_external_id__c;
                trans.cel_delivery_datetime__c = matchingFulfillment.cel_delivery_datetime__c;
                trans.cel_purchase_store__c = matchingFulfillment.OrderSummary.cel_purchase_store__c;
                trans.cel_sales_channel__c = CEL_OMS_Utils.getPicklistLabel(
                    OrderSummary.SObjectType,
                    'cel_sales_channel__c',
                    matchingFulfillment.OrderSummary.cel_sales_channel__c
                );
                trans.cel_order_number__c = matchingFulfillment.OrderSummary.OrderNumber;
                transactionsToUpdate.add(trans);
                matchingFulfillment.cel_transaction_linked__c = true;
                fulfillmentsToUpdate.add(matchingFulfillment);
            }
        }

        if (!transactionsToUpdate.isEmpty()) {
            update transactionsToUpdate;
        }
        if (!fulfillmentsToUpdate.isEmpty()) {
            update fulfillmentsToUpdate;
        }
    }

    global void finish(Database.BatchableContext bc) {
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT011_LinkFoToTransaction b = new CEL_OMS_BAT011_LinkFoToTransaction();
        Database.executeBatch(b, BATCH_SIZE);
    }

    global static void schedule() {
        CEL_OMS_BAT011_LinkFoToTransaction batchSch = new CEL_OMS_BAT011_LinkFoToTransaction();
        String cronExp = '0 0 9 * * ?';
        System.schedule('Batch OMS to link FO to correct transaction JOB', cronExp, batchSch);
    }
}