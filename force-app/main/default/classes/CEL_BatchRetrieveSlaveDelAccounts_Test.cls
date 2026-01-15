@istest
public class CEL_BatchRetrieveSlaveDelAccounts_Test {
    public static Date dt = Date.today().addDays(1);
    public static String TEXT_CRON_EXP = '0 0 0 ' + dt.day() + ' ' + dt.month() + ' ? ' + dt.year();

    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Account master = new Account(
                FirstName = 'Master',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today().addDays(2),
                cel_nb_transactions_12_months__c = 100,
                cel_total_sales_12_months__c = 100 + 2,
                cel_birthdate_year__c = 1994,
                cel_birthdate_month__c = 1,
                cel_birthdate_day__c = 11,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'merge@test.fr',
                cel_segmentation__c = 'VIC'
            );
            insert master;
            Account slave = new Account(
                FirstName = 'Slave',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today().addDays(-1),
                cel_nb_transactions_12_months__c = 100,
                cel_total_sales_12_months__c = 100 + 2,
                cel_birthdate_year__c = 1994,
                cel_birthdate_month__c = 1,
                cel_birthdate_day__c = 11,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'merge@test.fr',
                cel_potential_related_master__c = master.id,
                cel_ext_account_id__c = 'Test11',
                cel_merged_slaves_salesforce__c = 'Test111',
                cel_master_account_id__c = master.id
            );

            insert slave;
        }
    }
    @istest
    public static void testBatch() {
        Test.startTest();
        List<Account> accounts = [
            SELECT id, name, isDeleted, MasterRecordId, cel_master_account_id__c
            FROM Account
            WHERE FirstName = 'Slave'
            ALL ROWS
        ];
        delete accounts;
        List<Account> accountsBefore = [SELECT id, name, isDeleted, MasterRecordId, cel_master_account_id__c FROM Account WHERE FirstName = 'Slave'];
        System.assertEquals(accountsBefore.size(), 0, '0 accounts found');

        CEL_BatchRetrieveSlaveDeletedAccounts batch = new CEL_BatchRetrieveSlaveDeletedAccounts();
        database.executeBatch(batch);
        Test.stopTest();
        List<Account> accountsAfter = [SELECT id, name, isDeleted, MasterRecordId, cel_master_account_id__c FROM Account WHERE FirstName = 'Slave'];
        System.assertEquals(accountsAfter.size(), 1, '1 account restored');
    }

    @istest
    public static void testBatchSchedule() {
        Test.startTest();
        String jobId = System.schedule(
            CEL_BatchRetrieveSlaveDeletedAccounts.class.getName(),
            TEXT_CRON_EXP,
            new CEL_BatchRetrieveSlaveDeletedAccounts()
        );

        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        // Verify the expressions are the same
        System.assertEquals(TEXT_CRON_EXP, ct.CronExpression);

        // Verify the job has not run
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
    }
}