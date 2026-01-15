@isTest
public class CEL_Batch_Optin_SFMC_Recovery_Test {
    @TestSetup
    static void makeData() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'Bypass_ALL_Trigger_and_VR' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(
            AssigneeId = owner.Id,
            PermissionSetId = byPassPset.Id
        );
        insert permissionSetAssignment;
        System.runAs(owner) {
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
                FirstName = 'AccountDetCont 14',
                LastName = 'Test 14',
                cel_ext_account_id__c = 'DIG0001XBB100',
                cel_last_tracking_line_creation_date__c = Date.Today().addDays(-1),
                cel_segmentation_best__c = 'VVIC',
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
            accounts.add(anAccountNotToSync1);
            insert accounts;
        }
    }

    @isTest
    static void testFlowUpdateField() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User owner = new User(
            alias = 'usWBypas',
            email = 'userWithBypass@celine.fr',
            cel_UserCube_ID__c = 'WBypass',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            cel_Retail_User_Spoken_Language__c = 'JPN',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'bPAss',
            cel_CEGID_Retail_User_Code__c = 'USER1.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        insert owner;
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'Bypass_ALL_Trigger_and_VR' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(
            AssigneeId = owner.Id,
            PermissionSetId = byPassPset.Id
        );
        insert permissionSetAssignment;
       
        Test.startTest();
        System.runAs(owner) {
            Database.executeBatch(new CEL_Batch_Optin_SFMC_Recovery());
        }
        Test.stopTest();
       List <Account> accounts1 = [SELECT Id,FirstName FROM Account WHERE cel_sync_with_sfmc__c = true];
       List <Account> accounts2 = [SELECT Id,FirstName FROM Account WHERE cel_is_sfmc_optin__c = true];
       List <Account> accounts3 = [SELECT Id,FirstName FROM Account WHERE cel_is_sfmc_optin__pc = true];
       Assert.areEqual(accounts1.size(), Accounts2.size(), 'Both numbers should be equal !!!');
       Assert.areEqual(12, accounts3.size(), 'Both numbers should be equal !!!');

    }
}