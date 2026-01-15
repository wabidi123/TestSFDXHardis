/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 28-08-2025
 * @last modified by  : Ahmed Jouini
 * Ticket : CELOMS-2095 [NOVA] [SalesCreation] Interface update to add Adyen Merchant Ref
 **/
global with sharing class CEL_OMS_BAT008_ReExport_Sales implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    public Integer BATCH_SIZE = 200;
    // constructor
    public CEL_OMS_BAT008_ReExport_Sales() {
    }

    public CEL_OMS_BAT008_ReExport_Sales(Integer batchSize) {
        this.BATCH_SIZE = batchSize;
    }

    // Batchable Methods :

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        Integer numberOfRetryLimit = CEL_OMS_Constants.EXPORT_RESERVATION_RETRY_LIMIT;
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    cel_send_sales__c,
                    cel_export_sale_registration__c,
                    cel_sale_retry_number__c,
                    cel_y2_sales_stump__c,
                    cel_y2_sales_number__c,
                    DeliverToStreet,
                    OrderSummary.cel_global_delivery_type__c,
                    OrderSummaryId,
                    OrderSummary.OriginalOrderId,
                    OrderDeliveryGroupSummaryNumber,
                    OrderDeliveryMethod.cel_ext_id__c,
                    OrderSummary.Account.cel_ext_account_id__c,
                    OrderSummary.OrderNumber,
                    OrderSummary.cel_purchase_sa__c,
                    OrderSummary.cel_purchase_sa_id__c,
                    OrderSummary.cel_purchase_sa_id__r.Email,
                    OrderSummary.cel_purchase_store__c,
                    OrderSummary.cel_merchant_reference__c,
                    OrderSummary.cel_external_sales_reference__c,
                    cel_delivery_point__r.cel_store_external_reference__c,
                    OrderSummary.cel_country_code__c,
                    OrderSummary.cel_payment_journey__c,
                    DeliverToPostalCode,
                    DeliverToCountry,
                    DeliverToCity,
                    DeliverToState,
                    cel_deliver_to_title__c,
                    cel_deliver_to_first_name__c,
                    cel_deliver_to_last_name__c
                FROM OrderDeliveryGroupSummary
                WHERE
                    cel_export_sale_registration__c = 'Error'
                    AND cel_delivery_point__r.cel_store_external_reference__c != NULL
                    AND (cel_sale_retry_number__c <= :numberOfRetryLimit
                    OR cel_sale_retry_number__c = NULL)
            ]
        );
    }

    global void execute(Database.BatchableContext bc, List<OrderDeliveryGroupSummary> records) {
        Nebula.Logger.setScenario('reExport Sales Batch');
        Nebula.Logger.info('Start Export sales Batch');

        List<OrderDeliveryGroupSummary> listOdgs = CEL_OMS_Utils.getRecordWithOpenStore(records);
        if (!listOdgs.isEmpty()) {
            CEL_SRV011_Sale.registerSale(listOdgs);
        } else {
            Nebula.Logger.info('No valid Order delivery group available for register sale ( due to open hour )');
        }
        Nebula.Logger.info('Finish Export sales Export Batch');
        Nebula.Logger.saveLog();
    }

    global void finish(Database.BatchableContext bc) {
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT008_ReExport_Sales b = new CEL_OMS_BAT008_ReExport_Sales();
        Database.executeBatch(b, BATCH_SIZE);
    }

    global static void schedule() {
        CEL_OMS_BAT008_ReExport_Sales batchSch = new CEL_OMS_BAT008_ReExport_Sales(1);
        String cronExp1 = '0 0 * * * ?';
        String cronExp2 = '0 15 * * * ?';
        String cronExp3 = '0 30 * * * ?';
        String cronExp4 = '0 45 * * * ?';

        System.schedule('Batch OMS Automatic sales ReExport JOB 00', cronExp1, batchSch);
        System.schedule('Batch OMS Automatic sales ReExport JOB 15', cronExp2, batchSch);
        System.schedule('Batch OMS Automatic sales ReExport JOB 30', cronExp3, batchSch);
        System.schedule('Batch OMS Automatic sales ReExport JOB 45', cronExp4, batchSch);
    }
}