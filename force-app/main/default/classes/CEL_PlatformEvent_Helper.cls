public with sharing class CEL_PlatformEvent_Helper {

    @Future
    public static void getTasksForSeamlessNotifications(Set<Id> ids) {
        getTasksForSeamlessNotificationsSync(ids);
    }

    public static void getTasksForSeamlessNotificationsSync(Set<Id> ids) {
        List<Task> newItems = [
            SELECT
                Id,
                cel_ccare_case__c,
                OwnerId,
                cel_customer_task_type__c,
                cel_omni_order_id__c,
                cel_action_type__c,
                cel_ccare_case__r.cel_ccare_claim_status__c,
                cel_ccare_case__r.CaseNumber,
                cel_ccare_case__r.cel_ccare_claim_source__c,
                cel_ccare_case__r.cel_ccare_claim_source__r.cel_ext_account_id__c,
                cel_product_sku__c,
                cel_ccare_case__r.Account.cel_ext_account_id__c,
                cel_order_summary__r.Account.cel_ext_account_id__c,
                cel_fulfillment_order__r.Account.cel_ext_account_id__c
            FROM Task
            WHERE Id IN :ids
        ];
        sendSeamlessNotifications(newItems);
    }

    public static void sendSeamlessNotifications(List<Task> tasks) {
        List<cel_Notifications_Seamless__e> lsEventsSeamless = CEL_Seamless_Notification_Service.eventPlatNotifSeamless(tasks);
        if (!lsEventsSeamless.isEmpty() && !FeatureManagement.checkPermission('NotificationBypassEvent')) {
            EventBus.publish(lsEventsSeamless);
        }
    }

    public static Map<Id, User> getUsersFromTaskOwner(Set<Id> ids) {
        return new Map<ID, User>(
            [SELECT Id, Username, cel_CEGID_Retail_User_Code__c FROM User WHERE Id IN :ids AND cel_CEGID_Retail_User_Code__c != NULL]
        );
    }
}