/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 18-09-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   18-09-2025   Ahmed JOUINI   Initial Version
 **/
global class CEL_Send_NotifTopClientActivity_Batch implements Database.Batchable<sObject>, Schedulable {
    private Set<Id> transactionIds;

    public CEL_Send_NotifTopClientActivity_Batch() {
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    cel_AccountId__r.cel_main_SA__c,
                    cel_AccountId__r.cel_main_store__r.cel_store_code_Y2__c,
                    cel_AccountId__r.cel_main_store__r.Name,
                    cel_AccountId__r.cel_segmentation__c,
                    cel_store__r.cel_store_code_Y2__c,
                    cel_store__r.Name,
                    cel_AccountId__r.OwnerId,
                    cel_Total_Net_Value_local_tax_inc_EUR__c,
                    cel_AccountId__r.Name
                FROM cel_Transaction__c
                WHERE
                    cel_notify_sa_topClient__c = FALSE
                    AND CreatedDate >= :System.now().addMinutes(-60)
                    AND cel_AccountId__r.cel_segmentation__c IN ('VIC', 'VVIC', 'PREREP')
                    AND cel_AccountId__r.cel_main_store__c != NULL
                    AND cel_AccountId__r.cel_main_SA__c != NULL
                    AND cel_Total_Net_Value_local_tax_inc_EUR__c > 0
            ]
        );
    }

    global void execute(Database.BatchableContext bc, List<cel_Transaction__c> scope) {
        List<cel_Transaction__c> filtredTransaction = new List<cel_Transaction__c>();

        for (cel_Transaction__c transac : scope) {
            if (transac.cel_store__r.cel_store_code_Y2__c != transac.cel_AccountId__r.cel_main_store__r.cel_store_code_Y2__c) {
                transac.cel_notify_sa_topClient__c = true;
                filtredTransaction.add(transac);
            }
        }

        if (!filtredTransaction.isEmpty()) {
            List<cel_Notifications_Seamless__e> lsEventsSeamless = CEL_Seamless_Notification_Service.eventPushNotifSeamless(filtredTransaction);

            if (!lsEventsSeamless.isEmpty() && !FeatureManagement.checkPermission('NotificationBypassEvent')) {
                EventBus.publish(lsEventsSeamless);
            }
        }
        if (filtredTransaction.size() > 0) {
            TriggerHandler.bypass('CEL_TransactionTriggerHandler');
            update filtredTransaction;
            TriggerHandler.clearBypass('CEL_TransactionTriggerHandler');
        }
    }

    global void execute(SchedulableContext sc) {
        CEL_Send_NotifTopClientActivity_Batch b = new CEL_Send_NotifTopClientActivity_Batch();
        Database.executeBatch(b, 200);
    }

    global static void schedule() {
        CEL_Send_NotifTopClientActivity_Batch batchSch = new CEL_Send_NotifTopClientActivity_Batch();
        String cronExp = '0 30 * * * ?';
        System.schedule('Batch Notification Top Client Activity', cronExp, batchSch);
    }

    public void finish(Database.BatchableContext bc) {
    }
}