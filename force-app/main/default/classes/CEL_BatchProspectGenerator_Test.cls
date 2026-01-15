@istest
public class CEL_BatchProspectGenerator_Test {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    public static Date d =	Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('prospect_meta').cel_start_date__c));
    @testSetup
    static void setup() {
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
        Account s = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Prospect Activation',
            name = 'Prospect'
        );
        insert s;

        List<Account> masters = new List<Account>{
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'PR',
                cel_creation_date__c = d,
                cel_customer_local_type__c = 'True',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_segmentation__c = 'PR',
                cel_creation_date__c = d,
                cel_customer_local_type__c = 'True',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_privacy_policy_consent__c = 'Y',
                ownerId=u.id
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '12344',
                FirstName = 'TestMaster3',
                LastName = 'TestName3',
                cel_segmentation__c = 'PR',
                cel_creation_date__c = d,
                cel_customer_local_type__c = 'True',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_privacy_policy_consent__c = 'N',
                cel_cross_border_data_transfer_consent__c = 'Y'
            )
        };
        for (Account acc : masters) {
            acc.cel_main_store__c = s.Id;
        }

        insert masters;
    }}

    @isTest
    static void testBatch() {
        Test.startTest();
        CEL_BatchProspectGenerator batch = new CEL_BatchProspectGenerator();
        database.executeBatch(batch);
        Test.stopTest();
        List<Task> tasks = [SELECT Id, Subject, AccountId FROM Task WHERE cel_customer_task_type__c= 'PR'];
        System.assertEquals(2, tasks.size());

        Account Acc =[Select id ,Owner.cel_Retail_User_Spoken_Language__c from Account where cel_ext_account_id__c = '1234'];
        Task taskKOR=[SELECT Id, AccountId,Subject,description FROM Task WHERE AccountId =: Acc.id];
        String subject = Cel_Task_Bundle.taskTypes.get('PR').get('KOR').get('subject');
        String description = Cel_Task_Bundle.taskTypes.get('PR').get('KOR').get('description');
        System.assertEquals(taskKOR.Subject,subject,'Both subjects should be equals');
        System.assertEquals(taskKOR.description,description,'Both subjects should be equals');
    }
}