/**
 * @description       : Create Task Reminder for FO remaining on status 'Ready for Pickup' for 10 days
 * @author            : Ismail MALLEK
 * @group             : CELINE
 * @last modified on  : 15-04-2025
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 *  * 1.0   29-02-2024   Ismail MALLEK   Initial Version
 * Ver   Date         Author            Modification
 * 1.0   29-02-2024   AHMED Jouini   CELOMS-1290 : [TECH][TASK] Review Batch BAT007_FO_TASK_REMINDER
 **/
global with sharing class CEL_OMS_BAT007_FO_Task_Reminder implements Database.Batchable<sObject>, Schedulable, Database.Stateful {
    private static final Group queueEcomId = [SELECT Id FROM group WHERE DeveloperName = :CEL_OMS_Constants.QUEUE_ECOM_Task][0];
    Datetime endDate = System.now().addDays(-10);
    String originalTransactionId;

    public CEL_OMS_BAT007_FO_Task_Reminder() {
    }

    public CEL_OMS_BAT007_FO_Task_Reminder(Datetime endDate) {
        this.endDate = endDate;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        // Query to retrieve FulfillmentOrder with Status equal to 'Ready for Pickup' for the past 10 days
        originalTransactionId = Nebula.Logger.getTransactionId();
        fillLogs('[START BATCH] CEL_OMS_BAT007_FO_Task_Reminder with date {0} transactionId {1}');
        Nebula.Logger.saveLog();

        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    OrderSummaryId,
                    OrderSummary.cel_purchase_sa__c,
                    OrderSummary.cel_purchase_store__c,
                    OrderSummary.AccountId,
                    OrderSummary.cel_sales_channel__c,
                    FulfillmentOrderNumber,
                    CurrencyIsoCode,
                    FulfilledFromLocation.cel_store_external_reference__c,
                    cel_fulfillment_order_external_id__c,
                    cel_delivery_type__c,
                    GrandTotalAmount,
                    (SELECT Id, cel_fulfillment_order__c FROM Activities__r WHERE cel_action_type__c = 'OPR')
                FROM FulfillmentOrder
                WHERE Status = 'Ready for Pickup' AND cel_delivery_type__c = 'CC' AND cel_date_last_status_changed_rollup__c <= :endDate
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<FulfillmentOrder> records) {
        Nebula.Logger.setParentLogTransactionId(originalTransactionId);
        fillLogs('[START CHILD BATCH] CEL_OMS_BAT007_FO_Task_Reminder with date {0} parentTransactionId {1}');
        // Processing records retrieved
        List<FulfillmentOrder> foList = new List<FulfillmentOrder>();
        Set<String> purchaseSAList = new Set<String>();
        Map<String, Contact> contactsMap = new Map<String, Contact>();
        Set<String> OrderSummaryIdList = new Set<String>();
        List<Task> tasksToInsert = new List<Task>();
        Set<Id> omnTaskIdsSync = new Set<Id>();

        for (FulfillmentOrder fo : records) {
            if (fo.Activities__r.size() == 0) {
                foList.add(fo);
                OrderSummaryIdList.add(fo.OrderSummaryId);
                if (!String.isBlank(fo.OrderSummary.cel_purchase_sa__c)) {
                    purchaseSAList.add(fo.OrderSummary.cel_purchase_sa__c);
                }
            }
        }
        if (foList.size() > 0) {
            Nebula.Logger.info('FO list size :' + foList.size());

            // Retrieve Contacts
            for (Contact contact : [SELECT Id, cel_ext_sale_associate_code__c FROM Contact WHERE cel_ext_sale_associate_code__c IN :purchaseSAList]) {
                contactsMap.put(contact.cel_ext_sale_associate_code__c, contact);
            }
            Map<Id, OrderSummary> orderSummaryMap = new Map<Id, OrderSummary>(
                [
                    SELECT
                        Id,
                        OrderNumber,
                        CurrencyIsoCode,
                        (
                            SELECT
                                Id,
                                cel_exported__c,
                                cel_retry_counter_export__c,
                                OrderSummaryId,
                                cel_capture_status__c,
                                cel_capture_status_exported__c,
                                cel_y2_number__c,
                                cel_y2_stump__c,
                                cel_y2_type__c,
                                cel_y2_stump_deposit__c,
                                cel_y2_number_deposit__c,
                                Status
                            FROM FulfillmentOrders
                        )
                    FROM OrderSummary
                    WHERE Id IN :OrderSummaryIdList
                ]
            );

            for (FulfillmentOrder fo : foList) {
                Nebula.Logger.info('Processed an fo record' + fo);

                String owner_ID = queueEcomId.Id;
                User owner;

                if (fo.OrderSummary.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_SEAMLESS) {
                    owner = CEL_OMS_Task_Helper.checkIfUserIsActive(null, fo.OrderSummary.cel_purchase_sa__c, fo.OrderSummary);
                    owner_ID = owner?.Id;
                }

                if (owner_ID != null) {
                    OrderSummary orderSum = OrderSummaryMap.get(fo.OrderSummaryId);
                    String whatId = fo.OrderSummary.AccountId;
                    String whoId = contactsMap.get(fo.OrderSummary.cel_purchase_sa__c)?.Id;
                    String ownerId = owner_ID;
                    String spokenLanguage = owner?.cel_Retail_User_Spoken_Language__c;
                    String actionType = 'OPR';
                    String recordType = 'cel_clienteling_task';
                    Nebula.Logger.info(
                        'OMS CREATE TASK ' +
                        actionType +
                        '; OrderSummary : ' +
                        orderSum.OrderNumber +
                        '; FulfillmentOrder : ' +
                        fo?.FulfillmentOrderNumber +
                        '; ownerId : ' +
                        ownerId +
                        '; whatId : ' +
                        whatId +
                        '; whoId : ' +
                        whoId
                    );

                    Task aTask = CEL_OMS_Task_Helper.createTask(orderSum, fo, whatId, whoId, ownerId, spokenLanguage, actionType, recordType, null);
                    tasksToInsert.add(aTask);
                }
            }

            if (tasksToInsert.size() > 0) {
                Nebula.Logger.info('Tasks to create size :' + tasksToInsert.size());
                insert tasksToInsert;
                for (Task t : tasksToInsert) {
                    omnTaskIdsSync.add(t.Id);
                }
                CEL_PlatformEvent_Helper.getTasksForSeamlessNotificationsSync(omnTaskIdsSync);
            }
        } else {
            Nebula.Logger.info('No task to create');
        }
        Nebula.Logger.saveLog();
    }

    global void finish(Database.BatchableContext BC) {
        Nebula.Logger.setParentLogTransactionId(originalTransactionId);
        fillLogs('[FINISH BATCH] CEL_OMS_BAT007_FO_Task_Reminder with date {0} transactionId {1}');
        Nebula.Logger.saveLog();
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT007_FO_Task_Reminder b = new CEL_OMS_BAT007_FO_Task_Reminder();
        Database.executeBatch(b, 200);
    }

    global static void schedule() {
        CEL_OMS_BAT007_FO_Task_Reminder batchSch = new CEL_OMS_BAT007_FO_Task_Reminder();
        String cronExp = '0 0 9 * * ?';
        System.schedule('Batch OMS create Task reminder for FO ready for pickup', cronExp, batchSch);
    }

    public void fillLogs(String message) {
        Nebula.LogMessage logMessage = new Nebula.LogMessage(message, endDate, originalTransactionId);
        Nebula.Logger.setScenario(logMessage.getMessage());
        Nebula.Logger.info(logMessage);
    }
}