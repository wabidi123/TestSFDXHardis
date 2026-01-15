@isTest
public class CEL_BatchTaskGenerator_TEST {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
        Date firstPurchaseDateWelcome = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('welcome_meta').cel_start_date__c));
        Date firstPurchaseDateBrand = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('brand_meta').cel_start_date__c));
        Date targetDateBirthday = Date.today().addDays(Integer.valueOf(taskMetadataMap.get('birthday_vip_meta').cel_start_date__c));
        Date lastPurchaseDateSecondVisit = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('second_visit_meta').cel_start_date__c));
        Date lastPurchaseDateSleepyAlert = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('sleepy_meta').cel_start_date__c));
        Date lastPurchaseDateVic = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('downgrade_vic_meta').cel_start_date__c));
        Date lastPurchaseDateVvic = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('downgrade_vvic_meta').cel_start_date__c));
        Date lastPurchaseDatePrerep = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('downgrade_prerep_meta').cel_start_date__c));
        Date lastPurchaseDateGoodGrade = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('good_grade_meta').cel_start_date__c));
        Date lastContactDate = Date.today().addDays(-121);
        Contact c = new contact(Firstname = 'Test', Lastname = 'test');
        insert c;

        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        Profile profileCSC = [ SELECT Id FROM profile WHERE Name = 'CSC' LIMIT 1];
        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_Main_SA_Contact__c = c.id
        );
        insert u;
        User userCSC = new User(
            alias = 'testkor',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test03',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST1',
            localesidkey = 'fr_FR_EURO',
            IsActive = true,
            profileid = profileCSC.id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test1',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            cel_user_employee_status__c = 'ATE',
            cel_Main_SA_Contact__c = c.id
        );
        insert userCSC;
        List<Account> stores = new List<Account>{
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Thank You Note',
                name = 'storeWelcome'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Best Client Birthday',
                name = 'storeTopClient'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Best Client Birthday',
                name = 'storeBrand'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Best Client To Reengage',
                name = 'storeDowngradeVic'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Best Client To Reengage',
                name = 'storeDowngradeVVIC'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Best Client To Reengage',
                name = 'storeDowngradePrerep'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'VOC Alert (Good Grade)',
                name = 'storeGoodGrade'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Second Visit Activation',
                name = 'storeSecondVisit'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Second Visit Activation',
                name = 'storeSleepy'
            ),
            new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Best Client To Reengage',
                name = 'storeDowngradeElite'
            ),
            new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Second Visit Activation',
            name = 'storeSecondVisitCrusher'
        )
        };
        insert stores;

        List<Account> masters = new List<Account>{
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123',
                FirstName = 'TestMaster1',
                LastName = 'TestName1',
                cel_first_purchase_date__c = firstPurchaseDateWelcome,
                cel_segmentation__c = 'FASHC',
                cel_is_eco_guest__c = false,
                cel_is_email_contactibiliy__c = true,
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                PersonMobilePhone = '123',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_birthdate_day__c = targetDateBirthday.day(),
                cel_birthdate_month__c = targetDateBirthday.month(),
                cel_segmentation__c = 'VVIC',
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '12345',
                FirstName = 'TestMaster3',
                LastName = 'TestName3',
                cel_first_purchase_date__c = firstPurchaseDateBrand,
                cel_segmentation__c = 'FASHC',
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_last_purchase_date__c = Date.today().addDays(-91),
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456',
                FirstName = 'TestMaster4',
                LastName = 'TestName4',
                cel_last_purchase_date__c = lastPurchaseDateVic,
                cel_Last_Contact_Date__c = lastContactDate,
                cel_segmentation__c = 'VIC',
                cel_last_outreach_date__c = Date.today().AddDays(-31),
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234567',
                FirstName = 'TestMaster5',
                LastName = 'TestName5',
                cel_last_purchase_date__c = lastPurchaseDatePrerep,
                cel_Last_Contact_Date__c = lastContactDate,
                cel_segmentation__c = 'PREREP',
                cel_last_outreach_date__c = Date.today().AddDays(-31),
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '12345678',
                FirstName = 'TestMaster6',
                LastName = 'TestName6',
                cel_last_purchase_date__c = lastPurchaseDateVvic,
                cel_Last_Contact_Date__c = lastContactDate,
                cel_segmentation__c = 'VVIC',
                cel_last_outreach_date__c = Date.today().AddDays(-31),
                cel_local_customer__c = false,
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456789',
                FirstName = 'TestMaster7',
                LastName = 'TestName7',
                cel_last_purchase_date__c = lastPurchaseDateGoodGrade,
                cel_segmentation__c = 'FASHR',
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234567891',
                Type = 'CLI',
                FirstName = 'TestMaster8',
                LastName = 'TestName8',
                cel_last_purchase_date__c = lastPurchaseDateSecondVisit,
                cel_Last_Contact_Date__c = lastPurchaseDateSecondVisit,
                cel_last_outreach_date__c = Date.today().AddDays(-31),
                cel_segmentation__c = 'FASHC',
                cel_FLEN_Active__c = false,
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234567892',
                FirstName = 'TestMaster9',
                LastName = 'TestName9',
                cel_last_purchase_date__c = lastPurchaseDateSleepyAlert,
                cel_segmentation__c = 'FASHR',
                cel_optin_sms__c = true,
                PersonMobilePhone = '124',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '852369741',
                FirstName = 'TestMaster13',
                LastName = 'TestName13',
                cel_last_purchase_date__c = lastPurchaseDateVvic,
                cel_Last_Contact_Date__c = lastContactDate,
                cel_segmentation__c = 'ELITE',
                cel_last_outreach_date__c = Date.today().AddDays(-31),
                cel_local_customer__c = false,
                cel_optin_sms__c = true,
                PersonMobilePhone = '1596',
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1478963328',
                Type = 'CLI',
                FirstName = 'TestMasterCrusher',
                LastName = 'TestNameCrusher',
                cel_last_purchase_date__c = lastPurchaseDateSecondVisit,
                cel_Last_Contact_Date__c = lastPurchaseDateSecondVisit,
                cel_last_outreach_date__c = Date.today().AddDays(-31),
                cel_segmentation__c = 'CRUSHER',
                cel_FLEN_Active__c = false,
                cel_optin_sms__c = true,
                PersonMobilePhone = '147852',
                cel_customer_local_type__c = 'True'
            )
        };
        for (Integer i = 0; i < masters.size(); i++) {
            masters.get(i).OwnerId = u.Id;
            for (Integer j = 0; j < stores.size(); j++) {
                masters.get(i).cel_main_store__c = stores.get(i).Id;
            }
        }
        insert masters;
        Account storeCSC  = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Best Client To Reengage',
            name = 'storeDowngradeVVIC_CSC',
            cel_customer_local_type__c = 'True'
        );
        insert storeCSC;
       	Account anAccountCSC = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '1234567800',
            FirstName = 'TestMasterCSC',
            LastName = 'TestNameCSC',
            cel_last_purchase_date__c = lastPurchaseDateVvic,
            cel_Last_Contact_Date__c = lastContactDate,
            cel_segmentation__c = 'VVIC',
            cel_last_outreach_date__c = Date.today().AddDays(-31),
            cel_local_customer__c = false,
            cel_optin_sms__c = true,
            PersonMobilePhone = '124',
            cel_FLEN_Active__c = false,
            cel_main_store__c = storeCSC.id,
            OwnerId = userCSC.Id,
            cel_customer_local_type__c = 'True'
        );
        insert anAccountCSC;
        cel_Transaction__c t = new cel_Transaction__c(
            cel_AccountId__c = masters.get(6).id,
            cel_transaction_real_date__c = Date.today().addDays(-5),
            cel_transaction_type__c = 'RRN',
            cel_transaction_sid__c = '11'
        );
        insert t;
        cel_task_template__c TemplateKOR= new cel_task_template__c(cel_external_id__c='DA_KOR_CSC',cel_task_template__c='description template en KOR');
        insert TemplateKOR;
        List<cel_VOC_Feedback__c> VOCList = new List<cel_VOC_Feedback__c>();
        cel_VOC_Feedback__c VOCFeedBack1 = new cel_VOC_Feedback__c();
        VOCFeedBack1.cel_related_customer__c = masters.get(6).Id;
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
        VOCFeedBack1.cel_sale_associate__c = c.id;
        VOCFeedBack1.cel_answer_date__c = date.today();
        VOCFeedBack1.cel_source_invoice_sid__c = '11';
        VOCList.add(VOCFeedBack1);
        insert VOCList;
    }}
    @isTest
    static void testBatchTaskGenerator() {
        Test.startTest();
        CEL_BatchTaskGenerator batch = new CEL_BatchTaskGenerator();
        database.executeBatch(batch);
        Test.stopTest();
        List<Account> listeItems = [
            SELECT
                Id,
                Name,
                OwnerId,
                Owner.LanguageLocaleKey,
                cel_birthdate_day__c,
                cel_birthdate_month__c,
                cel_Last_Contact_Date__c,
                cel_main_store__r.cel_Seamless_Task_Typology__c,
                cel_segmentation__c,
                cel_last_purchase_date__c,
                cel_local_customer__c,
                cel_first_purchase_date__c,
                FirstName,
                cel_ext_account_id__c
            FROM Account
            WHERE
                FirstName IN (
                    'TestMaster1',
                    'TestMaster2',
                    'TestMaster3',
                    'TestMaster4',
                    'TestMaster5',
                    'TestMaster6',
                    'TestMaster7',
                    'TestMaster8',
                    'TestMaster9',
                    'TestMaster13',
                    'TestMasterCrusher'
                )
        ];

        List<Task> listeTasks = [SELECT Id, subject, accountId FROM Task WHERE accountId IN :listeItems];
        System.assertNotEquals(10, listeTasks.size());
        List<Task> TasksDA = [SELECT Id, subject,Description, accountId FROM Task WHERE cel_customer_task_type__c='DA'];
        List<Task> TasksSV = [SELECT Id, subject,Description, accountId FROM Task WHERE cel_customer_task_type__c='SVA'];
        List<Task> taskElite = [SELECT Id, subject,Description, accountId FROM Task WHERE Account.cel_segmentation__c = 'ELITE'];

        Task taskCrusher = [SELECT Id, subject,Description, accountId FROM Task WHERE  Account.cel_ext_account_id__c ='1478963328' LIMIT 1];

        String subject = Cel_Task_Bundle.taskTypes.get('DA').get('KOR').get('subject');
        String description = Cel_Task_Bundle.taskTypes.get('DA').get('KOR').get('description');
        String subject1 = Cel_Task_Bundle.taskTypes.get('SVA').get('KOR').get('subject');
        String description1 = Cel_Task_Bundle.taskTypes.get('SVA').get('KOR').get('description');
        System.assertEquals(TasksDA.get(0).subject,subject,'Both subject for downgradeAlertTask should be equals ');
        System.assertEquals(TasksDA.get(0).Description,description,'Both Descriptions  for downgradeAlertTask should be equals ');
        System.assertEquals(TasksSV.get(0).subject,subject1,'Both subject for secondVisitActivationTask should be equals ');
        System.assertEquals(TasksSV.get(0).Description,description1,'Both Descriptions  for secondVisitActivationTask should be equals ');
        Account accountCSC = [Select id ,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account where FirstName = 'TestMasterCSC'];
        Task taskCSC=[SELECT Id, AccountId,Subject,description,cel_task_template__r.cel_external_id__c FROM Task WHERE AccountId =: accountCSC.id];
        System.assertEquals('DA_KOR_CSC',taskCSC.cel_task_template__r.cel_external_id__c,'Task template should be filled');

        System.assertEquals(taskElite.size(),1,'There must be a DA task for Elite');

        System.assertEquals(taskElite.get(0).subject,subject,'Both subject for downgradeAlertTask should be equals ');
        System.assertEquals(taskElite.get(0).Description,description,'Both Descriptions  for downgradeAlertTask should be equals ');


        System.assertEquals(taskCrusher.subject,subject1,'Both subject task crusher for secondVisitActivationTask should be equals ');
        System.assertEquals(taskCrusher.Description,description1,'Both Descriptions task crusher  for secondVisitActivationTask should be equals ');

    }

    @isTest
    static void testBatch() {
        Test.startTest();
        CEL_BatchGoogGradeGenerator batch1 = new CEL_BatchGoogGradeGenerator();
        database.executeBatch(batch1);
        Test.stopTest();
        List<cel_Transaction__c> trans = [SELECT Id, cel_AccountId__c FROM cel_Transaction__c];
        List<Task> tasks = [SELECT Id, subject,Description, accountId, cel_transaction__c FROM Task WHERE cel_Customer_Task_Type__c = 'VOC-GG'];

        System.assertEquals(1, tasks.size());
        System.assertEquals(tasks.get(0).cel_transaction__c, trans.get(0).Id, 'cel_transaction__c Must Be equal to Transaction Id');
        String subject = Cel_Task_Bundle.taskTypes.get('VOC-GG').get('KOR').get('subject');
        String description = Cel_Task_Bundle.taskTypes.get('VOC-GG').get('KOR').get('description');
        System.assertEquals(tasks.get(0).subject,subject,'Both subjects should be equals for Good Grade Alert' );
        System.assertEquals(tasks.get(0).Description,description,'Both descriptions should be equals for Good Grade Alert' );
    }
    @isTest
    static void testBatchDowngradeAlertTasks() {
        Test.startTest();
        CEL_BatchDowngradeAlertTasks batch1 = new CEL_BatchDowngradeAlertTasks('cel_Downgrade_Alert_VIC');
        database.executeBatch(batch1);
        Test.stopTest();
        List<Task> tasks = [SELECT Id, subject, accountId, cel_transaction__c FROM Task];
        System.assertEquals(1, tasks.size());
    }
}