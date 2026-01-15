@isTest
public class CEL_BatchWelcomeGenerator_TEST {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @testSetup
    static void setup() {
        List <Account> accounts = new List<Account>();
        List <Contact> contacts = new List<Contact>();
        List <cel_Transaction__c> transactions = new List<cel_Transaction__c>();
        List <cel_Transaction_Line__c> transactionLines = new List<cel_Transaction_Line__c>();
        Date transactionDateWelcome = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('welcome_meta').cel_start_date__c));
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            User u = new User(
            	alias = 'testkor',
                email = 'test1234@celine.fr',
                cel_UserCube_ID__c = 'test02',
                   emailencodingkey = 'UTF-8',
                    lastname = 'Testing',
                    languagelocalekey = 'fr',
                    cel_user_employee_status__c = 'ATE',
                    cel_Retail_User_Spoken_Language__c = 'KOR',
                    cel_CEGID_Retail_User_Code__c = 'TEST',
                    localesidkey = 'fr_FR_EURO',
                    profileid = storeManager.Id,
                    country = 'France',
                    cel_Code_CGID_of_store__c = 'Test',
                    timezonesidkey = 'Europe/Paris',
                    username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                    CurrencyIsoCode = 'MOP'
                );
                insert u; 
                Contact c1 = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
                Contact c2 = new Contact(FirstName = 'Fname2', LastName = 'Lname2', cel_ext_sale_associate_code__c = 'TEST');
                contacts.add(c1);
                contacts.add(c2);
                insert contacts;
                Account accountStore = new Account(
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_Is_Seamless_Active__c = true,
                    cel_Seamless_Task_Typology__c = 'Thank You Note',
                    name = 'storetest'
                );
                insert accountStore;
                Account anAccountLocal1 = new Account(
                        RecordTypeId = CEL_Constants.peronAccountRtID,
                        cel_ext_account_id__c = '123456789',
                        FirstName = 'TestMaster1',
                        LastName = 'TestName1',
                        cel_segmentation__c = 'FASHC',
                        cel_optin_sms__c = true,
                        cel_FLEN_Active__c = false,
                        cel_is_eco_guest__c = false,
                        PersonMobilePhone = '05666',
                        OwnerId= u.id,
                        cel_main_store__c = accountStore.Id,
                        cel_customer_local_type__c = 'True'
                );
                Account anAccountLocal2 = new Account(
                        RecordTypeId = CEL_Constants.peronAccountRtID,
                        cel_ext_account_id__c = '1234565555',
                        FirstName = 'TestMaster2',
                        LastName = 'TestName2',
                        cel_segmentation__c = 'FASHC',
                        cel_optin_sms__c = true,
                        cel_FLEN_Active__c = false,
                        cel_is_eco_guest__c = false,
                        PersonMobilePhone = '056663',
                        OwnerId= u.id,
                        cel_main_store__c = accountStore.Id,
                        cel_customer_local_type__c = 'True'
                );
                Account anAccountTourist = new Account(
                        RecordTypeId = CEL_Constants.peronAccountRtID,
                        cel_ext_account_id__c = '123454444',
                        FirstName = 'TestMaster3',
                        LastName = 'TestName3',
                        cel_segmentation__c = 'FASHC',
                        cel_local_customer__c = false,
                        cel_optin_sms__c = true,
                        cel_FLEN_Active__c = false,
                        cel_is_eco_guest__c = false,
                        PersonMobilePhone = '056664',
                        OwnerId= u.id,
                        cel_main_store__c = accountStore.Id,
                        cel_customer_local_type__c = 'True'
                );
                Account anAccountLocal3 = new Account(
                        RecordTypeId = CEL_Constants.peronAccountRtID,
                        cel_ext_account_id__c = '123456788',
                        FirstName = 'TestMaster3',
                        LastName = 'TestName3',
                        cel_segmentation__c = 'FASHC',
                        cel_optin_sms__c = true,
                        cel_FLEN_Active__c = false,
                        cel_is_eco_guest__c = false,
                        PersonMobilePhone = '056668',
                        OwnerId= u.id,
                        cel_main_store__c = accountStore.Id,
                        cel_customer_local_type__c = 'True'
                );
                accounts.add(anAccountLocal1);
                accounts.add(anAccountLocal2);
                accounts.add(anAccountTourist);
                accounts.add(anAccountLocal3);
                insert accounts;
                cel_Transaction__c tr0 = new cel_Transaction__c(
                    cel_AccountId__c = anAccountLocal2.id,
                    cel_transaction_real_date__c = transactionDateWelcome,
                    cel_transaction_type__c = 'SAM'
                );
                insert tr0;
                cel_Transaction__c t1 = new cel_Transaction__c(
                    cel_AccountId__c = anAccountLocal1.id,
                    cel_transaction_real_date__c = transactionDateWelcome,
                    cel_transaction_type__c = 'SAM'
                );
                cel_Transaction__c t2 = new cel_Transaction__c(
                    cel_AccountId__c = anAccountLocal2.id,
                    cel_transaction_real_date__c = transactionDateWelcome,
                    cel_transaction_type__c = 'SAM'
                );
                cel_Transaction__c t3 = new cel_Transaction__c(
                    cel_AccountId__c = anAccountTourist.id,
                    cel_transaction_real_date__c = transactionDateWelcome,
                    cel_transaction_type__c = 'SAM'
                );
                cel_Transaction__c t4 = new cel_Transaction__c(
                    cel_AccountId__c = anAccountLocal3.id,
                    cel_transaction_real_date__c = transactionDateWelcome,
                    cel_transaction_type__c = 'SAM'
                );
                transactions.add(t1);
                transactions.add(t2);
                transactions.add(t3);
                transactions.add(t4);
                insert transactions;
                cel_Transaction_Line__c aTransactionLine1 = new cel_Transaction_Line__c(
                    Name = 'a trans line1',
                    cel_transaction__c = t1.id,
                    cel_net_value_local_tax_inc_eur__c = 600,
                    cel_sale_associate__c = c2.Id
                );
                cel_Transaction_Line__c aTransactionLine2 = new cel_Transaction_Line__c(
                    Name = 'a trans line2',
                    cel_transaction__c = t2.id,
                    cel_net_value_local_tax_inc_eur__c = 2200,
                    cel_sale_associate__c = c2.Id
                );
                cel_Transaction_Line__c aTransactionLine3 = new cel_Transaction_Line__c(
                    Name = 'a trans line3',
                    cel_transaction__c = t3.id,
                    cel_net_value_local_tax_inc_eur__c = 2200,
                    cel_sale_associate__c = c2.Id
                );
                cel_Transaction_Line__c aTransactionLine4 = new cel_Transaction_Line__c(
                    Name = 'a trans line4',
                    cel_transaction__c = t4.id,
                    cel_net_value_local_tax_inc_eur__c = 600,
                    cel_sale_associate__c = c1.Id
                );
                transactionLines.add(aTransactionLine1);
                transactionLines.add(aTransactionLine2);
                transactionLines.add(aTransactionLine3);
                transactionLines.add(aTransactionLine4);
                insert transactionLines;
                cel_task_template__c TemplateKOR= new cel_task_template__c(cel_external_id__c='WE_KOR_RETAIL',cel_task_template__c='description teplate en KOR');
                insert TemplateKOR;
                cel_task_template__c TemplateKOR1= new cel_task_template__c(cel_external_id__c='WE_KOR_CSC',cel_task_template__c='description teplate en KOR');
                insert TemplateKOR1;
        }
    }

    @isTest
    static void testThankYouTasksCreation() {
        Test.startTest();
        database.executeBatch(new CEL_BatchWelcomeGenerator());
        Test.stopTest();
        List <Task> tasks = [SELECT Id from Task WHERE cel_Customer_Task_Type__c = 'WE'];
        System.assertEquals(3, tasks.size(), '3 Thank you tasks should be created !!!');
    }
}