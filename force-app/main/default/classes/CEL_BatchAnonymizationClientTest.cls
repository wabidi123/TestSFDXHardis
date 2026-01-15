@istest
public class CEL_BatchAnonymizationClientTest {
    @TestSetup
    static void setup() {
        Account anAccount = new Account(
            cel_ext_account_id__c = 'TESTXX001',
            FirstName = 'Test1',
            LastName = 'TestName1',
            cel_PersonEmail__c = 'prenom1@test.com',
            PersonBirthDate = Date.newInstance(1993, 6, 6),
            cel_birthdate_day__c = 6,
            cel_birthdate_month__c = 6,
            cel_birthdate_year__c = 1993,
            cel_to_anonymise__c = true,
            cel_last_interaction_date__c = date.today().addmonths(-40)
        );
        insert anAccount;
        Case ACase = new Case(
            AccountId = anAccount.id,
            cel_ccare_client_phone__c = '25481158',
            cel_ccare_client_name__c = 'Test',
            cel_ccare_client_civility__c = 'MR'
        );
        insert ACase;
    }

    @istest
    static void testBatch() {
        User aUser = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'Bypass_ALL_Trigger_and_VR' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = aUser.Id, PermissionSetId = byPassPset.Id);
        insert permissionSetAssignment;
        System.runAs(aUser) {
            Test.startTest();
            CEL_BatchAnonymizationClient batch = new CEL_BatchAnonymizationClient(1);
            database.executeBatch(batch);
            Test.stopTest();
            Account aAccount = [
                SELECT Id, Firstname, cel_to_anonymise__c, cel_anonymization_date__c
                FROM Account
                WHERE cel_ext_account_id__c = 'TESTXX001'
                LIMIT 1
            ];
            Case aCase = [
                SELECT Id, cel_FirstName__c, cel_ccare_client_phone__c, cel_ccare_client_name__c
                FROM Case
                WHERE AccountId = :aAccount.Id
                LIMIT 1
            ];
            System.assertEquals(true, aAccount.cel_to_anonymise__c, 'To Anonymise field should be true');
            System.assertEquals(Date.today(), aAccount.cel_anonymization_date__c?.date(), 'To Anonymise field should be true');
            System.assertEquals('Anonymized record', aAccount.FirstName, 'first name should be equal to Anonymized record');
            System.assertEquals('Anonymized record', aCase.cel_FirstName__c, 'first name should be equal to Anonymized record');
            System.assertEquals('0000000000', aCase.cel_ccare_client_phone__c, ' cel_ccare_client_phone__c should be equal to 0000000000 ');
        }
    }
}