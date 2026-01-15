/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 10-06-2025
 * @last modified by  : Quentin Debauaudringhien
 **/
global with sharing class CEL_OMS_BAT010_BankPaymentPending implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    private static final Group queueEcomId = [SELECT Id FROM group WHERE DeveloperName = :CEL_OMS_Constants.QUEUE_ECOM_Task][0];

    DateTime limitPE = System.Now().addDays(-4);
    DateTime limitTask = System.Now().addDays(-2);
    DateTime batchDate = (limitPE > limitTask) ? limitPE : limitTask;
    String originalTransactionId;

    // constructor
    public CEL_OMS_BAT010_BankPaymentPending() {
    }

    public CEL_OMS_BAT010_BankPaymentPending(DateTime inputLimitPE, DateTime inputLimitTask) {
        this.limitPE = inputLimitPE;
        this.limitTask = inputLimitTask;
        this.batchDate = (limitPE > limitTask) ? limitPE : limitTask;
    }
    // Batchable Methods :

    global Database.QueryLocator start(Database.BatchableContext bc) {
        originalTransactionId = Nebula.Logger.getTransactionId();
        fillLogs('[START BATCH] CEL_OMS_BAT010_BankPaymentPending with date {0} transactionId {1}');
        Nebula.Logger.saveLog();
        // collect the batches of records or objects to be passed to execute
        // Request on Order Payment Summary Bank Transfer, Not Captured and Created since > 2 days
        
        List<Account> emeaStores = [
            SELECT id, cel_store_code_Y2__c, cel_hierarchy_region__c
            FROM Account
            WHERE RecordType.Name = 'Store' AND cel_hierarchy_region__c = :CEL_OMS_Constants.REGION_EMEA AND cel_store_code_Y2__c != NULL
        ];
        Set<String> emeaStoresY2Code = new Set<String>();
        for (Account emeaStore : emeaStores) {
            emeaStoresY2Code.add(emeaStore.cel_store_code_Y2__c);
        }
        return Database.getQueryLocator(
            [
                SELECT Id, Type, CreatedDate, OrderSummaryId, OrderSummary.cel_purchase_sa__c, OrderSummary.cel_purchase_store__c
                FROM OrderPaymentSummary
                WHERE
                    OrderSummary.cel_purchase_store__c NOT IN :emeaStoresY2Code
                    AND Type = :CEL_OMS_Constants.paymentMethodType_bankTransfer
                    AND CapturedAmount = 0
                    AND OrderSummary.Status != :CEL_OMS_Constants.status_canceled
                    AND CreatedDate < :batchDate
            ]
        );
    }

    global void execute(Database.BatchableContext bc, List<OrderPaymentSummary> records) {
        Nebula.Logger.setParentLogTransactionId(originalTransactionId);
        fillLogs('[START CHILD BATCH] CEL_OMS_BAT010_BankPaymentPending with date {0} parentTransactionId {1}');        
        Nebula.Logger.info('Batch execution started. Number of OrderPaymentSummary received: ' + records.size());
        List<ProcessException> listPEs = new List<ProcessException>();
        List<LookedUpFromActivity> listTask = new List<LookedUpFromActivity>();
        List<FulfillmentOrder> listFO = new List<FulfillmentOrder>();
        Set<Id> orderSummaryIds = new Set<Id>();
        Set<String> purchaseSAList = new Set<String>();
        List<Task> listTaskToCreate = new List<Task>();
        List<ProcessException> listPEToCreate = new List<ProcessException>();
        Set<String> purchaseStoreList = new Set<String>();
        Set<String> purchaseStoreAuthorized = new Set<String>();
        Nebula.Logger.info('launch parameter of the batch : limitPE = ' + limitPE + ', limitTask = ' + limitTask);
        // process each batch of records OrderPaymentSUmmary
        for (OrderPaymentSummary record : records) {
            if (record.OrderSummaryId != null) {
                orderSummaryIds.add(record.OrderSummaryId);
                purchaseSAList.add(record.OrderSummary.cel_purchase_sa__c);
                purchaseStoreList.add(record.OrderSummary.cel_purchase_store__c);
            } else {
                Nebula.Logger.warn('OrderPaymentSummary without OrderSummaryId: ' + record.Id);
            }
        }
        //fill a SET with unique Order Summary
        Map<Id, OrderSummary> mapOS = new Map<Id, OrderSummary>(
            [
                SELECT
                    Id,
                    cel_purchase_sa__c,
                    OrderNumber,
                    CurrencyIsoCode,
                    (SELECT id FROM Activities__r WHERE cel_action_type__c = 'OOP'),
                    (
                        SELECT
                            Id,
                            CreatedDate,
                            Status,
                            OrderSummaryId,
                            GrandTotalAmount,
                            OrderSummary.cel_sales_channel__c,
                            OrderSummary.cel_purchase_sa__c,
                            OrderSummary.cel_purchase_store__c,
                            OrderSummary.AccountId,
                            FulfillmentOrderNumber,
                            CurrencyIsoCode,
                            FulfilledFromLocation.cel_store_external_reference__c,
                            cel_fulfillment_order_external_id__c
                        FROM FulfillmentOrders
                        WHERE cel_y2_payment_status__c != 'PAID' AND Status != 'Canceled' AND Status != 'Rejected'
                    ),
                    (SELECT Id FROM ProcessExceptions WHERE cel_type__c = :CEL_OMS_Constants.OUTSTANDING_PAYMENT_PE_TYPE)
                FROM OrderSummary
                WHERE Id IN :orderSummaryIds
            ]
        );
        Set<OrderSummary> listOS = new Set<OrderSummary>(mapOS.values());
        Nebula.Logger.info('OrderSummary to process: ' + listOS.size());
        // Loop through Order Summary
        for (OrderSummary osRecord : listOS) {
            List<Task> listTaskToCreateForThisOS = new List<Task>();
            List<ProcessException> listPEToCreateforThisOS = new List<ProcessException>();

            //GET FO not paid for this OS
            listFO = osRecord.FulfillmentOrders;
            //get Task related to the order summary and type OOP
            listTask = osRecord.Activities__r;
            //get PE related to the order summary type payment pending and not resolved
            listPEs = osRecord.ProcessExceptions;

            if (listFO == null || listFO.isEmpty()) {
                Nebula.Logger.warn('No FulfillmentOrder found for OrderSummary: ' + osRecord.Id);
            }
            //Loop through FO's
            for (FulfillmentOrder recordFo : listFO) {
                // not paid since > 4 jour
                if (recordFo.CreatedDate < limitPE) {
                    if (listPEs.size() == 0 && listPEToCreateforThisOS.size() == 0) {
                        Nebula.Logger.info('Creating ProcessException for FO: ' + recordFo.FulfillmentOrderNumber + ' / OS: ' + osRecord.OrderNumber);
                        //  Create PE if none exist
                        ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                            CEL_OMS_Constants.OUTSTANDING_PAYMENT_PE_TYPE,
                            String.valueOf(recordFo.OrderSummaryId),
                            String.valueOf(recordFo.OrderSummaryId)
                        );
                        listPEToCreateforThisOS.add(processE);
                    }
                } else if (recordFo.CreatedDate < limitTask) {
                    // not paid since > 2 jour
                    if (listTask.size() == 0 && listTaskToCreateForThisOS.size() == 0) {
                        String ownerID = queueEcomId.Id;
                        User owner;
                        if (recordFo.OrderSummary.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_SEAMLESS) {
                            owner = CEL_OMS_Task_Helper.checkIfUserIsActive(null, recordFo.OrderSummary.cel_purchase_sa__c, recordFo.OrderSummary);
                            ownerID = owner?.Id;
                        }
                        if (ownerID != null) {
                            Nebula.Logger.info('Creating Task for FO: ' + recordFo.FulfillmentOrderNumber + ' / OS: ' + osRecord.OrderNumber);
                            Task newTask = CEL_OMS_Task_Helper.createTask(
                                mapOS.get(recordFo.OrderSummaryId),
                                recordFo,
                                recordFo.OrderSummary.AccountId,
                                null,
                                ownerID,
                                owner?.cel_Retail_User_Spoken_Language__c,
                                'OOP',
                                'cel_clienteling_task',
                                null
                            );
                            listTaskToCreateForThisOS.add(newTask);
                        } else {
                            Nebula.Logger.warn('OwnerID not found for FO: ' + recordFo.FulfillmentOrderNumber + ' / OS: ' + osRecord.OrderNumber);
                        }
                    }
                }
            }
            listTaskToCreate.addAll(listTaskToCreateForThisOS);
            listPEToCreate.addAll(listPEToCreateforThisOS);
        }
        // Retrieve Users for Task

        // DML Create PE && !Test.isRunningTest()
        if (!listPEToCreate.isEmpty()) {
            Nebula.Logger.info('Inserting ' + listPEToCreate.size() + ' ProcessException(s)');
            insert listPEToCreate;
        }
        if (!listTaskToCreate.isEmpty()) {
            Nebula.Logger.info('Inserting ' + listTaskToCreate.size() + ' Task(s)');
            insert listTaskToCreate;
        }
        Nebula.Logger.info('Batch execution finished.');
        Nebula.Logger.saveLog();
    }

    global void finish(Database.BatchableContext bc) {
        Nebula.Logger.setParentLogTransactionId(originalTransactionId);
        fillLogs('[FINISH BATCH] CEL_OMS_BAT010_BankPaymentPending with date {0} transactionId {1}');
        Nebula.Logger.saveLog();
        // execute any post-processing operations
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT010_BankPaymentPending b = new CEL_OMS_BAT010_BankPaymentPending();
        Database.executeBatch(b);
    }

    global static void schedule() {
        CEL_OMS_BAT010_BankPaymentPending batchSch = new CEL_OMS_BAT010_BankPaymentPending();
        String cronExp = '0 0 9 * * ?';
        System.schedule('Batch OMS Bank Transfer pending paiement JOB', cronExp, batchSch);
    }

    public void fillLogs(String message) {
        Nebula.LogMessage logMessage = new Nebula.LogMessage(message, batchDate, originalTransactionId);
        Nebula.Logger.setScenario(logMessage.getMessage());
        Nebula.Logger.info(logMessage);
    }
}