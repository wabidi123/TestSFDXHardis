@isTest
public class CEL_BatchAlertTasks_TEST {
    public static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @testSetup
    static void setup() {
      User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
      System.runAs(owner) {
        Date lastPurchaseDate = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('downgrade_vic_meta').cel_start_date__c));
        Date lastContactDate = Date.today().addDays(-121);

        Account accountStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Best Client To Reengage',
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
                cel_Last_Contact_Date__c = lastContactDate,
                cel_segmentation__c = 'VIC',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false,
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '12345678',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_last_purchase_date__c = lastPurchaseDate,
                cel_Last_Contact_Date__c = lastContactDate,
                cel_segmentation__c = 'VIC',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false,
                PersonMobilePhone = '124',
                cel_customer_local_type__c = 'True'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234567',
                FirstName = 'TestMaster3',
                LastName = 'TestName3',
                cel_last_purchase_date__c = lastPurchaseDate,
                cel_Last_Contact_Date__c = lastContactDate,
                cel_segmentation__c = 'VVIC',
                cel_local_customer__c = false,
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false,
                PersonMobilePhone = '124',
                cel_customer_local_type__c = 'True'
            )
        };

        for (Account acc : masters) {
            acc.cel_main_store__c = accountStore.Id;
        }

        insert masters;
    
        }
    }

    @isTest
    static void testBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_BatchAlertTasks('cel_Downgrade_Alert_VIC'));
        CEL_BatchAlertTasks batch = new CEL_BatchAlertTasks('cel_Downgrade_Alert_VIC');
        batch.execute(null);
        Test.stopTest();
        List<Task> tasks = [SELECT Id, Subject FROM Task];
        System.assertEquals(1, tasks.size(), 'One task must be created!');
        System.assertEquals(taskMetadataMap.get('downgrade_vic_meta').cel_task__c , tasks.get(0).Subject, 'Subject has a wrong value');
    }
}