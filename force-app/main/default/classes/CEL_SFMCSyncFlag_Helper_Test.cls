@isTest
public class CEL_SFMCSyncFlag_Helper_Test {
    @TestSetup
    static void makeData() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Test.startTest();
            List<Account> accounts = new List<Account>();
            Account anAccountExpLimitDate = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 1',
                LastName = 'Test 1',
                cel_ext_account_id__c = 'DIG0001XBB0',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(+1)
            );

            Account anAccountToSync1 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 2',
                LastName = 'Test 2',
                cel_ext_account_id__c = 'DIG0001XBB1',
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation__c = 'VVIC',
                cel_optin_sms__c = true,
                PersonDoNotCall = true,
                cel_PersonEmail__c = 'testAccount1@celine.fr'
            );

            Account anAccountToSync2 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 3',
                LastName = 'Test 3',
                cel_ext_account_id__c = 'DIG0001XBB2',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_optin_sms__c = true,
                PersonDoNotCall = true,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount2@celine.fr'
            );

            Account anAccountToSync3 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 4',
                LastName = 'Test 4',
                cel_ext_account_id__c = 'DIG0001XBB3',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation__c = 'VVIC',
                cel_optin_sms__c = true,
                PersonDoNotCall = true
            );

            Account anAccountToSync4 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 5',
                LastName = 'Test 5',
                cel_ext_account_id__c = 'DIG0001XBB4',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation__c = 'VVIC',
                PersonDoNotCall = true,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount4@celine.fr'
            );

            Account anAccountToSync5 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 6',
                LastName = 'Test 6',
                cel_ext_account_id__c = 'DIG0001XBB5',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation__c = 'VVIC',
                cel_optin_sms__c = true,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount5@celine.fr'
            );

            Account anAccountToSync6 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 7',
                LastName = 'Test 7',
                cel_ext_account_id__c = 'DIG0001XBB6',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'VVIC',
                cel_optin_sms__c = false,
                PersonDoNotCall = false,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount6@celine.fr'
            );

            Account anAccountToSync7 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 8',
                LastName = 'Test 8',
                cel_ext_account_id__c = 'DIG0001XBB7',
                cel_segmentation__c = 'ASLEEP',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'VVIC',
                cel_optin_sms__c = false,
                PersonDoNotCall = false,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount7@celine.fr'
            );

            Account anAccountToSync8 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 9',
                LastName = 'Test 9',
                cel_ext_account_id__c = 'DIG0001XBB8',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'ASLEEP',
                cel_optin_sms__c = false,
                PersonDoNotCall = false,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount8@celine.fr'
            );

            Account anAccountToSync9 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 10',
                LastName = 'Test 10',
                cel_ext_account_id__c = 'DIG0001XBB9',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'VVIC',
                cel_optin_sms__c = false,
                PersonDoNotCall = true,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount9@celine.fr'
            );

            Account anAccountToSync10 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 11',
                LastName = 'Test 11',
                cel_ext_account_id__c = 'DIG0001XBB10',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'VVIC',
                cel_optin_sms__c = false,
                PersonDoNotCall = true,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount10@celine.fr',
                cel_creation_date__c = Date.today().addYears(-3)
            );

            Account anAccountToSync11 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 13',
                LastName = 'Test 13',
                cel_ext_account_id__c = 'DIG0001XBB100',
                cel_last_tracking_line_creation_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'VVIC',
                cel_optin_sms__c = false,
                PersonDoNotCall = true,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount13@celine.fr',
                cel_creation_date__c = Date.today().addYears(-3)
            );
             Account anAccountToSync12 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 14',
                LastName = 'Test 14',
                cel_ext_account_id__c = 'DIG0001XBB199',
                cel_last_tracking_line_creation_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'ELITE',
                cel_optin_sms__c = false,
                PersonDoNotCall = true,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'testAccount14@celine.fr',
                cel_creation_date__c = Date.today().addYears(-3)
            );
            Account anAccountNotToSync1 = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont 12',
                LastName = 'Test 12',
                cel_ext_account_id__c = 'DIG0001XBB11',
                cel_sync_with_sfmc_exp_limit_date__c = Date.Today().addDays(-1),
                cel_optin_sms__c = false,
                PersonDoNotCall = false
            );

            Account aStore = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'a test store 1', cel_store_status__c = 'Open');
            Account aStoreNotToSyn = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'a test store 2');
            accounts.add(anAccountExpLimitDate);
            accounts.add(anAccountToSync1);
            accounts.add(anAccountToSync2);
            accounts.add(anAccountToSync3);
            accounts.add(anAccountToSync4);
            accounts.add(anAccountToSync5);
            accounts.add(anAccountToSync6);
            accounts.add(anAccountToSync7);
            accounts.add(anAccountToSync8);
            accounts.add(anAccountToSync9);
            accounts.add(anAccountToSync10);
            accounts.add(anAccountToSync11);
            accounts.add(anAccountToSync12);
            accounts.add(anAccountNotToSync1);
            accounts.add(aStore);
            accounts.add(aStoreNotToSyn);
            insert accounts;
            Test.stopTest();
        }
    }

    @isTest
    static void testFlowUpdateField() {
        Account anAccount1 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 1' AND LastName = 'Test 1'
            LIMIT 1
        ];
        Account anAccount2 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 2' AND LastName = 'Test 2'
            LIMIT 1
        ];
        Account anAccount3 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 3' AND LastName = 'Test 3'
            LIMIT 1
        ];
        Account anAccount4 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 4' AND LastName = 'Test 4'
            LIMIT 1
        ];
        Account anAccount5 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 5' AND LastName = 'Test 5'
            LIMIT 1
        ];
        Account anAccount6 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 6' AND LastName = 'Test 6'
            LIMIT 1
        ];
        Account anAccount7 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 7' AND LastName = 'Test 7'
            LIMIT 1
        ];
        Account anAccount8 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 8' AND LastName = 'Test 8'
            LIMIT 1
        ];
        Account anAccount9 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 9' AND LastName = 'Test 9'
            LIMIT 1
        ];
        Account anAccount10 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 10' AND LastName = 'Test 10'
            LIMIT 1
        ];
        Account anAccount11 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 11' AND LastName = 'Test 11'
            LIMIT 1
        ];
        Account anAccount12 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 12' AND LastName = 'Test 12'
            LIMIT 1
        ];
        Account anAccount13 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c,cel_last_tracking_line_creation_date__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 13' AND LastName = 'Test 13'
            LIMIT 1
        ];

        Account anAccount14 = [
            SELECT Id, cel_is_sfmc_optin__pc,cel_is_sfmc_optin__c, cel_sync_with_sfmc__c,cel_last_tracking_line_creation_date__c
            FROM Account
            WHERE FirstName = 'AccountDetCont 14' AND LastName = 'Test 14'
            LIMIT 1
        ];

        Account aStore1 = [SELECT Id, cel_is_sfmc_optin__c, cel_sync_with_sfmc__c FROM Account WHERE Name = 'a test store 1' LIMIT 1];
        Account aStore2 = [SELECT Id, cel_is_sfmc_optin__c, cel_sync_with_sfmc__c FROM Account WHERE Name = 'a test store 2' LIMIT 1];

        Assert.areEqual(true, anAccount1.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount1.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount1.cel_sync_with_sfmc__c, anAccount1.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount2.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount2.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount2.cel_sync_with_sfmc__c, anAccount2.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount3.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount3.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount3.cel_sync_with_sfmc__c, anAccount3.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount4.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount4.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount4.cel_sync_with_sfmc__c, anAccount4.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount5.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount5.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount5.cel_sync_with_sfmc__c, anAccount5.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount6.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount6.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount6.cel_sync_with_sfmc__c, anAccount6.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount7.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount7.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount7.cel_sync_with_sfmc__c, anAccount7.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount8.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount8.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount8.cel_sync_with_sfmc__c, anAccount8.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount9.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount9.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount9.cel_sync_with_sfmc__c, anAccount9.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount10.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount10.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount10.cel_sync_with_sfmc__c, anAccount10.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount11.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount11.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount11.cel_sync_with_sfmc__c, anAccount11.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(false, anAccount12.cel_is_sfmc_optin__pc, 'This account should not be sync with SMFC !!!');
        Assert.areEqual(false, anAccount12.cel_is_sfmc_optin__c, 'This account should not be sync with SMFC !!!');
        Assert.areEqual(anAccount12.cel_sync_with_sfmc__c, anAccount12.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount13.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount13.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount13.cel_sync_with_sfmc__c, anAccount13.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, anAccount14.cel_is_sfmc_optin__pc, 'This account should be sync with SMFC !!!');
        Assert.areEqual(true, anAccount14.cel_is_sfmc_optin__c, 'This account should be sync with SMFC !!!');
        Assert.areEqual(anAccount13.cel_sync_with_sfmc__c, anAccount13.cel_is_sfmc_optin__pc, 'Both values should be equals !!!');

        Assert.areEqual(true, aStore1.cel_is_sfmc_optin__c, 'This store should be sync with SMFC !!!');
        Assert.areEqual(aStore1.cel_sync_with_sfmc__c, aStore1.cel_is_sfmc_optin__c, 'Both values should be equals !!!');

        Assert.areEqual(false, aStore2.cel_is_sfmc_optin__c, 'This store should not be sync with SMFC !!!');
        Assert.areEqual(aStore2.cel_sync_with_sfmc__c, aStore2.cel_is_sfmc_optin__c, 'Both values should be equals !!!');
    }
}