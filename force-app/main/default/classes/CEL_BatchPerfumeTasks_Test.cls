@istest
public class CEL_BatchPerfumeTasks_Test {

      @testSetup
    static void setup() {

        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Date firstPurchaseDateWelcome = Date.today().addDays(-5);
            List<Account> Accounts = new List<Account>();
            List <Contact> contacts= new  List <Contact>();
            List <User> Users= new  List <User>();
            List <cel_Transaction__c> Transactions = new List<cel_transaction__c>();
            List <cel_Transaction_Line__c> TransactionLines = new List<cel_Transaction_Line__c>();
            Profile storeManager = [select id, name from profile where name = 'store Manager' limit 1] ;

            Contact ct = new contact (Firstname = 'Test' , Lastname = 'test');
            Contact ct1 = new contact (Firstname = 'Test' , Lastname = 'contact');
            contacts.add(ct);
            contacts.add(ct1);
            insert contacts;
            User u = new User(alias = 'test123', email='test1234@celine.fr', cel_UserCube_ID__c = 'test2',
                            emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='fr',cel_Retail_User_Spoken_Language__c = 'ENG',
                            localesidkey='fr_FR_EURO', profileid = storeManager.Id, country='France',cel_Code_CGID_of_store__c='Test',
                            timezonesidkey='Europe/Paris', username=Cel_DataFactoryForTests.getTestUniqueUserName() , cel_Main_SA_Contact__c = ct.id,
                            isActive = true, cel_user_employee_status__c = 'ATE' );
            User u1 = new User(alias = 'test', email='testARA@celine.fr', cel_UserCube_ID__c = 'testARA',
                               emailencodingkey='UTF-8', lastname='TestingARA', languagelocalekey='fr',cel_Retail_User_Spoken_Language__c = 'ARA',
                               localesidkey='fr_FR_EURO', profileid = storeManager.Id, country='France',cel_Code_CGID_of_store__c='TestARA',
                               timezonesidkey='Europe/Paris', username=Cel_DataFactoryForTests.getTestUniqueUserName() , cel_Main_SA_Contact__c = ct1.id,
                               isActive = true, cel_user_employee_status__c = 'ATE' );
            Users.add(u) ;
            Users.add(u1) ;
            insert Users ;
            Account s = new Account (RecordTypeId = CEL_Constants.storeRtID, cel_Is_Seamless_Active__c = true, cel_Seamless_Task_Typology__c = 'Perfume conversion', name ='Perfume');
            insert s;
            Account c = new Account(RecordTypeId = CEL_Constants.peronAccountRtID, cel_ext_account_id__c = '123', FirstName = 'TestMaster', LastName = 'TestName',
                            cel_first_purchase_date__c =firstPurchaseDateWelcome,cel_segmentation__c='FASHC',
                            cel_do_not_email__c  = true ,cel_email_validity__c = true, cel_FLEN_Active__c = false,cel_main_store__c = s.id, ownerId = u.Id,cel_customer_local_type__c = 'True');

            Account acc = new Account(RecordTypeId = CEL_Constants.peronAccountRtID, cel_ext_account_id__c = 'DIG01876560', FirstName = 'Test', LastName = 'TestSEG',
                            cel_first_purchase_date__c =firstPurchaseDateWelcome,cel_segmentation__c='PR',
                            cel_do_not_email__c  = true ,cel_email_validity__c = true, cel_FLEN_Active__c = false,cel_id_check__c =  false,
                            cel_is_eco_guest__c = false,cel_main_store__c = s.id,cel_customer_local_type__c = 'True');
            Account c1 = new Account(RecordTypeId = CEL_Constants.peronAccountRtID, cel_ext_account_id__c = 'DIG0187', FirstName = 'Test', LastName = 'TestARA',
                            cel_first_purchase_date__c =firstPurchaseDateWelcome,cel_segmentation__c='FASHC',
                            cel_do_not_email__c  = true ,cel_email_validity__c = true, cel_FLEN_Active__c = false,cel_id_check__c =  false,
                            cel_is_eco_guest__c = false,cel_main_store__c = s.id,ownerId=u1.id,cel_customer_local_type__c = 'True');
      
 
            Accounts.add(c);
            Accounts.add(acc);
            Accounts.add(c1);
            insert Accounts ;

            product2 p = new product2 (name = 'test' , cel_type_name__c ='Sample' , cel_macro_activity__c = 'Perfume');
            insert p;

            cel_Transaction__c t = new cel_Transaction__c (cel_AccountId__c = c.id, cel_transaction_real_date__c = Date.today().addDays(-5), cel_transaction_type__c = 'RRN' ) ;
            cel_Transaction__c t1 = new cel_Transaction__c (cel_AccountId__c = acc.id, cel_transaction_real_date__c = Date.today().addDays(-5), cel_transaction_type__c = 'RRN' ) ;
            cel_Transaction__c t2 = new cel_Transaction__c (cel_AccountId__c = c1.id, cel_transaction_real_date__c = Date.today().addDays(-5), cel_transaction_type__c = 'RRN' ) ;

            Transactions.add(t);
            Transactions.add(t1);
            Transactions.add(t2);
            insert Transactions;
            cel_Transaction_Line__c tl1 =  new cel_Transaction_Line__c (Name = 'Test3',cel_transaction__c = t.id , cel_net_value_local_tax_inc_eur__c = 9, cel_sale_associate__c= ct.id,
                                                                    cel_Product2Id__c = p.id);
            cel_Transaction_Line__c tl2 =  new cel_Transaction_Line__c (Name = 'Test',cel_transaction__c = t1.id , cel_net_value_local_tax_inc_eur__c = 9, cel_sale_associate__c= ct.id,cel_Product2Id__c = p.id);
            cel_Transaction_Line__c tl3 =  new cel_Transaction_Line__c (Name = 'Test2',cel_transaction__c = t2.id , cel_net_value_local_tax_inc_eur__c = 9, cel_sale_associate__c= ct1.id,cel_Product2Id__c = p.id);
        
            TransactionLines.add(tl1);
            TransactionLines.add(tl2);
            TransactionLines.add(tl3);
            insert TransactionLines ;
            cel_task_template__c TemplateENG= new cel_task_template__c(cel_external_id__c='PC_ENG_RETAIL',cel_task_template__c='description template en ENG');
            insert TemplateENG;
        }
    }

    @isTest
    static void testBatch() {
        Map <String , user > mapContactUser = CEL_UserMgr.getMapContactsUsers();
        List<cel_Transaction_Line__c> trLines = [Select id,cel_sale_associate__c from cel_Transaction_Line__c limit 1];
        String SalesAssociateContactId ;
        SalesAssociateContactId = trLines.get(0).cel_sale_associate__c ;
        String subject = Cel_Task_Bundle.taskTypes.get('PC').get(mapContactUser.get(SalesAssociateContactId).cel_Retail_User_Spoken_Language__c).get('subject');
        String description = Cel_Task_Bundle.taskTypes.get('PC').get(mapContactUser.get(SalesAssociateContactId).cel_Retail_User_Spoken_Language__c).get('description');
        Test.startTest();
        CEL_BatchPerfumeGenerator batch = new CEL_BatchPerfumeGenerator();
        database.executeBatch(batch);
        Test.stopTest();
        List<Task> createdTasks = [Select id,cel_transaction__c, description, subject,whatId from task where cel_Customer_Task_Type__c = 'PC'  ];
        System.assertEquals(createdTasks.size(), 2, '2 Task need to be created!');
        Task TaskENG = [Select id,cel_transaction__c,description, subject,cel_task_template__r.cel_external_id__c,whatId from task where cel_owner_cel_Spoken_Languague__c='ENG' Limit 1];
        Task TaskARA  = [Select id,cel_transaction__c, subject,cel_task_template__r.cel_external_id__c,whatId from task where cel_owner_cel_Spoken_Languague__c='ARA' Limit 1];

        System.assertEquals(TaskENG.subject, subject, 'subject has a bad value');
        System.assertEquals(TaskENG.description, description, 'description has a bad value');
        System.assertEquals(TaskENG.cel_task_template__r.cel_external_id__c	,'PC_ENG_RETAIL','Task template should be filled');
        System.assertEquals(TaskARA.cel_task_template__r.cel_external_id__c	,'PC_ENG_RETAIL','Task template should be filled');
        cel_Transaction__c tr = [Select id  from cel_Transaction__c where cel_AccountId__c =: TaskENG.whatId limit 1 ];
        System.assertEquals(TaskENG.cel_transaction__c, tr.id,'Transaction id is different from task\'s transaction ID');
    }

}