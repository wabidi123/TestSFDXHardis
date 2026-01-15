@isTest
private class CEL_Send_NotifStylist_Batch_Test {
    static Map<String, cel_event_platform_configuration__mdt> platformEventConf = CEL_CustomMetadataMgr.getPlatformEventMeta('Seamless');

    @testSetup
    static void setupData() {
        Contact aContact = new Contact(FirstName = 'Fname1SA', LastName = 'Lname1SA', cel_ext_sale_associate_code__c = 'RETAIL123');
        insert aContact;

        Profile salesAssociate = [SELECT id, name FROM profile WHERE name = 'sales Associate' LIMIT 1];

        User ud = new User(
            alias = 'testu',
            email = 'testuser@celine.fr',
            cel_UserCube_ID__c = 'test99999',
            cel_Out_Date__c = date.today().addDays(1),
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            profileid = salesAssociate.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR001',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_user_employee_status__c = 'ATE',
            cel_CEGID_Retail_User_Code__c = 'RETAIL123',
            cel_Main_SA_Contact__c = aContact.id
        );
        insert ud;
        Account aAccount = new Account(
            FirstName = 'Fname',
            LastName = 'Lname',
            cel_customer_main_store__c = 'FR001',
            cel_segmentation__c = 'VIC',
            cel_main_sa__c = aContact.id
        );
        insert aAccount;
    }

    @isTest
    static void testExecutePublishesEvent() {
        Test.startTest();
        // Execute batch with scope size 200
        Id jobId = Database.executeBatch(new CEL_Send_NotifStylist_Batch(), 200);
        Test.stopTest();

        System.assertNotEquals(null, jobId, 'Job Id should not be null');

        AsyncApexJob job = [
            SELECT Id, JobType, Status, ApexClass.Name
            FROM AsyncApexJob
            WHERE Id = :jobId
        ];

        System.assertEquals('BatchApex', job.JobType, 'Job type should be BatchApex');
        System.assertEquals('CEL_Send_NotifStylist_Batch', job.ApexClass.Name, 'Class name should match');
        System.assertEquals('Completed', job.Status, 'Batch should have run after stopTest()');
    }

    @isTest
    static void testPublishesEvent() {
        user us = [SELECT id, cel_CEGID_Retail_User_Code__c FROM user WHERE profile.name = 'Sales Associate' LIMIT 1];

        cel_Notifications_Seamless__e lsEventsSeamless = CEL_Seamless_Notification_Service.populateBeStylistEvent(
            platformEventConf.get('cel_stylist'),
            us.cel_CEGID_Retail_User_Code__c
        );

        System.assertNOTEquals(null, lsEventsSeamless, 'Event should be created !!!');
        CEL_Seamless_Notification_Service.CEL_SeamlessEvent eventBody = (CEL_Seamless_Notification_Service.CEL_SeamlessEvent) JSON.deserializeStrict(
            lsEventsSeamless.cel_seamless_notification__c,
            CEL_Seamless_Notification_Service.CEL_SeamlessEvent.class
        );

        System.assertEquals(5, eventBody.notifications.size(), '5 Language should be created !!!');

        cel_event_platform_configuration__mdt platformEventConfig = platformEventConf.get('cel_stylist');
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