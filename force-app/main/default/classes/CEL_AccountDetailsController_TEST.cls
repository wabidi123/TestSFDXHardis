@isTest
public class CEL_AccountDetailsController_TEST {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;

    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Account acct = new Account(recordtypeid = personAccountRtID, FirstName = 'AccountDetCont', LastName = 'Test');
            insert acct;
        }
    }

    @isTest
    static void testGetContactDetails() {
        Test.startTest();
        Account acct = [SELECT Id FROM Account WHERE FirstName = 'AccountDetCont' LIMIT 1];
        Test.stopTest();
        System.assertNotEquals(null, CEL_AccountDetailsController.getContactDetails(acct.Id), 'No Contact found. Please verify the Account id');
    }

    @isTest
    static void testBypassDuplicateRules() {
        Test.startTest();
        Account acct = [SELECT Id FROM Account WHERE FirstName = 'AccountDetCont' LIMIT 1];
        Test.stopTest();
        System.assertEquals(
            true,
            CEL_AccountDetailsController.bypassDuplicateRules(acct),
            'Could not bypass diplicates, Please Verify the Account occurence that you entered'
        );
    }
    @isTest
    static void testGetAvailableList() {
        System.assertNotEquals(null, CEL_AccountDetailsController.getAvailableList());
    }

    @isTest
    static void testGetFieldsAccess() {
        System.assertNotEquals(null, CEL_AccountDetailsController.getFieldsAccess());
    }
}