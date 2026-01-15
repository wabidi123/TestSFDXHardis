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
@isTest
private class CEL_Send_NotifTopCltActivity_Batch_TEST {
    static Map<String, cel_event_platform_configuration__mdt> platformEventConf = CEL_CustomMetadataMgr.getPlatformEventMeta('Seamless');

    @testSetup
    static void setupData() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_SALES_ASSOCIATE, CEL_Constants.PERMISSION_SALES_ASSOCIATE);
        System.runAs(owner) {
            List<Account> accounts = new List<Account>();
            List<Case> cases = new List<Case>();
            Product2 aProduct = new Product2(Name = 'lunettes');
            insert aProduct;
            Contact contactMainSA1 = new Contact(FirstName = 'Main', LastName = 'SA 1');
            insert contactMainSA1;
            Account sourceStore = new Account(recordtypeid = CEL_Constants.storeRecordType, name = 'store test', cel_store_code_Y2__c = 'MR03');
            accounts.add(sourceStore);
            Account sourceStore2 = new Account(recordtypeid = CEL_Constants.storeRecordType, name = 'store test 2 ', cel_store_code_Y2__c = 'MR04');
            accounts.add(sourceStore2);
            Account aCustomer = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'Accounttransaction',
                LastName = 'Test',
                cel_ext_account_id__c = 'DIG1596328',
                cel_segmentation__c = 'VIC',
                cel_main_store__c = sourceStore2.id,
                cel_main_SA__c = contactMainSA1.id
            );
            accounts.add(aCustomer);
            insert accounts;
            cel_Transaction__c aTransaction = new cel_Transaction__c(
                cel_AccountId__c = aCustomer.id,
                cel_transaction_real_date__c = datetime.now().addhours(24),
                cel_store__c = sourceStore.id
            );
            insert aTransaction;

            cel_Transaction_Line__c aTransactionLine = new cel_Transaction_Line__c(
                Name = 'product transacion',
                cel_transaction__c = aTransaction.id,
                cel_Product2Id__c = aProduct.id
            );
            insert aTransactionLine;
        }

    }

    @isTest
    static void testExecutePublishesEvent() {
        Test.startTest();
        // Execute batch with scope size 200
        Id jobId = Database.executeBatch(new CEL_Send_NotifTopClientActivity_Batch(), 200);
        Test.stopTest();

        System.assertNotEquals(null, jobId, 'Job Id should not be null');

        AsyncApexJob job = [
            SELECT Id, JobType, Status, ApexClass.Name
            FROM AsyncApexJob
            WHERE Id = :jobId
        ];

        System.assertEquals('BatchApex', job.JobType, 'Job type should be BatchApex');
        System.assertEquals('CEL_Send_NotifTopClientActivity_Batch', job.ApexClass.Name, 'Class name should match');
        System.assertEquals('Completed', job.Status, 'Batch should have run after stopTest()');
    }

    @isTest
    static void testPublishesEvent() {
        user us = [SELECT id, cel_CEGID_Retail_User_Code__c FROM user WHERE profile.name = 'Sales Associate' LIMIT 1];

        cel_Notifications_Seamless__e lsEventsSeamless = CEL_Seamless_Notification_Service.populateBeStylistEvent(
            platformEventConf.get('cel_top_client_notif'),
            us.cel_CEGID_Retail_User_Code__c
        );

        System.assertNOTEquals(null, lsEventsSeamless, 'Event should be created !!!');
        CEL_Seamless_Notification_Service.CEL_SeamlessEvent eventBody = (CEL_Seamless_Notification_Service.CEL_SeamlessEvent) JSON.deserializeStrict(
            lsEventsSeamless.cel_seamless_notification__c,
            CEL_Seamless_Notification_Service.CEL_SeamlessEvent.class
        );

        System.assertEquals(5, eventBody.notifications.size(), '5 Language should be created !!!');

        cel_event_platform_configuration__mdt platformEventConfig = platformEventConf.get('cel_top_client_notif');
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