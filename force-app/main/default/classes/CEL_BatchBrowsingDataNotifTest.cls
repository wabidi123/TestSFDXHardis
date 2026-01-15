@isTest
private class CEL_BatchBrowsingDataNotifTest {
    static Map<String, cel_event_platform_configuration__mdt> platformEventConf = CEL_CustomMetadataMgr.getPlatformEventMeta('Seamless');

    @testSetup
    static void setup() {
        List<Account> masters = new List<Account>();
        List<cel_browsing_data__c> browsingDatas = new List<cel_browsing_data__c>();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
        insert aContact;
        User u = new User(
            alias = 'testBrow',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USER.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = aContact.id
        );
        insert u;
        account acc1 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '98569856',
            FirstName = 'TestBrowsingData',
            LastName = 'TestName666',
            cel_segmentation__c = 'VIC',
            OwnerId = u.id
        );
        masters.add(acc1);
        account acc2 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '985625896',
            FirstName = 'TestvisitWebsite',
            LastName = 'TestName88',
            cel_segmentation__c = 'VIC',
            OwnerId = u.id
        );
        masters.add(acc2);

        insert masters;

        Product2 aProduct = new Product2(Name = ' product Bag', cel_id_sku__c = 'SKUX0501', cel_color_gen_code__c = 'SKUX0501.C1');

        insert aProduct;

        cel_browsing_data__c data1 = new cel_browsing_data__c(cel_customer__c = acc1.id, cel_product__c = aProduct.id, cel_number_of_visits__c = 5);
        browsingDatas.add(data1);
        cel_browsing_data__c data2 = new cel_browsing_data__c(cel_customer__c = acc2.id, cel_product__c = aProduct.id, cel_number_of_visits__c = 6);
        browsingDatas.add(data2);
        insert browsingDatas;
    }

    @IsTest
    static void testBatch() {
        User uDB = [
            SELECT Id, FirstName, LastName, Email, Alias, cel_CEGID_Retail_User_Code__c, username, IsActive
            FROM User
            WHERE alias = 'testBrow'
            LIMIT 1
        ];
        System.runAs(uDB) {
            Test.startTest();
            Id jobId = Database.executeBatch(new CEL_BatchBrowsingDataNotif(), 200);
            Test.stopTest();

            cel_browsing_data__c dataa = [
                SELECT id, cel_customer__r.name, cel_customer__c, cel_customer__r.OwnerId
                FROM cel_browsing_data__c
                WHERE cel_number_of_visits__c = 5
            ];

            cel_Notifications_Seamless__e lsEventsSeamless = CEL_Seamless_Notification_Service.populateBrowsingDataEvent(
                platformEventConf.get('cel_browsing_data'),
                dataa.cel_customer__r,
                uDB
            );

            System.assertNOTEquals(null, lsEventsSeamless, 'Event should be created !!!');
            CEL_Seamless_Notification_Service.CEL_SeamlessEvent eventBody = (CEL_Seamless_Notification_Service.CEL_SeamlessEvent) JSON.deserializeStrict(
                lsEventsSeamless.cel_seamless_notification__c,
                CEL_Seamless_Notification_Service.CEL_SeamlessEvent.class
            );

            System.assertEquals(5, eventBody.notifications.size(), '5 Language should be created !!!');

            cel_event_platform_configuration__mdt platformEventConfig = platformEventConf.get('cel_browsing_data');
            System.assertNotEquals(null, platformEventConfig, 'cel_event_platform_configuration__mdt for push top activity  should not be null!!!');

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

            System.assertEquals(notificationEN.notification_title, platformEventConfig.cel_subject_EN__c, 'Both english titles should be equal !!!');
            System.assertEquals(
                notificationCHI_S.notification_title,
                platformEventConfig.cel_subject_CHI_S__c,
                'Both simplified chinese titles should be equal !!!'
            );
            System.assertEquals(
                notificationCHI_TR.notification_title,
                platformEventConfig.cel_subject_CHI_TR__c,
                'Both traditional chinese titles should be equal !!!'
            );
            System.assertEquals(notificationJP.notification_title, platformEventConfig.cel_subject_JP__c, 'Both japanese titles should be equal !!!');
            System.assertEquals(notificationKOR.notification_title, platformEventConfig.cel_subject_KOR__c, 'Both korean titles should be equal !!!');
        }
    }
}