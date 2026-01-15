@isTest
public class CEL_Batch_Task_Description_Recovery_Test {
    public static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();

    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
            User aUser = new User(
                alias = 'test123',
                email = 'testRecoveryENG@celine.fr',
                cel_UserCube_ID__c = 'testENG',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                cel_Retail_User_Spoken_Language__c = 'ENG',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                cel_CEGID_Retail_User_Code__c = 'USERENG.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName()
            );
            insert aUser;
            Account anAccount = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'account test', cel_ext_account_id__c = 'DIG3330005');
            insert anAccount;
            Case aCaseCLDTC = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_claim_status__c = 'CLDTC',
                cel_ccare_claim_source__c = anAccount.Id,
                OwnerId = aUser.Id
            );
            insert aCaseCLDTC;
        }
    }

    @isTest
    static void testTaskRecovery() {
        List<Task> tasks = [
            SELECT Id, Description, cel_Customer_Task_Type__c, cel_ccare_case__c, cel_ccare_case__r.cel_ccare_claim_status__c, OwnerId
            FROM Task
            WHERE cel_Customer_Task_Type__c = 'CCR'
        ];
        User aUser = [SELECT Id, cel_Retail_User_Spoken_Language__c FROM User WHERE cel_CEGID_Retail_User_Code__c = 'USERENG.ID'];
        Task aTaskENG = [
            SELECT Id, cel_Customer_Task_Type__c, Description, cel_ccare_case__c, cel_ccare_case__r.cel_ccare_claim_status__c
            FROM Task
            WHERE OwnerId = :aUser.Id
        ];
        String keyENG = String.join(
            new List<String>{ aTaskENG.cel_Customer_Task_Type__c, aTaskENG.cel_ccare_case__r.cel_ccare_claim_status__c },
            '_'
        );
        String DescriptionENG = taskMetadataMap.get(keyENG).cel_description__c;

        System.assertEquals(1, tasks.size(), 'List size should be 1, only 1 CCR Tasks should be created !!!');
        System.assertEquals(DescriptionENG, aTaskENG.Description, 'Descriptions should be equals and in English !!!');

        aUser.cel_Retail_User_Spoken_Language__c = 'JPN';
        aTaskENG.Description = null;
        update aUser;
        update aTaskENG;

        Test.startTest();
        Database.executeBatch(new CEL_Batch_Task_Description_Recovery());
        Test.stopTest();

        Task aTaskJPN = [
            SELECT Id, cel_Customer_Task_Type__c, Description, cel_ccare_case__c, cel_ccare_case__r.cel_ccare_claim_status__c
            FROM Task
            WHERE OwnerId = :aUser.id
        ];
        String keyJPN = String.join(
            new List<String>{ aTaskJPN.cel_Customer_Task_Type__c, aTaskJPN.cel_ccare_case__r.cel_ccare_claim_status__c },
            '_'
        );
        String DescriptionJPN = taskMetadataMap.get(keyJPN).cel_description_JPN__c;

        System.assertEquals(DescriptionJPN, aTaskJPN.Description, 'Descriptions should be equals and in Japanese !!!');
    }
}