public with sharing class CEL_Seamless_Notification_Service {
    static Map<String, cel_event_platform_configuration__mdt> platformEventConfMap = CEL_CustomMetadataMgr.getPlatformEventMeta('Seamless');
    static Map<String, String> languages = new Map<String, String>{
        'EN' => 'en',
        'CHI_S' => 'zh-Hans',
        'CHI_TR' => 'zh-Hant',
        'JP' => 'ja',
        'KOR' => 'ko'
    };

    public static List<cel_Notifications_Seamless__e> eventPlatNotifSeamless(List<Task> newItems) {
        Set<Id> ownerIds = new Set<Id>();
        for (Task aTask : newItems) {
            if (aTask.OwnerId != null) {
                ownerIds.add(aTask.OwnerId);
            }
        }
        Map<Id, User> mapOnwers = CEL_PlatformEvent_Helper.getUsersFromTaskOwner(ownerIds);
        List<cel_Notifications_Seamless__e> lsEvents = new List<cel_Notifications_Seamless__e>();

        for (Task aTask : newItems) {
            if (aTask.cel_customer_task_type__c != null) {
                String key;
                if (aTask.cel_customer_task_type__c == 'CCR' && aTask.cel_ccare_case__r.cel_ccare_claim_status__c != null) {
                    key = String.join(
                        new List<String>{ 'cel', aTask.cel_customer_task_type__c, aTask.cel_ccare_case__r.cel_ccare_claim_status__c },
                        '_'
                    );
                } else if (aTask.cel_customer_task_type__c == 'OMN' && aTask.cel_action_type__c != null) {
                    key = String.join(new List<String>{ 'cel', aTask.cel_customer_task_type__c, aTask.cel_action_type__c }, '_');
                } else {
                    key = String.join(new List<String>{ 'cel', aTask.cel_customer_task_type__c }, '_');
                }
                key = key.replaceAll('-', '_'); // CELOMS-2013  we can't use '-' in the key of metadata
                if (platformEventConfMap.containsKey(key)) {
                    cel_Notifications_Seamless__e event = populateEvent(aTask, platformEventConfMap.get(key), mapOnwers);

                    if (event != null) {
                        lsEvents.add(event);
                    }
                }
            }
        }
        return lsEvents;
    }

    public static List<cel_Notifications_Seamless__e> eventPushNotifSeamless(List<cel_Transaction__c> transactions) {
        Set<Id> ownerIds = new Set<Id>();
        for (cel_Transaction__c tr : transactions) {
            if (tr.cel_AccountId__r.OwnerId != null) {
                ownerIds.add(tr.cel_AccountId__r?.OwnerId);
            }
        }
        Map<Id, User> mapOnwers = CEL_PlatformEvent_Helper.getUsersFromTaskOwner(ownerIds);
        List<cel_Notifications_Seamless__e> lsEvents = new List<cel_Notifications_Seamless__e>();

        for (cel_Transaction__c tr : transactions) {
            cel_Notifications_Seamless__e event = populatePushEvent(tr, platformEventConfMap.get('cel_top_client_notif'), mapOnwers);
            if (event != null) {
                lsEvents.add(event);
            }
        }
        return lsEvents;
    }

    public static cel_Notifications_Seamless__e populateEvent(
        Task aTask,
        cel_event_platform_configuration__mdt platformEventConf,
        Map<Id, User> mapOnwers
    ) {
        cel_Notifications_Seamless__e anEvent;
        CEL_SeamlessEvent eventBody = new CEL_SeamlessEvent();

        if (platformEventConf != null && mapOnwers.containsKey(aTask.OwnerId)) {
            for (String langKey : languages.keySet()) {
                CEL_Notification aNotification = getNotification(langKey, platformEventConf);
                String description = (String) platformEventConf.get('cel_description_' + langKey + '__c');
                aNotification.notification_content = populateVarsForTasks(description, aTask);
                eventBody.notifications.add(aNotification);
            }

            CEL_AdditionalData additionalData = new CEL_AdditionalData();
            additionalData.page = platformEventConf.cel_page_name__c;
            additionalData.id_task = aTask.Id;
            additionalData.id_seller = mapOnwers.get(aTask.OwnerId).cel_CEGID_Retail_User_Code__c;

            eventBody.additional_data = additionalData;
            eventBody.user_ids.add(mapOnwers.get(aTask.OwnerId).userName);

            anEvent = new cel_Notifications_Seamless__e();
            anEvent.cel_seamless_notification__c = JSON.serialize(eventBody, true);
        }
        return anEvent;
    }

    public static cel_Notifications_Seamless__e populatePushEvent(
        cel_Transaction__c tr,
        cel_event_platform_configuration__mdt platformEventConf,
        Map<Id, User> mapOnwers
    ) {
        cel_Notifications_Seamless__e anEvent;
        CEL_SeamlessEvent eventBody = new CEL_SeamlessEvent();

        if (platformEventConf != null && mapOnwers.containsKey(tr.cel_AccountId__r.OwnerId)) {
            for (String langKey : languages.keySet()) {
                CEL_Notification aNotification = getNotification(langKey, platformEventConf);
                String description = (String) platformEventConf.get('cel_description_' + langKey + '__c');
                aNotification.notification_content = populateVarsFortransaction(description, tr);
                eventBody.notifications.add(aNotification);
            }

            CEL_AdditionalData additionalData = new CEL_AdditionalData();
            additionalData.page = platformEventConf.cel_page_name__c;
            additionalData.id_seller = mapOnwers.get(tr.cel_AccountId__r.OwnerId).cel_CEGID_Retail_User_Code__c;
            additionalData.id_account = tr.cel_AccountId__c;
            additionalData.id_transaction = tr.Id;
            eventBody.additional_data = additionalData;
            eventBody.user_ids.add(mapOnwers.get(tr.cel_AccountId__r.OwnerId).userName);

            anEvent = new cel_Notifications_Seamless__e();
            anEvent.cel_seamless_notification__c = JSON.serialize(eventBody, true);
        }

        return anEvent;
    }

    public static String populateVarsForTasks(String notificationContent, Task aTask) {
        String caseNumber = aTask.cel_ccare_case__r.CaseNumber;
        String customerCode;

        if (aTask.cel_customer_task_type__c == 'OMN') {
            if (String.isBlank(aTask.cel_order_summary__r?.Account?.cel_ext_account_id__c)) {
                customerCode = aTask.cel_fulfillment_order__r?.Account?.cel_ext_account_id__c;
            } else {
                customerCode = aTask.cel_order_summary__r.Account.cel_ext_account_id__c;
            }
        } else {
            customerCode = aTask.cel_ccare_case__r.Account.cel_ext_account_id__c;
        }
        String skuBIS = aTask.cel_product_sku__c;
        String orderNumber = aTask.cel_omni_order_id__c;

        notificationContent = replaceVar(notificationContent, 'caseNumber', caseNumber);
        notificationContent = replaceVar(notificationContent, 'customerCode', customerCode);
        notificationContent = replaceVar(notificationContent, 'skuBIS', skuBIS);
        notificationContent = replaceVar(notificationContent, 'orderID', orderNumber);

        return notificationContent;
    }

    public static String populateVarsFortransaction(String notificationContent, cel_Transaction__c tr) {
        String clientName = tr.cel_AccountId__r?.name;
        String transactionStoreName = tr.cel_store__r?.Name;
        String transactionAmount = String.valueOf(tr.cel_Total_Net_Value_local_tax_inc_EUR__c);
        notificationContent = replaceVar(notificationContent, 'clientname', clientName);
        notificationContent = replaceVar(notificationContent, 'transactionstorename', transactionStoreName);
        notificationContent = replaceVar(notificationContent, 'transactionamount', transactionAmount);

        return notificationContent;
    }

    public static String replaceVar(String inputString, String varName, String varValue) {
        return String.isEmpty(inputString) ? '' : inputString.replaceAll('\\[' + varName + '\\]', String.isEmpty(varValue) ? '' : varValue);
    }

    public static cel_Notifications_Seamless__e populateBeStylistEvent(cel_event_platform_configuration__mdt platformEventConf, String mainSa) {
        cel_Notifications_Seamless__e anEvent;
        CEL_SeamlessEvent eventBody = new CEL_SeamlessEvent();

        if (platformEventConf != null) {
            for (String langKey : languages.keySet()) {
                CEL_Notification aNotification = getNotification(langKey, platformEventConf);
                aNotification.notification_content = (String) platformEventConf.get('cel_description_' + langKey + '__c');
                eventBody.notifications.add(aNotification);
            }

            CEL_AdditionalData additionalData = new CEL_AdditionalData();
            additionalData.id_seller = mainSa;
            eventBody.additional_data = additionalData;
            anEvent = new cel_Notifications_Seamless__e();
            anEvent.cel_seamless_notification__c = JSON.serialize(eventBody, true);
        }
        return anEvent;
    }

    public static cel_Notifications_Seamless__e populateBrowsingDataEvent(
        cel_event_platform_configuration__mdt platformEventConf,
        Account customer,
        User owner
    ) {
        cel_Notifications_Seamless__e anEvent;
        CEL_SeamlessEvent eventBody = new CEL_SeamlessEvent();

        if (platformEventConf != null) {
            for (String langKey : languages.keySet()) {
                CEL_Notification aNotification = getNotification(langKey, platformEventConf);
                String description = (String) platformEventConf.get('cel_description_' + langKey + '__c');
                aNotification.notification_content = replaceVar(description, 'clientname', customer?.Name);
                eventBody.notifications.add(aNotification);
            }
            CEL_AdditionalData additionalData = new CEL_AdditionalData();
            additionalData.page = 'onlineProductInterest';
            additionalData.id_account = customer?.Id;
            additionalData.id_seller = owner?.cel_CEGID_Retail_User_Code__c;
            eventBody.user_ids.add(owner?.userName);
            eventBody.additional_data = additionalData;
            anEvent = new cel_Notifications_Seamless__e();
            anEvent.cel_seamless_notification__c = JSON.serialize(eventBody, true);
        }
        return anEvent;
    }

    private static CEL_Seamless_Notification_Service.CEL_Notification getNotification(
        String langKey,
        cel_event_platform_configuration__mdt platformEventConf
    ) {
        CEL_Notification aNotification = new CEL_Notification();
        aNotification.lang = languages.get(langKey);
        aNotification.notification_title = (String) platformEventConf.get('cel_subject_' + langKey + '__c');
        return aNotification;
    }

    public class CEL_SeamlessEvent {
        public List<CEL_Notification> notifications = new List<CEL_Notification>();
        public CEL_AdditionalData additional_data;
        public List<String> user_ids = new List<String>();
    }
    public class CEL_Notification {
        public String lang;
        public String notification_title;
        public String notification_content;
    }

    public class CEL_AdditionalData {
        public String page;
        public String id_task;
        public String id_seller;
        public String id_account;
        public String id_transaction;
    }
}