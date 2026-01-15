@isTest
public class CEL_BatchPerfumeRefillGeneratorTest {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
        Date firstPurchaseDateWelcome = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('parfum_refill_meta').cel_start_date__c));
        Contact ct = new contact (Firstname = 'Test' , Lastname = 'test');
        insert ct;

        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];

        User u = new User(alias = 'test123', email='test1234@celine.fr', cel_UserCube_ID__c = 'test5',
                          emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='fr',cel_Retail_User_Spoken_Language__c = 'KOR',
                          localesidkey='fr_FR_EURO', profileid = storeManager.Id, country='France',cel_Code_CGID_of_store__c='Test',
                          timezonesidkey='Europe/Paris', username=Cel_DataFactoryForTests.getTestUniqueUserName() , cel_Main_SA_Contact__c = ct.id );
        insert u ;
        Account s = new Account (RecordTypeId = CEL_Constants.storeRtID, cel_Is_Seamless_Active__c = true, cel_Seamless_Task_Typology__c = 'PERFUME REPURCHASE',
                                 Cel_customer_product_categories__c = 'PER' , name ='Perfume Refill');
        insert s;
        Account c = new Account(RecordTypeId = CEL_Constants.peronAccountRtID, cel_ext_account_id__c = '123', FirstName = 'TestMaster', LastName = 'TestName',
                        cel_first_purchase_date__c =firstPurchaseDateWelcome,cel_segmentation__c = 'FASHR',Cel_customer_product_categories__c = 'PER',
                        cel_do_not_email__c  = true ,cel_email_validity__c = true, cel_FLEN_Active__c = false,cel_main_store__c = s.id,ownerId=u.id,cel_customer_local_type__c = 'True'
                               );
        insert c ;

        product2 p = new product2 (name = 'test' , cel_type_name__c ='test' , cel_macro_activity__c = 'Perfume' , cel_macro_sub_activity__c= '1 Perfumes');
        insert p;

        cel_Transaction__c t = new cel_Transaction__c(
            cel_AccountId__c = c.id,
            cel_transaction_real_date__c = Date.today()
                .addDays(-Integer.valueOf(taskMetadataMap.get('parfum_refill_meta').cel_start_date__c)),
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
        }
    }

    @isTest
    static void testBatch() {
        Test.startTest();
        CEL_BatchPerfumeRefillGenerator batch = new CEL_BatchPerfumeRefillGenerator();
        database.executeBatch(batch);
        Test.stopTest();
        List<Task> createdTasks = [Select id,cel_transaction__c, subject,whatId,cel_duration__c, cel_priority__c from task where cel_Customer_Task_Type__c = 'PRF'  ];
        System.assertEquals(createdTasks.size(), 1, '1 Task need to be created!');
        String subject = Cel_Task_Bundle.taskTypes.get('PRF').get('KOR').get('subject');
        System.assertEquals(createdTasks.get(0).subject,subject,'Both Subjects should be equals for perfume repurchase Task');
        System.assertEquals(15, createdTasks.get(0).cel_duration__c, 'Durations should be equals !!!');
        System.assertEquals(16, createdTasks.get(0).cel_priority__c, 'Priorities should be equals !!!');
        cel_Transaction__c tr = [Select id  from cel_Transaction__c where cel_AccountId__c =: createdTasks.get(0).whatId limit 1 ];
        System.assertEquals(createdTasks.get(0).cel_transaction__c, tr.id,'Transaction id is different from task\'s transaction ID');
    }

    @isTest
    static void testIntermediateTransaction() {
        Account c = [SELECT Id FROM Account WHERE cel_ext_account_id__c = '123' AND FirstName = 'TestMaster' AND LastName = 'TestName' LIMIT 1];
        Contact ct = [SELECT Id FROM Contact WHERE FirstName ='Test' AND LastName ='test' LIMIT 1];
        Product2 p = [SELECT Id FROM Product2 WHERE name = 'test' AND cel_type_name__c ='test' LIMIT 1];
        cel_Transaction__c t = new cel_Transaction__c(
            cel_AccountId__c = c.id,
            cel_transaction_real_date__c = Date.today(),
            cel_transaction_type__c = 'RRN'
        );
        insert t;
        cel_Transaction_Line__c tl1 = new cel_Transaction_Line__c(
            Name = 'Test4',
            cel_transaction__c = t.id,
            cel_net_value_local_tax_inc_eur__c = 9,
            cel_sale_associate__c = ct.id,
            cel_Product2Id__c = p.id
        );
        insert tl1;
        Test.startTest();
        database.executeBatch(new CEL_BatchPerfumeRefillGenerator());
        Test.stopTest();
        List<Task> createdTasks = [SELECT id, cel_transaction__c, subject, whatId FROM task WHERE cel_Customer_Task_Type__c = 'PRF'];
        System.assertEquals(createdTasks.size(), 0, 'No task should be created !!!');
    }
}