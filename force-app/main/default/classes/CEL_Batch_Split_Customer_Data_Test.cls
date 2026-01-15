@isTest
public class CEL_Batch_Split_Customer_Data_Test {
    @testSetup
    static void setup() {
        Account anAccountWW;
        Account aStore = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'a test store', cel_store_code_Y2__c = 'CN001');
        insert aStore;
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User userWW = new User(
            alias = 'testWW',
            email = 'test1234WW@celine.fr',
            cel_UserCube_ID__c = 'test2WW',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'TestingWW',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USRWW.I',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        insert userWW;
        User userCN = new User(
            alias = 'testCN',
            email = 'test1234CN@celine.fr',
            cel_UserCube_ID__c = 'test2CN',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'TestingCN',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USRCN.I',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        insert userCN;
        System.runAs(userWW) {
            anAccountWW = new Account(
                LastName = 'Test Account0',
                cel_is_sfmc_optin__c = true,
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().adddays(-1),
                cel_segmentation__c = 'PR',
                PersonDoNotCall = false,
                cel_optin_sms__c = false,
                cel_ext_account_id__c = 'cegidCN'
            );
            insert anAccountWW;
        }
        System.runAs(userCN) {
            Account anAccountCN = new Account(
                LastName = 'Test Account1',
                cel_is_sfmc_optin__c = true,
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().adddays(-1),
                cel_segmentation__c = 'ASLEEP',
                cel_segmentation_best__c = 'ASLEEP',
                PersonDoNotCall = false,
                cel_optin_sms__c = true,
                cel_creation_date__c = date.today().addYears(-1),
                cel_previous_cegid_id__c = 'cegidCN'
            );
            insert anAccountCN;
            Case aCase = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_pricing_proposal_P1_local__c = 1,
                cel_advisor_name__c = 'case to test template A',
                cel_ccare_claim_source__c = aStore.id,
                AccountId = anAccountWW.Id,
                cel_communication_language__c='EN'
            );
            insert aCase;
        }
        Task aTask = new Task(whatid = anAccountWW.id, OwnerId = userCN.id, subject ='test split customer');
        insert aTask;

        Event anEvent = new Event (whatid = anAccountWW.id, OwnerId = userCN.id, StartDateTime = Date.today().addDays(-6), EndDateTime = Date.today().addDays(-4), subject ='test split customer');
        insert anEvent;
    }

    @isTest
    static void testBatch() {
        User aUser = [SELECT Id FROM User WHERE cel_CEGID_Retail_User_Code__c = 'USRCN.I' LIMIT 1];
        Account anAccountWW = [SELECT Id FROM Account WHERE LastName = 'Test Account0' LIMIT 1];
        Task aTaskWW = [SELECT Id, accountId FROM Task WHERE OwnerId = :aUser.Id LIMIT 1];
        Event anEventWW = [SELECT Id, accountId FROM Event WHERE OwnerId = :aUser.Id LIMIT 1];
        Case aCaseWW = [SELECT Id, accountId FROM Case WHERE CreatedById = :aUser.Id LIMIT 1];
        System.assertEquals(anAccountWW.id, aTaskWW.accountId, 'Task account Id should be equal to account WW Id !!!');
        System.assertEquals(anAccountWW.id, anEventWW.accountId, 'Event account Id should be equal to account WW Id !!!');
        System.assertEquals(anAccountWW.id, aCaseWW.accountId, 'Case account Id should be equal to account WW Id !!!');
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Split_Customer_Data());
        Test.stopTest();
        Account anAccountCN = [SELECT Id FROM Account WHERE LastName = 'Test Account1' AND cel_previous_cegid_id__c = 'cegidCN' LIMIT 1];
        Task aTaskCN = [SELECT Id, accountId FROM Task WHERE OwnerId = :aUser.Id and subject ='test split customer' LIMIT 1];
        Event anEventCN = [SELECT Id, accountId FROM Event WHERE OwnerId = :aUser.Id and subject ='test split customer' LIMIT 1];
        Case aCaseCN = [SELECT Id, accountId FROM Case WHERE CreatedById = :aUser.Id LIMIT 1];
        System.assertEquals(anAccountCN.id, aTaskCN.accountId, 'Task account Id should be equal to account CN Id !!!');
        System.assertEquals(anAccountCN.id, anEventCN.accountId, 'Event account Id should be equal to account CN Id !!!');
        System.assertEquals(anAccountCN.id, aCaseCN.accountId, 'Case account Id should be equal to account CN Id !!!');
    }
}