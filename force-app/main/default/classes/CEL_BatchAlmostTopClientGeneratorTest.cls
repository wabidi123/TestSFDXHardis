@isTest
public class CEL_BatchAlmostTopClientGeneratorTest {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    public static Date aDate = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('almost_top_client_meta').cel_start_date__c));
    @testSetup
    static void setup() {
        List <Account> accounts = new List<Account>();
        List<cel_transaction__c> transactions = new List<cel_transaction__c>();
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            Account accountStore = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'ALMOST TOP CLIENT',
                name = 'storetest'
            );
            insert accountStore;
            Account customer1 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'UPG001',
                FirstName = 'TestMaster1',
                LastName = 'TestName1',
                cel_segmentation__c = 'FASHC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_last_purchase_date__c = aDate,
                cel_total_sales_12_months__c = 26000,
                cel_main_store__c = accountStore.Id
            );
            Account customer2 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'UPG002',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_segmentation__c = 'FASHC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_last_purchase_date__c = aDate,
                cel_total_sales_12_months__c = 1200,
                cel_main_store__c = accountStore.Id
            );
            Account customer3 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'UPG003',
                FirstName = 'TestMaster3',
                LastName = 'TestName3',
                cel_segmentation__c = 'VIC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_last_purchase_date__c = aDate,
                cel_total_sales_12_months__c = 50000,
                cel_main_store__c = accountStore.Id
            );
            Account customer4 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'UPG004',
                FirstName = 'TestMaster4',
                LastName = 'TestName4',
                cel_segmentation__c = 'VIC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_last_purchase_date__c = aDate,
                cel_total_sales_12_months__c = 30000,
                cel_main_store__c = accountStore.Id
            );
            Account customer5 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'UPG005',
                FirstName = 'TestMaster5',
                LastName = 'TestName5',
                cel_segmentation__c = 'VIC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_last_purchase_date__c = aDate,
                cel_total_sales_12_months__c = 52000,
                cel_main_store__c = accountStore.Id
            );
            Account customer6 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'UPG006',
                FirstName = 'TestMaster6',
                LastName = 'TestName6',
                cel_segmentation__c = 'FASHR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_last_purchase_date__c = aDate,
                cel_total_sales_12_months__c = 52000,
                cel_main_store__c = accountStore.Id
            );
            accounts.add(customer1);
            accounts.add(customer2);
            accounts.add(customer3);
            accounts.add(customer4);
            accounts.add(customer5);
            accounts.add(customer6);
            insert accounts;
            cel_Transaction__c t1 = new cel_Transaction__c(
                cel_AccountId__c = customer1.id,
                cel_transaction_real_date__c = aDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            cel_Transaction__c t2 = new cel_Transaction__c(
                cel_AccountId__c = customer2.id,
                cel_transaction_real_date__c = aDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = false
            );
            cel_Transaction__c t3 = new cel_Transaction__c(
                cel_AccountId__c = customer3.id,
                cel_transaction_real_date__c = aDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            cel_Transaction__c t4 = new cel_Transaction__c(
                cel_AccountId__c = customer4.id,
                cel_transaction_real_date__c = aDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            cel_Transaction__c t5 = new cel_Transaction__c(
                cel_AccountId__c = customer5.id,
                cel_transaction_real_date__c = aDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            cel_Transaction__c t6 = new cel_Transaction__c(
                cel_AccountId__c = customer6.id,
                cel_transaction_real_date__c = aDate,
                cel_transaction_type__c = 'SAM',
                cel_is_first_transaction__c = true
            );
            transactions.add(t1);
            transactions.add(t2);
            transactions.add(t3);
            transactions.add(t4);
            transactions.add(t5);
            transactions.add(t6);
            insert transactions;
            cel_task_template__c TemplateENG= new cel_task_template__c(cel_external_id__c='UPG_ENG_RETAIL',cel_task_template__c='description teplate en ENG');
            insert TemplateENG;
        }
    }

    @isTest
    static void testBatch() {
        Test.startTest();
        database.executeBatch(new CEL_BatchAlmostTopClientGenerator());
        Test.stopTest();
        cel_task_template__c myTempate = [SELECT id, cel_external_id__c FROM cel_task_template__c WHERE cel_external_id__c='UPG_ENG_RETAIL' LIMIT 1];
        List <Task> tasks = [SELECT Id, cel_Customer_Task_Type__c, cel_duration__c, Subject, cel_priority__c, Description, cel_task_template__c, cel_task_template__r.cel_external_id__c, ActivityDate, cel_end_date__c from Task WHERE cel_Customer_Task_Type__c = 'UPG'];
        System.assertEquals(4, tasks.size(), '4 almost top client tasks must be generated !');
        for (Task aTask : tasks) {
            System.assertEquals('UPG', aTask.cel_Customer_Task_Type__c, 'Task type must be UPG !');
            System.assertEquals(20, aTask.cel_duration__c, 'Task duration must be 20 !');
            System.assertEquals(14, aTask.cel_priority__c, 'Task priority must be 14 !');
            System.assertEquals(aDate.addDays(Integer.valueOf(taskMetadataMap.get('almost_top_client_meta').cel_due_date__c)), aTask.ActivityDate, 'Task Due date must be in the next 3 days !');
            System.assertEquals(aDate.addDays(Integer.valueOf(taskMetadataMap.get('almost_top_client_meta').cel_end_date__c)), aTask.cel_end_date__c, 'Task end date must be in the next 9 days !');
            System.assertEquals(myTempate.cel_external_id__c, aTask.cel_task_template__r.cel_external_id__c, 'Task template must be the same !');
            System.assertEquals(taskMetadataMap.get('almost_top_client_meta').cel_task__c, aTask.Subject, 'Task subject must be ALMOST TOP CLIENT !');
            System.assertEquals(taskMetadataMap.get('almost_top_client_meta').cel_description__c, aTask.Description, 'Task description must be the same !');
        }
    }
}