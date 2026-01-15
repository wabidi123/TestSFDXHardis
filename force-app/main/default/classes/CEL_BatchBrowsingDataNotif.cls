global class CEL_BatchBrowsingDataNotif implements Database.Batchable<sObject>, Schedulable {
    static Map<String, cel_event_platform_configuration__mdt> platformEventConf = CEL_CustomMetadataMgr.getPlatformEventMeta('Seamless');

    public CEL_BatchBrowsingDataNotif() {
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, CreatedDate, cel_customer__c, cel_customer__r.Name, cel_customer__r.OwnerId
                FROM cel_browsing_data__c
                WHERE cel_customer__c != NULL AND CreatedDate = TODAY
                ORDER BY cel_customer__c
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<cel_browsing_data__c> scope) {
        List<cel_Notifications_Seamless__e> eventsToPublish = new List<cel_Notifications_Seamless__e>();
        Map<Id, cel_browsing_data__c> mapBD = new Map<Id, cel_browsing_data__c>();
        Set<Id> ownerIds = new Set<Id>();

        for (cel_browsing_data__c bdt : scope) {
            if (bdt.cel_customer__r.OwnerId != null) {
                ownerIds.add(bdt.cel_customer__r.OwnerId);
            }
        }
        Map<Id, User> mapOnwers = CEL_PlatformEvent_Helper.getUsersFromTaskOwner(ownerIds);

        for (cel_browsing_data__c aBrowsingData : scope) {
            mapBD.put(aBrowsingData.cel_customer__c, aBrowsingData);
        }
        for (Id anAccountId : mapBD.keyset()) {
            cel_Notifications_Seamless__e evt = CEL_Seamless_Notification_Service.populateBrowsingDataEvent(
                platformEventConf.get('cel_browsing_data'),
                mapBD.get(anAccountId)?.cel_customer__r,
                mapOnwers.get(mapBD.get(anAccountId)?.cel_customer__r?.OwnerId)
            );

            if (evt != null) {
                eventsToPublish.add(evt);
            }
        }

        if (!eventsToPublish.isEmpty()) {
            EventBus.publish(eventsToPublish);
        }
    }

    global void finish(Database.BatchableContext BC) {
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_BatchBrowsingDataNotif());
    }

    global static void schedule() {
        System.schedule('Batch send push notif browsing data', '0 0 16 * * ?', new CEL_BatchBrowsingDataNotif());
    }
}