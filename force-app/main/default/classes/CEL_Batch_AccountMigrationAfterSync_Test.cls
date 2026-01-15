@isTest
public class CEL_Batch_AccountMigrationAfterSync_Test {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;

    @TestSetup
    public static void setup() {
        List<Account> accountsList = new List<Account>();
        Account account1 = new Account(
            recordtypeid = personAccountRtID,
            FirstName = 'account1',
            LastName = 'account1',
            cel_do_not_email__c = true,
            cel_last_tracking_line_creation_date__c = date.today().addDays(-41)
        );
        Account account2 = new Account(
            recordtypeid = personAccountRtID,
            FirstName = 'account2',
            LastName = 'account2',
            PersonDoNotCall = true,
            cel_last_tracking_line_creation_date__c = date.today().addDays(-41)
        );
        Account account3 = new Account(
            recordtypeid = personAccountRtID,
            FirstName = 'account3',
            LastName = 'account3',
            cel_last_tracking_line_creation_date__c = date.today().addDays(-38)
        );
        Account account4 = new Account(
            recordtypeid = personAccountRtID,
            FirstName = 'account4',
            LastName = 'account4',
            cel_last_tracking_line_creation_date__c = date.today().addDays(-42)
        );
        accountsList.add(account1);
        accountsList.add(account2);
        accountsList.add(account3);
        accountsList.add(account4);
        insert accountsList;
    }

    @isTest
    static void testBatchExecute() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_AccountMigrationAfterSync());
        Test.stopTest();
        Account account1 = [
            SELECT Id, cel_sync_with_sfmc_exp_limit_date__c, cel_last_tracking_line_creation_date__c
            FROM Account
            WHERE name = 'account1 account1'
        ];
        Account account2 = [
            SELECT Id, cel_sync_with_sfmc_exp_limit_date__c, cel_last_tracking_line_creation_date__c
            FROM Account
            WHERE name = 'account2 account2'
        ];
        Account account3 = [
            SELECT Id, cel_sync_with_sfmc_exp_limit_date__c, cel_last_tracking_line_creation_date__c
            FROM Account
            WHERE name = 'account3 account3'
        ];
        Account account4 = [
            SELECT Id, cel_sync_with_sfmc_exp_limit_date__c, cel_last_tracking_line_creation_date__c
            FROM Account
            WHERE name = 'account4 account4'
        ];
        System.assertEquals(account1.cel_last_tracking_line_creation_date__c.addDays(40), account1.cel_sync_with_sfmc_exp_limit_date__c, 'Limit Date should be equals to expected value');
        System.assertEquals(account2.cel_last_tracking_line_creation_date__c.addDays(40), account2.cel_sync_with_sfmc_exp_limit_date__c, 'Limit Date should be equals to expected value');
        System.assertEquals(
            account3.cel_last_tracking_line_creation_date__c.addDays(40),
            account3.cel_sync_with_sfmc_exp_limit_date__c,
            'Limit Date should not be null'
        );
        System.assertEquals(account4.cel_last_tracking_line_creation_date__c.addDays(40), account4.cel_sync_with_sfmc_exp_limit_date__c, 'Test OK');
    }
}