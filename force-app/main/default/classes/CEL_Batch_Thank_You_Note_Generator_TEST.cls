@isTest
public with sharing class CEL_Batch_Thank_You_Note_Generator_TEST {
    public static cel_email_task__mdt meta = Cel_Task_Bundle.taskMetadataMap.get('thank_you_note_csc_meta');
    public static Date startDate = Date.today().addDays(-Integer.valueOf(meta.cel_start_date__c));

    @testSetup
    static void setup() {
        List<Account> accounts = new List<Account>();
        List<User> users = new List<User>();
        List<Contact> contacts = new List<Contact>();
        List<cel_transaction__c> transactions = new List<cel_transaction__c>();
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Profile profileCSC = [SELECT id, name FROM profile WHERE name = 'CSC' LIMIT 1];
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
            Contact aContact2 = new Contact(FirstName = 'Fname2', LastName = 'Lname2');
            contacts.add(aContact);

            contacts.add(aContact2);
            insert contacts;
            Account accountStore = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'THANK YOU NOTE CSC',
                cel_store_code_Y2__c = 'FRC01',
                name = 'storetest'
            );
            insert accountStore;
            User u = new User(
                alias = 'test123',
                email = 'test12345@celine.fr',
                cel_UserCube_ID__c = 'test25',
                emailencodingkey = 'UTF-8',
                profileid = profileCSC.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test124',
                cel_CEGID_Retail_User_Code__c = 'USER9.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact.id
            );
            User u2 = new User(
                alias = 'test124',
                email = 'test12344@celine.fr',
                cel_UserCube_ID__c = 'test26',
                emailencodingkey = 'UTF-8',
                profileid = storeManager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test123',
                cel_CEGID_Retail_User_Code__c = 'USER8.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact2.id
            );
            users.add(u);
            users.add(u2);
            insert users;

            Account customer1 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'TYN001',
                FirstName = 'Test1',
                LastName = 'Test1',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                OwnerId = u.Id,
                cel_main_store__c = accountStore.Id
            );
            Account customer2 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'TYN002',
                FirstName = 'Test2',
                LastName = 'Test2',
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                OwnerId = u.Id,
                cel_first_purchase_date__c = startDate
            );
            Account customer3 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'TYN003',
                FirstName = 'Test3',
                LastName = 'Test3',
                cel_do_not_email__c = false,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                OwnerId = u2.Id,
                cel_first_purchase_date__c = startDate
            );
            Account customer4 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'TYN004',
                FirstName = 'Test4',
                LastName = 'Test4',
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                OwnerId = u.Id,
                cel_first_purchase_date__c = Date.today().addDays(-5)
            );
            Account customer5 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'TYN005',
                FirstName = 'Test1',
                LastName = 'Test1',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                OwnerId = u.Id,
                cel_main_store__c = accountStore.Id
            );
            accounts.add(customer1);
            accounts.add(customer2);
            accounts.add(customer3);
            accounts.add(customer4);
            accounts.add(customer5);
            insert accounts;

            cel_Transaction__c t1 = new cel_Transaction__c(
                cel_AccountId__c = customer1.id,
                cel_transaction_real_date__c = startDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            cel_Transaction__c t2 = new cel_Transaction__c(
                cel_AccountId__c = customer2.id,
                cel_transaction_real_date__c = startDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = false
            );
            cel_Transaction__c t3 = new cel_Transaction__c(
                cel_AccountId__c = customer3.id,
                cel_transaction_real_date__c = startDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            cel_Transaction__c t4 = new cel_Transaction__c(
                cel_AccountId__c = customer4.id,
                cel_transaction_real_date__c = Date.today().addDays(-5),
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            cel_Transaction__c t5 = new cel_Transaction__c(
                cel_AccountId__c = customer5.id,
                cel_transaction_real_date__c = startDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            transactions.add(t1);
            transactions.add(t2);
            transactions.add(t3);
            transactions.add(t4);
            transactions.add(t5);
            insert transactions;
            product2 prod1 = new product2(
                Name = 'prod1',
                cel_activity_code__c = '3',
                cel_activity_name__c = 'Shoes',
                cel_sub_activity_code__c = '4C'
            );
            insert prod1;
            cel_Transaction_Line__c aTransactionLine1 = new cel_Transaction_Line__c(
                Name = 'TL1',
                cel_transaction__c = t1.id,
                cel_Product2Id__c = prod1.id,
                cel_net_value_local_tax_inc_eur__c = 100
            );
            insert aTransactionLine1;
            cel_Transaction_Line__c aTransactionLine2 = new cel_Transaction_Line__c(
                Name = 'TL2',
                cel_transaction__c = t5.id,
                cel_Product2Id__c = prod1.id,
                cel_net_value_local_tax_inc_eur__c = -100
            );
            insert aTransactionLine2;
            cel_task_template__c TemplateENG = new cel_task_template__c(
                cel_external_id__c = 'TYN_ENG_CSC',
                cel_task_template__c = 'description teplate en ENG'
            );
            insert TemplateENG;
        }
    }
    @isTest
    static void testBatch() {
        Test.startTest();
        database.executeBatch(new CEL_Batch_Thank_You_Note_Generator());
        Test.stopTest();
        cel_task_template__c myTemplate = [SELECT id, cel_external_id__c FROM cel_task_template__c WHERE cel_external_id__c = 'TYN_ENG_CSC' LIMIT 1];
        List<Task> tasks = [
            SELECT
                Id,
                cel_Customer_Task_Type__c,
                cel_duration__c,
                Subject,
                cel_priority__c,
                Description,
                cel_task_template__c,
                cel_task_template__r.cel_external_id__c,
                ActivityDate,
                cel_end_date__c
            FROM Task
            WHERE cel_Customer_Task_Type__c = 'TYN'
        ];
        System.assertEquals(1, tasks.size(), '1 thank you note tasks must be generated !');
        Task aTask = tasks.get(0);
        System.assertEquals(15, aTask.cel_duration__c, 'Task duration must be 15 !');
        System.assertEquals(13, aTask.cel_priority__c, 'Task priority must be 13 !');
        System.assertEquals(startDate.addDays(Integer.valueOf(meta.cel_due_date__c)), aTask.ActivityDate, 'Task Due date must be in the next 8 days !');
        System.assertEquals(
            startDate.addDays(Integer.valueOf(meta.cel_end_date__c)),
            aTask.cel_end_date__c,
            'Task end date must be in the next 12 days !'
        );
        System.assertEquals(myTemplate.cel_external_id__c, aTask.cel_task_template__r.cel_external_id__c, 'Task template must be the same !');
        System.assertEquals(meta.cel_task__c, aTask.Subject, 'Task subject must be THANK YOU NOTE !');
        System.assertEquals(meta.cel_description__c, aTask.Description, 'Task description must be the same !');
    }
}