@istest
public class CEL_BatchReservationGenerator_Test {


    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
        Date firstPurchaseDateWelcome = Date.today().addDays(-5);
        List <Contact> contacts= new  List <Contact>();
        List <User> Users= new  List <User>();
        List <Account> Accounts= new  List <Account>();
        List <cel_task_template__c> TaskTemplate= new List <cel_task_template__c>();
        List <cel_Transaction__c> Transactions= new List <cel_Transaction__c>();
        List <cel_Transaction_Line__c> TransactionLines= new List <cel_Transaction_Line__c>();

        Contact ct = new contact (Firstname = 'Test' , Lastname = 'test');
        Contact ct1 = new contact (Firstname = 'Test' , Lastname = 'contact');
        contacts.add(ct);
        contacts.add(ct1);
        insert contacts;
        Profile storeManager = [select id, name from profile where name = 'store Manager' limit 1] ;

        User u = new User(alias = 'test123', email='test1234@celine.fr', cel_UserCube_ID__c = 'test2',
                          emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='fr',cel_Retail_User_Spoken_Language__c = 'KOR',
                          localesidkey='fr_FR_EURO', profileid = storeManager.Id, country='France',cel_Code_CGID_of_store__c='Test',
                          timezonesidkey='Europe/Paris', username=Cel_DataFactoryForTests.getTestUniqueUserName() , cel_Main_SA_Contact__c = ct.id );
        User u1 = new User(alias = 'test', email='testYUE@celine.fr', cel_UserCube_ID__c = 'testYUE',
                           emailencodingkey='UTF-8', lastname='TestingYUE', languagelocalekey='fr',cel_Retail_User_Spoken_Language__c = 'YUE',
                           localesidkey='fr_FR_EURO', profileid = storeManager.Id, country='France',cel_Code_CGID_of_store__c='TestYUE',
                           timezonesidkey='Europe/Paris', username=Cel_DataFactoryForTests.getTestUniqueUserName() , cel_Main_SA_Contact__c = ct1.id );
        Users.add(u) ;
        Users.add(u1) ;
        insert Users ;
        Account s = new Account (RecordTypeId = CEL_Constants.storeRtID, cel_Is_Seamless_Active__c = true, cel_Seamless_Task_Typology__c = 'RESERVATION REMINDER', name ='Reservation');
        insert s;
        Account c = new Account(RecordTypeId = CEL_Constants.peronAccountRtID, cel_ext_account_id__c = '123', FirstName = 'TestMaster', LastName = 'TestName',
                        cel_first_purchase_date__c =firstPurchaseDateWelcome,cel_segmentation__c='FASHC',
                        cel_customer_local_type__c = 'True', cel_do_not_email__c  = true ,cel_email_validity__c = true, cel_FLEN_Active__c = false, cel_main_store__c = s.id,ownerId=u.id);
         Account c1 = new Account(RecordTypeId = CEL_Constants.peronAccountRtID, cel_ext_account_id__c = 'YUE00', FirstName = 'TestMaster', LastName = 'TestYUE',
                        cel_first_purchase_date__c =firstPurchaseDateWelcome,cel_segmentation__c='FASHC',
                        cel_customer_local_type__c = 'True', cel_do_not_email__c  = true ,cel_email_validity__c = true, cel_FLEN_Active__c = false, cel_main_store__c = s.id,ownerId=u1.id);
                
        Accounts.add(c);
        Accounts.add(c1);
        insert Accounts;
        cel_Transaction__c t = new cel_Transaction__c (cel_AccountId__c = c.id, cel_transaction_real_date__c = datetime.now().addhours(-24), cel_transaction_type__c = 'RRN' ) ;
        cel_Transaction__c t1 = new cel_Transaction__c (cel_AccountId__c = c1.id, cel_transaction_real_date__c = datetime.now().addhours(-24), cel_transaction_type__c = 'RRN' ) ;
        Transactions.add(t);
        Transactions.add(t1);
        insert Transactions;
        cel_Transaction_Line__c tl1 =  new cel_Transaction_Line__c (Name = 'Test3',cel_transaction__c = t.id , cel_net_value_local_tax_inc_eur__c = 9, cel_sale_associate__c= ct.id);
        cel_Transaction_Line__c tl2 =  new cel_Transaction_Line__c (Name = 'Test3',cel_transaction__c = t1.id , cel_net_value_local_tax_inc_eur__c = 9, cel_sale_associate__c= ct1.id);
        TransactionLines.add(tl1);
        TransactionLines.add(tl2);
        insert TransactionLines;
        cel_task_template__c TemplateKOR= new cel_task_template__c(cel_external_id__c='RE_KOR_RETAIL',cel_task_template__c='description teplate en KOR');
        cel_task_template__c TemplateENG= new cel_task_template__c(cel_external_id__c='RE_ENG_RETAIL',cel_task_template__c='description teplate en ENG');
        TaskTemplate.add(TemplateKOR);
        TaskTemplate.add(TemplateENG);
        insert TaskTemplate;
    }}

    @isTest
    static void testBatch() {
        Test.startTest();
        CEL_BatchReservationGenerator batch = new CEL_BatchReservationGenerator();
        database.executeBatch(batch);
        Test.stopTest();
        List<Task> createdTasks = [Select id,cel_transaction__c, subject,whatId from task where cel_Customer_Task_Type__c = 'RE'  ];
        Task TaskKOR = [Select id,cel_transaction__c, subject,cel_task_template__r.cel_external_id__c,whatId from task where cel_owner_cel_Spoken_Languague__c='KOR' Limit 1];
        Task TaskYUE  = [Select id,cel_transaction__c, subject,cel_task_template__r.cel_external_id__c,whatId from task where cel_owner_cel_Spoken_Languague__c='YUE' Limit 1];

        System.assertEquals(createdTasks.size(), 2, '2 Task need to be created!');
        String subject = Cel_Task_Bundle.taskTypes.get('RE').get('KOR').get('subject');
        System.assertEquals(TaskKOR.subject,subject,'Both Subjects should be equals for perfume Reservation Task');
        System.assertEquals(TaskKOR.cel_task_template__r.cel_external_id__c	,'RE_KOR_RETAIL','Task template should be filled');
        System.assertEquals(TaskYUE.cel_task_template__r.cel_external_id__c	,'RE_ENG_RETAIL','Task template should be filled');
        cel_Transaction__c tr = [Select id  from cel_Transaction__c where cel_AccountId__c =: TaskKOR.whatId limit 1 ];
        System.assertEquals(TaskKOR.cel_transaction__c, tr.id,'Transaction id is different from task\'s transaction ID');
    }
}