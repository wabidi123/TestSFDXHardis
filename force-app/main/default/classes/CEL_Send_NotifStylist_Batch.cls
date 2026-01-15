global class CEL_Send_NotifStylist_Batch implements Database.Batchable<sObject>, Schedulable {
    static Map<String, cel_event_platform_configuration__mdt> platformEventConf = CEL_CustomMetadataMgr.getPlatformEventMeta('Seamless');
    public static set<String> listretails = new set<String>();
    static ID personAccountRtID = CEL_Constants.peronAccountRtID ;
    private static String query =  'SELECT Id, Owner.cel_CEGID_Retail_User_Code__c ' +
                'FROM Account ' +
                'WHERE ( cel_customer_secondary_style__c != null ' +
                'OR cel_customer_main_style__c != null )' +
                'AND RecordTypeId =: personAccountRtID ' ;

    public CEL_Send_NotifStylist_Batch() {
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Account> scope) {
        List<cel_Notifications_Seamless__e> eventsToPublish = new List<cel_Notifications_Seamless__e>();

        for (Account acc : scope) {
            if (String.isNotBlank(acc.Owner.cel_CEGID_Retail_User_Code__c)) {
                listretails.add(acc.Owner.cel_CEGID_Retail_User_Code__c);
            }
        }

        if (!listretails.isEmpty()) {
            for (String u : listretails) {
                cel_Notifications_Seamless__e evt = CEL_Seamless_Notification_Service.populateBeStylistEvent(
                    platformEventConf.get('cel_stylist'),
                    u
                );

                if (evt != null) {
                    eventsToPublish.add(evt);
                }
            }
        }

        if (!eventsToPublish.isEmpty()) {
            EventBus.publish(eventsToPublish);
        }
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Send_NotifStylist_Batch());
    }

    global static void schedule() {
        System.schedule('BeAStylist push notifications Batch - 2nd Monday Monthly', '0 0 8 ? * 2#2', new CEL_Send_NotifStylist_Batch());
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Batch finished. Events published: ' + listretails.size());
    }
}