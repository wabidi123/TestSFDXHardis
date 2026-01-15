@isTest
public class CEL_Batch_SFMC_Sync_limit_date_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'Bypass_ALL_Trigger_and_VR' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = owner.Id, PermissionSetId = byPassPset.Id);
        insert permissionSetAssignment;
        System.runAs(owner) {
            List<Account> testAccounts = new List<Account>();
            Account anAccountToSync1 = new Account(
                LastName = 'Test Account0',
                cel_is_sfmc_optin__pc = true,
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().adddays(-1),
                cel_segmentation__c = 'PR',
                PersonDoNotCall = false,
                cel_optin_sms__c = false
            );
            Account anAccountnotToSync = new Account(
                LastName = 'Test Account1',
                cel_is_sfmc_optin__pc = true,
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().adddays(-1),
                cel_segmentation__c = 'ASLEEP',
                cel_segmentation_best__c = 'ASLEEP',
                PersonDoNotCall = false,
                cel_optin_sms__c = true,
                cel_creation_date__c = date.today().addYears(-1)
            );
            Account anAccountToSync2 = new Account(
                LastName = 'Test Account2',
                cel_is_sfmc_optin__pc = true,
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().adddays(-1),
                cel_segmentation__c = 'ASLEEP',
                cel_segmentation_best__c = 'ASLEEP',
                PersonDoNotCall = true,
                cel_optin_sms__c = false,
                cel_creation_date__c = date.today().addYears(-3)
            );
            Account anAccountToSync3 = new Account(
                LastName = 'Test Account3',
                cel_is_sfmc_optin__pc = true,
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().adddays(-1),
                cel_segmentation__c = 'PR',
                cel_segmentation_best__c = 'ASLEEP',
                PersonDoNotCall = true,
                cel_optin_sms__c = false,
                cel_creation_date__c = date.today().addYears(-3)
            );
            testAccounts.add(anAccountToSync1);
            testAccounts.add(anAccountnotToSync);
            testAccounts.add(anAccountToSync2);
            testAccounts.add(anAccountToSync3);
            insert testAccounts;
        }
    }
    @isTest
    static void testBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_SFMC_Sync_limit_date());
        Test.stopTest();

        Account anAccount1 = [SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c FROM Account WHERE LastName = 'Test Account0'];
        Account anAccount2 = [SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c FROM Account WHERE LastName = 'Test Account1'];
        Account anAccount3 = [SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c FROM Account WHERE LastName = 'Test Account2'];
        Account anAccount4 = [SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c FROM Account WHERE LastName = 'Test Account3'];

        System.assertEquals(false, anAccount1.cel_is_sfmc_optin__pc, 'Account should have cel_is_sfmc_optin__pc set to false');

        System.assertEquals(True, anAccount2.cel_is_sfmc_optin__pc, 'Account should still be synchronised');

        System.assertEquals(false, anAccount3.cel_is_sfmc_optin__pc, 'Account should have cel_is_sfmc_optin__pc set to false');

        System.assertEquals(false, anAccount4.cel_is_sfmc_optin__pc, 'Account should have cel_is_sfmc_optin__pc set to false');

        System.assertEquals(false, anAccount1.cel_is_sfmc_optin__c, 'Account should have cel_is_sfmc_optin__c set to false');

        System.assertEquals(True, anAccount2.cel_is_sfmc_optin__c, 'Account should still be synchronised');

        System.assertEquals(false, anAccount3.cel_is_sfmc_optin__c, 'Account should have cel_is_sfmc_optin__c set to false');

        System.assertEquals(false, anAccount4.cel_is_sfmc_optin__c, 'Account should have cel_is_sfmc_optin__c set to false');
    }
}