@isTest
public class CEL_BatchGoodGradeAlertTask_TEST {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @testSetup
    static void setup() {
      User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
      System.runAs(owner) {
        Date lastPurchaseDate = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('good_grade_meta').cel_start_date__c));

        Account accountStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'VOC Alert (Good Grade)',
            name = 'storetest'
        );
        insert accountStore;

        List<Account> masters = new List<Account>{
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456789',
                FirstName = 'TestMaster1',
                LastName = 'TestName1',
                cel_last_purchase_date__c = lastPurchaseDate,
                cel_segmentation__c = 'FASHR',
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '12345678',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_last_purchase_date__c = lastPurchaseDate,
                cel_segmentation__c = 'FASHC',
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456788',
                FirstName = 'TestMaster1CBDT',
                LastName = 'TestName1',
                cel_last_purchase_date__c = lastPurchaseDate,
                cel_segmentation__c = 'FASHR', 
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_privacy_policy_consent__c = 'Y',
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456799',
                FirstName = 'TestMaster1CBDTCross',
                LastName = 'TestName1',
                cel_last_purchase_date__c = lastPurchaseDate,
                cel_segmentation__c = 'FASHR',
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_privacy_policy_consent__c = 'N',
                cel_cross_border_data_transfer_consent__c = 'Y',
                cel_customer_local_type__c = 'True'
            )
        };

        for (Account acc : masters) {
            acc.cel_main_store__c = accountStore.Id;
        }

        insert masters;

        Contact ct = new contact(Firstname = 'Test', Lastname = 'test');
        insert ct;

        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];

        User u = new User(
            alias = 'test1234',
            email = 'test12345@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'ENG',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = ct.id
        );
        insert u;

        // VOC Data set
        List<cel_VOC_Feedback__c> VOCList = new List<cel_VOC_Feedback__c>();
        cel_VOC_Feedback__c VOCFeedBack1 = new cel_VOC_Feedback__c();
        VOCFeedBack1.cel_sale_associate__c = ct.id;
        VOCFeedBack1.cel_related_customer__c = masters.get(0).Id;
        VOCFeedBack1.cel_Q1__c = 5;
        VOCFeedBack1.cel_Q2_1__c = 4;
        VOCFeedBack1.cel_Q2_2__c = 4;
        VOCFeedBack1.cel_Q2_3__c = 4;
        VOCFeedBack1.cel_Q2_4__c = 4;
        VOCFeedBack1.cel_Q2_5__c = 4;
        VOCFeedBack1.cel_Q2_6__c = 4;
        VOCFeedBack1.cel_Q2_7__c = 4;
        VOCFeedBack1.cel_Q2_8__c = 4;
        VOCFeedBack1.recordTypeId = CEL_Constants.salesVocRecordType;
        VOCFeedBack1.cel_Q4__c = 'Yes, I agree to be contacted';
        VOCFeedBack1.cel_answer_date__c = date.today().adddays(-4);
        VOCList.add(VOCFeedBack1);
        cel_VOC_Feedback__c VOCFeedBack2 = new cel_VOC_Feedback__c();
        VOCFeedBack2.cel_sale_associate__c = ct.id;
        VOCFeedBack2.cel_related_customer__c = masters.get(1).Id;
        VOCFeedBack2.cel_Q1__c = 5;
        VOCFeedBack2.cel_Q2_1__c = 4;
        VOCFeedBack2.cel_Q2_2__c = 4;
        VOCFeedBack2.cel_Q2_3__c = 4;
        VOCFeedBack2.cel_Q2_4__c = 4;
        VOCFeedBack2.cel_Q2_5__c = 4;
        VOCFeedBack2.cel_Q2_6__c = 4;
        VOCFeedBack2.cel_Q2_7__c = 4;
        VOCFeedBack2.cel_Q2_8__c = 4;
        VOCFeedBack2.recordTypeId = CEL_Constants.salesVocRecordType;
        VOCFeedBack2.cel_Q4__c = 'No, I do not agree to be contacted';
        VOCFeedBack2.cel_answer_date__c = date.today().adddays(-4);
        VOCList.add(VOCFeedBack2);
        cel_VOC_Feedback__c VOCFeedBack3 = new cel_VOC_Feedback__c();
        VOCFeedBack3.cel_sale_associate__c = ct.id;
        VOCFeedBack3.cel_related_customer__c = masters.get(2).Id;
        VOCFeedBack3.cel_Q1__c = 5;
        VOCFeedBack3.cel_Q2_1__c = 4;
        VOCFeedBack3.cel_Q2_2__c = 4;
        VOCFeedBack3.cel_Q2_3__c = 4;
        VOCFeedBack3.cel_Q2_4__c = 4;
        VOCFeedBack3.cel_Q2_5__c = 4;
        VOCFeedBack3.cel_Q2_6__c = 4;
        VOCFeedBack3.cel_Q2_7__c = 4;
        VOCFeedBack3.cel_Q2_8__c = 4;
        VOCFeedBack3.recordTypeId = CEL_Constants.salesVocRecordType;
        VOCFeedBack3.cel_Q4__c = 'Yes, I agree to be contacted';
        VOCFeedBack3.cel_answer_date__c = date.today().adddays(-4);
        VOCList.add(VOCFeedBack3);
        cel_VOC_Feedback__c VOCFeedBack4 = new cel_VOC_Feedback__c();
        VOCFeedBack4.cel_sale_associate__c = ct.id;
        VOCFeedBack4.cel_related_customer__c = masters.get(3).Id;
        VOCFeedBack4.cel_Q1__c = 5;
        VOCFeedBack4.cel_Q2_1__c = 4;
        VOCFeedBack4.cel_Q2_2__c = 4;
        VOCFeedBack4.cel_Q2_3__c = 4;
        VOCFeedBack4.cel_Q2_4__c = 4;
        VOCFeedBack4.cel_Q2_5__c = 4;
        VOCFeedBack4.cel_Q2_6__c = 4;
        VOCFeedBack4.cel_Q2_7__c = 4;
        VOCFeedBack4.cel_Q2_8__c = 4;
        VOCFeedBack4.recordTypeId = CEL_Constants.salesVocRecordType;
        VOCFeedBack4.cel_Q4__c = 'Yes, I agree to be contacted';
        VOCFeedBack4.cel_answer_date__c = date.today().adddays(-4);
        VOCList.add(VOCFeedBack4);

        insert VOCList;
    } 
    }

    @isTest
    static void testBatch() {
        Test.startTest();
        List<Account> items = [
            SELECT
                Id,
                Name,
                OwnerId,
                Owner.LanguageLocaleKey,
                cel_birthdate_day__c,
                cel_birthdate_month__c,
                cel_Last_Contact_Date__c,
                account.cel_main_store__r.cel_Seamless_Task_Typology__c,
                cel_segmentation__c,
                cel_last_purchase_date__c,
                cel_local_customer__c,
                cel_first_purchase_date__c,
                FirstName,
                cel_automated_tasks_contactability__c,
                cel_PIPL_contactability__c,
                cel_is_email_contactable__c,
                cel_is_second_email_contactable__c,
                cel_is_Homephone_contactable__c,
                cel_is_OtherPhone_contactable__c,
                cel_is_MobilePhone_contactable__c,
                cel_is_SMS_contactable__c
            FROM Account
            WHERE RecordTypeId = :CEL_Constants.peronAccountRtID
        ];
        CEL_BatchGoodGradeAlertTasks.CEL_createGoodGradeAlertTasks(items, taskMetadataMap.get('good_grade_meta'));
        Test.stopTest();

        List<Task> tasks = [SELECT Id,cel_Customer_Task_Type__c FROM Task WHERE cel_Customer_Task_Type__c = 'VOC-GG' AND accountId IN :items];
        System.assertEquals(tasks.size(), 2, '2 Tasks need to be created!');
    }
}