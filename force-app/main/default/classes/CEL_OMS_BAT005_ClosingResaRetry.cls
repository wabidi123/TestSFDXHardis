/**
 * @File Name          : CEL_OMS_BAT005_ClosingResaRetry.cls
 * @Description        : This class allows to automatic export Close reservation to Talend
 * @Author             : Quentin Debaudringhien
 * @Group              : Celine SOM
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 30-01-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    19-12-2023      Quentin Debaudringhien            Initial Version
 **/
global with sharing class CEL_OMS_BAT005_ClosingResaRetry implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    
    // constructor
    public CEL_OMS_BAT005_ClosingResaRetry() {
    }

    // Batchable Methods :

    global Database.QueryLocator start(Database.BatchableContext bc) {
        // collect the batches of records or objects to be passed to execute
        Integer numberOfRetryLimit = CEL_OMS_Constants.EXPORT_RESERVATION_RETRY_LIMIT;
        String query = CEL_DM016_Reservation.soqlQueryTemplate + 'FROM cel_reservation__c WHERE (cel_reservation_status_Y2__c = \'ACTIVE\' OR cel_reservation_status_algo__c = \'ACTIVE\') AND (cel_reservation_status__c = \'COMPLETED\' OR cel_reservation_status__c = \'CANCELLED\') AND (cel_retry_counter_export__c <= :numberOfRetryLimit OR cel_retry_counter_export__c = null)';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<cel_reservation__c> records) {
        Nebula.Logger.setScenario('Close Reservation Batch');
        Nebula.Logger.info('Start Export Batch');        
        CEL_SRV008_Reservation_Helper.talendCloseReservation(records);
        Nebula.Logger.info('Finish Close Export Batch');
        Nebula.Logger.saveLog();
    }

    global void finish(Database.BatchableContext bc) {
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT005_ClosingResaRetry b = new CEL_OMS_BAT005_ClosingResaRetry();
        Database.executeBatch(b, 200);
    }

    global static void schedule() {
        CEL_OMS_BAT005_ClosingResaRetry batchSch = new CEL_OMS_BAT005_ClosingResaRetry();
        String cronExp1 = '0 0 * * * ?';
        String cronExp2 = '0 15 * * * ?';
        String cronExp3 = '0 30 * * * ?';
        String cronExp4 = '0 45 * * * ?';

        System.schedule('Batch OMS Automatic Close Reservation ReExport JOB 00', cronExp1, batchSch);
        System.schedule('Batch OMS Automatic Close Reservation ReExport JOB 15', cronExp2, batchSch);
        System.schedule('Batch OMS Automatic Close Reservation ReExport JOB 30', cronExp3, batchSch);
        System.schedule('Batch OMS Automatic Close Reservation ReExport JOB 45', cronExp4, batchSch);
    }
}