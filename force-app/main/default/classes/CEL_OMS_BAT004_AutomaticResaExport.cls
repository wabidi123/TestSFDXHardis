/**
 * @File Name          : CEL_OMS_BAT004_AutomaticResaExport.cls
 * @Description        : This class allows to automatic export reservation to Talend
 * @Author             : Ismail MALLEK
 * @Group              : Celine SOM
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 08-02-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    30-11-2022      Ismail MALLEK            Initial Version
 **/
global with sharing class CEL_OMS_BAT004_AutomaticResaExport implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    // constructor
    public CEL_OMS_BAT004_AutomaticResaExport() {
    }

    // Batchable Methods :

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        Integer numberOfRetryLimit = CEL_OMS_Constants.EXPORT_RESERVATION_RETRY_LIMIT;

        String query =
        'SELECT Id, cel_grand_total_amount__c, cel_order_summary__c, cel_reservation_date__c, cel_reservation_number__c, cel_reservation_status__c, cel_reservation_status_algo__c,cel_reservation_status_Y2__c, CurrencyIsoCode, cel_retry_counter_export__c, ' +
        'cel_location__r.CurrencyIsoCode, cel_location__r.cel_store_external_reference__c, cel_location__r.ExternalReference, cel_order_summary__r.Status, cel_order_summary__r.OrderNumber, cel_order_summary__r.Account.cel_ext_account_id__c, ' +
        '(Select Id, OwnerId, AttachedToId, CaseId, Message, Category, ExternalReference, OrderSummaryId, Priority, Severity, Status,cel_type__c From ProcessExceptions), ' +
        '(Select Id, cel_reservation_line_number__c, Name, cel_id_sku__c, cel_gross_unit_price__c, cel_quantity__c, cel_unit_price__c, cel_reservation__c, cel_total_tax_amount__c, cel_order_product_summary__c, cel_order_product_summary__r.cel_product_tax_class_id__c From Reservation_Line_Items__r) ' +
        'FROM cel_reservation__c ' +
        'WHERE (cel_reservation_status_Y2__c=\'INACTIVE\' OR cel_reservation_status_algo__c=\'INACTIVE\') AND cel_reservation_status__c = \'CREATED\' AND cel_order_summary__r.Status = \'Payment Pending\' AND (cel_retry_counter_export__c <= :numberOfRetryLimit OR cel_retry_counter_export__c = null)';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<cel_reservation__c> records) {
        CEL_SRV008_Reservation_Helper.talendExportReservations(records);
    }

    global void finish(Database.BatchableContext bc) {
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT004_AutomaticResaExport b = new CEL_OMS_BAT004_AutomaticResaExport();
        Database.executeBatch(b, 200);
    }

    global static void schedule() {
        CEL_OMS_BAT004_AutomaticResaExport batchSch = new CEL_OMS_BAT004_AutomaticResaExport();
        String cronExp1 = '0 0 * * * ?';
        String cronExp2 = '0 15 * * * ?';
        String cronExp3 = '0 30 * * * ?';
        String cronExp4 = '0 45 * * * ?';
        System.schedule('Batch OMS Automatic Reservation ReExport JOB 00', cronExp1, batchSch);
        System.schedule('Batch OMS Automatic Reservation ReExport JOB 15', cronExp2, batchSch);
        System.schedule('Batch OMS Automatic Reservation ReExport JOB 30', cronExp3, batchSch);
        System.schedule('Batch OMS Automatic Reservation ReExport JOB 45', cronExp4, batchSch);
    }
}