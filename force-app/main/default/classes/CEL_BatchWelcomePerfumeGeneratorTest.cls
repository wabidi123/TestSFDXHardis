@istest
public class CEL_BatchWelcomePerfumeGeneratorTest {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
       System.runAs(owner) {
        Date firstPurchaseDateWelcome = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('welcome_parfum_meta').cel_start_date__c));

        Account s = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Welcome for perfume client',
            Cel_customer_product_categories__c = 'PER',
            name = 'WeclomePerfume'
        );
        insert s;

        Contact ct = new contact(Firstname = 'Test', Lastname = 'test');
        insert ct;

        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];

        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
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
            cel_user_employee_status__c = 'ATE',
            username = 'test2137@celine.fr',
            cel_Main_SA_Contact__c = ct.id,
            IsActive = true
        );
        insert u;
        User u1 = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'testkor',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Testkor',
            timezonesidkey = 'Europe/Paris',
            cel_user_employee_status__c = 'ATE',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = ct.id,
            IsActive = true
        );
        insert u1;

        List<Account> masters = new List<Account>();

        Account c = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '123',
            FirstName = 'TestMaster',
            LastName = 'TestName',
            cel_first_purchase_date__c = firstPurchaseDateWelcome,
            cel_segmentation__c = 'FASHC',
            Cel_customer_product_categories__c = 'PER',
            cel_customer_local_type__c = 'True',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            cel_main_store__c = s.id,
            OwnerId = u1.Id
        );
        masters.add(c);

        Account c1 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '1234',
            FirstName = 'TestMaster1',
            LastName = 'TestName1',
            cel_first_purchase_date__c = firstPurchaseDateWelcome,
            cel_segmentation__c = 'FASHC',
            Cel_customer_product_categories__c = 'PER',
            cel_customer_local_type__c = 'True',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            cel_main_store__c = s.id,
            OwnerId = u.Id
        );
        masters.add(c1);
        Account c2 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '1235',
            FirstName = 'TestMaster2',
            LastName = 'TestName2',
            cel_first_purchase_date__c = firstPurchaseDateWelcome,
            cel_segmentation__c = 'FASHC',
            Cel_customer_product_categories__c = 'PER',
            cel_customer_local_type__c = 'True',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            cel_main_store__c = s.id,
            OwnerId = u.Id,
            cel_privacy_policy_consent__c = 'Y'
        );
        masters.add(c2);
        Account c3 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '1236',
            FirstName = 'TestMaster3',
            LastName = 'TestName3',
            cel_first_purchase_date__c = firstPurchaseDateWelcome,
            cel_segmentation__c = 'FASHC',
            Cel_customer_product_categories__c = 'PER',
            cel_customer_local_type__c = 'True',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            cel_main_store__c = s.id,
            OwnerId = u.Id,
            cel_privacy_policy_consent__c = 'N',
            cel_cross_border_data_transfer_consent__c = 'Y'
        );
        masters.add(c3);

        insert masters;

        product2 p = new product2(name = 'test', cel_type_name__c = 'Sample', cel_macro_activity__c = 'Perfume');
        insert p;

        cel_Transaction__c t = new cel_Transaction__c(
            cel_AccountId__c = c.id,
            cel_transaction_real_date__c = firstPurchaseDateWelcome,
            cel_transaction_type__c = 'RRN'
        );
        insert t;

        cel_Transaction_Line__c tl1 = new cel_Transaction_Line__c(
            Name = 'Test3',
            cel_transaction__c = t.id,
            cel_net_value_local_tax_inc_eur__c = 9,
            cel_sale_associate__c = ct.id,
            cel_Product2Id__c = p.id
        );
        insert tl1;
    }}

    @isTest
    static void testBatch() {
        Test.startTest();
        CEL_BatchWelcomePerfumeGenerator batch = new CEL_BatchWelcomePerfumeGenerator();
        database.executeBatch(batch);
        Test.stopTest();
        List<Task> tasks = [SELECT Id, AccountId, Subject FROM Task WHERE cel_Customer_Task_Type__c = 'WP'];
        System.assertEquals(3, tasks.size());
        System.assertEquals('Welcome for perfume client', tasks.get(1).Subject);
        String subject1 = Cel_Task_Bundle.taskTypes.get('WP').get('KOR').get('subject');
       System.assertEquals( tasks.get(0).Subject,subject1,'Both descriptions should be equals gor welcomeperfume Tasks');
    }

    @isTest
    static void testBatchTransaction() {
        Test.startTest();
        CEL_BatchWelcomePerfumeGenerator batch1 = new CEL_BatchWelcomePerfumeGenerator();
        database.executeBatch(batch1);
        Test.stopTest();

        List<Task> tasks = [
            SELECT Id, subject, accountId, cel_transaction__c
            FROM Task
            WHERE cel_Customer_Task_Type__c = 'WP' AND cel_transaction__c != NULL
        ];
        List<cel_Transaction__c> trans = [SELECT Id, cel_AccountId__c FROM cel_Transaction__c];
        System.assertEquals(1, tasks.size());
        System.assertEquals(tasks.get(0).cel_transaction__c, trans.get(0).Id, 'cel_transaction__c Must Be equal to Transaction Id');
    }
}