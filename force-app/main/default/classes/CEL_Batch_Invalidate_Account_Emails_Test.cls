@isTest
public class CEL_Batch_Invalidate_Account_Emails_Test {
    @testsetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> accounts = new List<Account>();
            Account anAccount1 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestEmailSuffix',
                Salutation = 'MR',
                cel_ext_account_id__c = '00156171560',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'batch@test.com',
                cel_email_2__c = 'batch@test.com',
                cel_customer_main_store__c = 'CN004'
            );
            accounts.add(anAccount1);
            Account anAccount2 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestEmailSuffix2',
                Salutation = 'MR',
                cel_ext_account_id__c = '00156171561',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'batch@test.com',
                cel_email_2__c = 'batch@test.com'
            );
            accounts.add(anAccount2) ;
            Account anAccount3 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestEmailSuffix3',
                Salutation = 'MR',
                cel_ext_account_id__c = '00156171562',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'batch@celine.com',
                cel_email_2__c = 'batch@celine.com'
            );
            accounts.add(anAccount3);
            insert accounts;
        }
    }
    @istest
    static void TestBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Invalidate_Account_Emails());
        Test.stopTest();
        Account anAccountUpdated = [
            SELECT
                id,
                cel_PersonEmail__c,
                cel_email_2__c,
                PersonEmail
            FROM Account
            WHERE cel_ext_account_id__c = '00156171561'
            LIMIT 1
        ];
         Account anAccountNotUpdated = [
            SELECT
                id,
                cel_PersonEmail__c,
                cel_email_2__c,
                PersonEmail
            FROM Account
            WHERE cel_ext_account_id__c = '00156171562'
            LIMIT 1
        ];
        System.assertEquals('batch@test.com.invalid', anAccountUpdated.cel_PersonEmail__c, 'Email suffix must be added !!');
        System.assertEquals('batch@test.com.invalid', anAccountUpdated.cel_email_2__c, 'Email suffix must be added !!');
        System.assertEquals('batch@celine.com', anAccountNotUpdated.cel_PersonEmail__c, 'Email suffix must be not added !!');
        System.assertEquals('batch@celine.com', anAccountNotUpdated.cel_email_2__c, 'Email suffix must be not added !!');
    }
    @istest
    static void TestBatchWithMainStore() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Invalidate_Account_Emails(new List<String>{ 'CN004' }));
        Test.stopTest();
        Account anAccountUpdated = [
            SELECT
                id,
                cel_PersonEmail__c,
                cel_email_2__c,
                cel_customer_main_store__c,
                PersonEmail
            FROM Account
            WHERE LastName = 'TestEmailSuffix'
            LIMIT 1
        ];
        System.assertEquals('batch@test.com.invalid', anAccountUpdated.cel_PersonEmail__c, 'Email suffix must be added !!');
        System.assertEquals('batch@test.com.invalid', anAccountUpdated.cel_email_2__c, 'Email suffix must be added !!');
    }
}