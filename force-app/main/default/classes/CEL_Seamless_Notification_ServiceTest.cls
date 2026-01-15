@isTest
public class CEL_Seamless_Notification_ServiceTest {
    static Map<String, cel_event_platform_configuration__mdt> platformEventConf = CEL_CustomMetadataMgr.getPlatformEventMeta('Seamless');
    @TestSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_SALES_ASSOCIATE, CEL_Constants.PERMISSION_SALES_ASSOCIATE);
        System.runAs(owner) {
            List<Account> accounts = new List<Account>();
            List<Case> cases = new List<Case>();

            Product2 aProduct = new Product2(Name = 'lunettes');
            insert aProduct;

            Account anAccount = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'account test', cel_ext_account_id__c = 'DIG000001');
            accounts.add(anAccount);
            Account sourceStore = new Account(recordtypeid = CEL_Constants.storeRecordType, name = 'store test', cel_store_code_Y2__c = 'MR03');
            accounts.add(sourceStore);
            insert accounts;
            cel_task_tracking_line__c ataskTrakingLine = new cel_task_tracking_line__c(
                cel_sku__c = 'M01363360.XXXX',
                cel_product__c = aProduct.Id,
                cel_store_code__c = 'US007',
                ownerId = userinfo.getuserid(),
                cel_external_id__c = String.join(new List<String>{ 'M01363360.XXXX', 'US007', userinfo.getuserid() }, '-')
            );

            insert ataskTrakingLine;

            // BIS Task
            task aTask = new Task(
                activitydate = Date.today(),
                cel_Activity_Status__c = 'TODO',
                cel_CAM__c = false,
                cel_customer_Task_Type__c = 'BIS',
                cel_do_not_display__c = false,
                cel_end_date__c = Date.today().addDays(6),
                cel_recommended_category__c = false,
                OwnerID = userinfo.getuserid(),
                RecordTypeId = CEL_Constants.TaskClientelingID,
                Status = 'OPEN',
                Subject = System.Label.CEL_BIS_Task_description,
                Type = 'ADT',
                cel_tracking_line__c = ataskTrakingLine.Id
            );
            insert aTask;

            // DTS Task
            task aDtsTask = new Task(
                activitydate = Date.today(),
                cel_Activity_Status__c = 'TODO',
                cel_CAM__c = false,
                cel_customer_Task_Type__c = 'DTS',
                cel_do_not_display__c = false,
                cel_end_date__c = Date.today().addDays(6),
                cel_recommended_category__c = false,
                OwnerID = userinfo.getuserid(),
                RecordTypeId = CEL_Constants.TaskClientelingID,
                Status = 'OPEN',
                Subject = System.Label.CEL_BIS_Task_description,
                Type = 'ADT',
                cel_tracking_line__c = ataskTrakingLine.Id
            );
            insert aDtsTask;

            Case aCaseCLDTC = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_claim_status__c = 'CLDTC',
                cel_ccare_claim_source__c = sourceStore.Id,
                AccountId = anAccount.Id
            );
            insert aCaseCLDTC;
        }
    }

    @isTest
    static void testPopulateEventBIS() {
        List<Task> tasks = [
            SELECT
                Id,
                cel_ccare_case__c,
                OwnerId,
                cel_customer_task_type__c,
                cel_ccare_claim_request_type__c,
                cel_ccare_case__r.cel_ccare_claim_status__c,
                cel_ccare_case__r.CaseNumber,
                cel_ccare_case__r.cel_ccare_claim_source__c,
                cel_ccare_case__r.cel_ccare_claim_source__r.cel_ext_account_id__c,
                cel_product_sku__c,
                cel_omni_order_id__c,
                cel_ccare_case__r.Account.cel_ext_account_id__c
            FROM Task
            WHERE cel_customer_task_type__c = 'BIS'
        ];
        System.assertEquals(1, tasks.size(), 'Only one BIS task should be created !!!');
        Task bisTask = tasks.get(0);
        User bisTaskOwner = [SELECT Id, userName, cel_CEGID_Retail_User_Code__c FROM User WHERE Id = :bisTask.OwnerId];

        List<cel_Notifications_Seamless__e> lsEventsSeamless = CEL_Seamless_Notification_Service.eventPlatNotifSeamless(tasks);
        System.assertEquals(1, lsEventsSeamless.size(), 'Only one Event should be created !!!');
        cel_Notifications_Seamless__e anEvent = lsEventsSeamless.get(0);
        CEL_Seamless_Notification_Service.CEL_SeamlessEvent eventBody = (CEL_Seamless_Notification_Service.CEL_SeamlessEvent) JSON.deserializeStrict(
            anEvent.cel_seamless_notification__c,
            CEL_Seamless_Notification_Service.CEL_SeamlessEvent.class
        );

        System.assertEquals(5, eventBody.notifications.size(), '5 Language should be created !!!');

        String key = String.join(new List<String>{ 'cel', bisTask.cel_customer_task_type__c }, '_');
        cel_event_platform_configuration__mdt bisPlatformEventConf = platformEventConf.get(key);
        System.assertNotEquals(null, bisPlatformEventConf, 'cel_event_platform_configuration__mdt for BIS should not be null!!!');

        CEL_Seamless_Notification_Service.CEL_Notification notificationEN = eventBody.notifications.get(0);
        CEL_Seamless_Notification_Service.CEL_Notification notificationCHI_S = eventBody.notifications.get(1);
        CEL_Seamless_Notification_Service.CEL_Notification notificationCHI_TR = eventBody.notifications.get(2);
        CEL_Seamless_Notification_Service.CEL_Notification notificationJP = eventBody.notifications.get(3);
        CEL_Seamless_Notification_Service.CEL_Notification notificationkor = eventBody.notifications.get(4);

        System.assertEquals(notificationEN.lang, 'en', 'Language should be english !!!');
        System.assertEquals(notificationCHI_S.lang, 'zh-Hans', 'Language should be simplified chinese !!!');
        System.assertEquals(notificationCHI_TR.lang, 'zh-Hant', 'Language should be traditional chinese !!!');
        System.assertEquals(notificationJP.lang, 'ja', 'Language should be Japanese !!!');
        System.assertEquals(notificationkor.lang, 'ko', 'Language should be KOREAN !!!');

        System.assertEquals(notificationEN.notification_title, bisPlatformEventConf.cel_subject_EN__c, 'Both english titles should be equal !!!');
        System.assertEquals(
            notificationCHI_S.notification_title,
            bisPlatformEventConf.cel_subject_CHI_S__c,
            'Both simplified chinese titles should be equal !!!'
        );
        System.assertEquals(
            notificationCHI_TR.notification_title,
            bisPlatformEventConf.cel_subject_CHI_TR__c,
            'Both traditional chinese titles should be equal !!!'
        );
        System.assertEquals(notificationJP.notification_title, bisPlatformEventConf.cel_subject_JP__c, 'Both japanese titles should be equal !!!');
        System.assertEquals(notificationKOR.notification_title, bisPlatformEventConf.cel_subject_KOR__c, 'Both korean titles should be equal !!!');

        String descriptionEN = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_EN__c, bisTask);
        String descriptionCHS = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_CHI_S__c, bisTask);
        String descriptionCHT = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_CHI_TR__c, bisTask);
        String descriptionJP = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_JP__c, bisTask);
        String descriptionKOR = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_KOR__c, bisTask);

        System.assertEquals(notificationEN.notification_content, descriptionEN, 'Both english descriptions should be equal !!!');
        System.assertEquals(notificationCHI_S.notification_content, descriptionCHS, 'Both simplified chinese descriptions should be equal !!!');
        System.assertEquals(notificationCHI_TR.notification_content, descriptionCHT, 'Both traditional chinese descriptions should be equal !!!');
        System.assertEquals(notificationJP.notification_content, descriptionJP, 'Both japanese descriptions should be equal !!!');
        System.assertEquals(notificationkor.notification_content, descriptionKOR, 'Both Korean descriptions should be equal !!!');

        System.assertEquals(eventBody.user_ids, new List<String>{ bisTaskOwner.userName }, 'Both usernames should be equal !!!');
        System.assertEquals(eventBody.additional_data.page, bisPlatformEventConf.cel_page_name__c, 'Page name should be equal to Expected !!!');
        System.assertEquals(eventBody.additional_data.id_task, bisTask.Id, 'id_task should be equal to task ID !!!');
        System.assertEquals(
            eventBody.additional_data.id_seller,
            bisTaskOwner.cel_CEGID_Retail_User_Code__c,
            'id_seller should be equal to User cegid retail code !!!'
        );
    }

    @isTest
    static void testPopulateEventCCR() {
        List<Task> tasks = [
            SELECT
                Id,
                cel_ccare_case__c,
                OwnerId,
                cel_customer_task_type__c,
                cel_ccare_claim_request_type__c,
                cel_ccare_case__r.cel_ccare_claim_status__c,
                cel_ccare_case__r.CaseNumber,
                cel_ccare_case__r.cel_ccare_claim_source__c,
                cel_ccare_case__r.cel_ccare_claim_source__r.cel_ext_account_id__c,
                cel_product_sku__c,
                cel_omni_order_id__c,
                cel_ccare_case__r.Account.cel_ext_account_id__c
            FROM Task
            WHERE cel_customer_task_type__c = 'CCR'
        ];
        System.assertEquals(1, tasks.size(), 'Only one BIS task should be created !!!');
        Task bisTask = tasks.get(0);
        User bisTaskOwner = [SELECT Id, userName, cel_CEGID_Retail_User_Code__c FROM User WHERE Id = :bisTask.OwnerId];

        List<cel_Notifications_Seamless__e> lsEventsSeamless = CEL_Seamless_Notification_Service.eventPlatNotifSeamless(tasks);
        System.assertEquals(1, lsEventsSeamless.size(), 'Only one Event should be created !!!');
        cel_Notifications_Seamless__e anEvent = lsEventsSeamless.get(0);
        CEL_Seamless_Notification_Service.CEL_SeamlessEvent eventBody = (CEL_Seamless_Notification_Service.CEL_SeamlessEvent) JSON.deserializeStrict(
            anEvent.cel_seamless_notification__c,
            CEL_Seamless_Notification_Service.CEL_SeamlessEvent.class
        );

        System.assertEquals(5, eventBody.notifications.size(), '5 Language should be created !!!');

        String key = String.join(
            new List<String>{ 'cel', tasks.get(0).cel_customer_task_type__c, tasks.get(0).cel_ccare_case__r.cel_ccare_claim_status__c },
            '_'
        );
        cel_event_platform_configuration__mdt bisPlatformEventConf = platformEventConf.get(key);
        System.assertNotEquals(null, bisPlatformEventConf, 'cel_event_platform_configuration__mdt for BIS should not be null!!!');

        CEL_Seamless_Notification_Service.CEL_Notification notificationEN = eventBody.notifications.get(0);
        CEL_Seamless_Notification_Service.CEL_Notification notificationCHI_S = eventBody.notifications.get(1);
        CEL_Seamless_Notification_Service.CEL_Notification notificationCHI_TR = eventBody.notifications.get(2);
        CEL_Seamless_Notification_Service.CEL_Notification notificationJP = eventBody.notifications.get(3);
        CEL_Seamless_Notification_Service.CEL_Notification notificationKOR = eventBody.notifications.get(4);

        System.assertEquals(notificationEN.lang, 'en', 'Language should be english !!!');
        System.assertEquals(notificationCHI_S.lang, 'zh-Hans', 'Language should be simplified chinese !!!');
        System.assertEquals(notificationCHI_TR.lang, 'zh-Hant', 'Language should be traditional chinese !!!');
        System.assertEquals(notificationJP.lang, 'ja', 'Language should be Japanese !!!');
        System.assertEquals(notificationKOR.lang, 'ko', 'Language should be Korean !!!');

        System.assertEquals(notificationEN.notification_title, bisPlatformEventConf.cel_subject_EN__c, 'Both english titles should be equal !!!');
        System.assertEquals(
            notificationCHI_S.notification_title,
            bisPlatformEventConf.cel_subject_CHI_S__c,
            'Both simplified chinese titles should be equal !!!'
        );
        System.assertEquals(
            notificationCHI_TR.notification_title,
            bisPlatformEventConf.cel_subject_CHI_TR__c,
            'Both traditional chinese titles should be equal !!!'
        );
        System.assertEquals(notificationJP.notification_title, bisPlatformEventConf.cel_subject_JP__c, 'Both japanese titles should be equal !!!');
        System.assertEquals(notificationKOR.notification_title, bisPlatformEventConf.cel_subject_KOR__c, 'Both korean titles should be equal !!!');

        String descriptionEN = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_EN__c, bisTask);
        String descriptionCHS = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_CHI_S__c, bisTask);
        String descriptionCHT = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_CHI_TR__c, bisTask);
        String descriptionJP = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_JP__c, bisTask);
        String descriptionKOR = CEL_Seamless_Notification_Service.populateVarsForTasks(bisPlatformEventConf.cel_description_KOR__c, bisTask);

        System.assertEquals(notificationEN.notification_content, descriptionEN, 'Both english descriptions should be equal !!!');
        System.assertEquals(notificationCHI_S.notification_content, descriptionCHS, 'Both simplified chinese descriptions should be equal !!!');
        System.assertEquals(notificationCHI_TR.notification_content, descriptionCHT, 'Both traditional chinese descriptions should be equal !!!');
        System.assertEquals(notificationJP.notification_content, descriptionJP, 'Both japanese descriptions should be equal !!!');
        System.assertEquals(notificationKOR.notification_content, descriptionKOR, 'Both korean descriptions should be equal !!!');

        System.assertEquals(eventBody.user_ids, new List<String>{ bisTaskOwner.userName }, 'Both usernames should be equal !!!');
        System.assertEquals(eventBody.additional_data.page, bisPlatformEventConf.cel_page_name__c, 'Page name should be equal to Expected !!!');
        System.assertEquals(eventBody.additional_data.id_task, bisTask.Id, 'id_task should be equal to task ID !!!');
        System.assertEquals(
            eventBody.additional_data.id_seller,
            bisTaskOwner.cel_CEGID_Retail_User_Code__c,
            'id_seller should be equal to User cegid retail code !!!'
        );
    }

    @isTest
    static void testPopulateEventDTS() {
        List<Task> tasks = [
            SELECT
                Id,
                cel_ccare_case__c,
                OwnerId,
                cel_customer_task_type__c,
                cel_ccare_claim_request_type__c,
                cel_ccare_case__r.cel_ccare_claim_status__c,
                cel_ccare_case__r.CaseNumber,
                cel_ccare_case__r.cel_ccare_claim_source__c,
                cel_ccare_case__r.cel_ccare_claim_source__r.cel_ext_account_id__c,
                cel_product_sku__c,
                cel_omni_order_id__c,
                cel_ccare_case__r.Account.cel_ext_account_id__c
            FROM Task
            WHERE cel_customer_task_type__c = 'DTS'
        ];
        System.assertEquals(1, tasks.size(), 'Only one DTS task should be created !!!');
        Task dtsTask = tasks.get(0);
        User bisTaskOwner = [SELECT Id, userName, cel_CEGID_Retail_User_Code__c FROM User WHERE Id = :dtsTask.OwnerId];

        List<cel_Notifications_Seamless__e> lsEventsSeamless = CEL_Seamless_Notification_Service.eventPlatNotifSeamless(tasks);
        System.assertEquals(1, lsEventsSeamless.size(), 'Only one Event should be created !!!');
        cel_Notifications_Seamless__e anEvent = lsEventsSeamless.get(0);
        CEL_Seamless_Notification_Service.CEL_SeamlessEvent eventBody = (CEL_Seamless_Notification_Service.CEL_SeamlessEvent) JSON.deserializeStrict(
            anEvent.cel_seamless_notification__c,
            CEL_Seamless_Notification_Service.CEL_SeamlessEvent.class
        );

        System.assertEquals(5, eventBody.notifications.size(), '5 Language should be created !!!');
        String key = String.join(new List<String>{ 'cel', dtsTask.cel_customer_task_type__c }, '_');
        cel_event_platform_configuration__mdt dtsPlatformEventConf = platformEventConf.get(key);
        System.assertNotEquals(null, dtsPlatformEventConf, 'cel_event_platform_configuration__mdt for dts should not be null!!!');

        CEL_Seamless_Notification_Service.CEL_Notification notificationKOR = eventBody.notifications.get(4);

        System.assertEquals(notificationKOR.lang, 'ko', 'Language should be Korean !!!');
        System.assertEquals(notificationKOR.notification_title, dtsPlatformEventConf.cel_subject_KOR__c, 'Both korean titles should be equal !!!');
    }

}