/**
 * @description       : Change tracking line sales channel To Empty at campaign expiration
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 12-03-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   06-03-2025   Ahmed JOUINI   Initial Version
 **/
global with sharing class CEL_OMS_BAT015_PreOrder_BIS implements Database.Batchable<sObject>, Schedulable {
    Date endDate = System.Today();

    public CEL_OMS_BAT015_PreOrder_BIS() {
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, cel_channel__c
            FROM cel_tracking_line__c
            WHERE cel_pre_order_campaign__r.cel_end_date__c < :endDate
            AND cel_channel__c = 'SPO' 
            AND cel_tracking_status__c IN ('ACT', 'ALE')
        ]);
    }

    public void execute(Database.BatchableContext BC, List<cel_tracking_line__c> trackingLinesToUpdate) {
        if (trackingLinesToUpdate.isEmpty()) return;

        for (cel_tracking_line__c tracking : trackingLinesToUpdate) {
            tracking.cel_channel__c = null;
        }

        update trackingLinesToUpdate;
    }

    public void finish(Database.BatchableContext BC) {
    }

    public void execute(SchedulableContext sc) {
        CEL_OMS_BAT015_PreOrder_BIS batchInstance = new CEL_OMS_BAT015_PreOrder_BIS();
        Database.executeBatch(batchInstance, 200);
    }

    global static void schedule() {
        CEL_OMS_BAT015_PreOrder_BIS batchSch = new CEL_OMS_BAT015_PreOrder_BIS();
        String cronExp = '0 0 7 * * ?';
        System.schedule('Batch OMS Change tracking line sales channel at campaign expiration', cronExp, batchSch);
    }
}