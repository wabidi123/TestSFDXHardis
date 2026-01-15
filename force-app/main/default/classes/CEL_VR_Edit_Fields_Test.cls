/**
 * this class is for testing ValidationRule cel_edit_ext_account_id on Account object
 */
@isTest
public class CEL_VR_Edit_Fields_Test {
    @testsetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> Accounts = new List<Account>();
            List<Contact> contacts = new List<Contact>();
            Contact contactMainSA1 = new Contact(FirstName = 'Main', LastName = 'SA 1');
            Contact contactMainSA2 = new Contact(FirstName = 'Main', LastName = 'SA 2');
            Contact contactMainSA3 = new Contact(FirstName = 'Main', LastName = 'SA 3');
            Contact contactMainSA4 = new Contact(FirstName = 'Main', LastName = 'SA 4');
            Contact contactMainSA5 = new Contact(FirstName = 'Main', LastName = 'SA 5');
            Contact contactMainSA6 = new Contact(FirstName = 'Main', LastName = 'SA 6');

            contacts.add(contactMainSA1);
            contacts.add(contactMainSA2);
            contacts.add(contactMainSA3);
            contacts.add(contactMainSA4);
            contacts.add(contactMainSA5);
            contacts.add(contactMainSA6);

            insert contacts;
            Account test = new Account(
                FirstName = 'AdminVR',
                LastName = 'Account',
                cel_ext_account_id__c = 'WAL1111',
                cel_Client_Signature__c = 'sign11',
                cel_SA_code_creator__c = 'SA11',
                cel_main_SA__c = contactMainSA1.id,
                cel_creation_date__c = (date) date.today(),
                cel_segmentation__c = 'VIC',
                cel_origine__c = 'DCC',
                AccountSource = 'RCU',
                cel_customer_store_code_creation__c = 'CN039',
                cel_customer_main_store__c = 'CN061',
                Type = 'CLI'
            );
            Account test2 = new Account(
                FirstName = 'ApiuserVR',
                LastName = 'Account',
                cel_ext_account_id__c = 'WAL11111',
                cel_Client_Signature__c = 'sign22',
                cel_SA_code_creator__c = 'SA22',
                cel_main_SA__c = contactMainSA2.id,
                cel_creation_date__c = (date) date.today(),
                cel_segmentation__c = 'VIC',
                cel_origine__c = 'DCC',
                AccountSource = 'RCU',
                cel_customer_store_code_creation__c = 'CN039',
                cel_customer_main_store__c = 'CN061',
                Type = 'CLI'
            );
            Account test3 = new Account(
                FirstName = 'storemanagerVR',
                LastName = 'Account',
                cel_ext_account_id__c = 'WAL0000',
                cel_Client_Signature__c = 'sign33',
                cel_SA_code_creator__c = 'SA33',
                cel_main_SA__c = contactMainSA3.id,
                cel_creation_date__c = (date) date.today(),
                cel_segmentation__c = 'VIC',
                cel_origine__c = 'DCC',
                AccountSource = 'SEAMLESS',
                cel_customer_store_code_creation__c = 'CN039',
                cel_customer_main_store__c = 'CN061',
                Type = 'CLI'
            );
            Accounts.add(test);
            Accounts.add(test2);
            Accounts.add(test3);
            insert Accounts;
        }
    }

    @isTest
    static void TestVRCustomerCode() {
        List<User> Users = new List<User>();

        Profile profileAdmin = [SELECT id FROM profile WHERE name = 'System Administrator' LIMIT 1];
        User userAdmin = new User(
            Username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            LastName = 'Test Admin',
            Alias = 'testADMN',
            email = 'testADM@celine.fr',
            cel_Code_CGID_of_store__c = 'FR0003475993847',
            CommunityNickname = 'testADM',
            TimeZoneSidKey = 'Europe/Paris',
            LocaleSidKey = 'fr_FR_EURO',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'fr',
            ProfileId = profileAdmin.Id,
            cel_UserCube_ID__c = 'testADM'
        );
        Users.add(userAdmin);
        Profile profileAPIUser = [SELECT id FROM profile WHERE name = 'API Integration User' LIMIT 1];
        User UserApi = new User(
            Username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            LastName = 'Test API',
            Alias = 'utestAPI',
            email = 'testAPI@celine.fr',
            cel_Code_CGID_of_store__c = 'FR0003475993847',
            CommunityNickname = 'testUAPI',
            TimeZoneSidKey = 'Europe/Paris',
            LocaleSidKey = 'fr_FR_EURO',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'fr',
            ProfileId = profileAPIUser.Id,
            cel_UserCube_ID__c = 'testAPI'
        );
        Users.add(UserApi);
        Profile profileStoreManager = [SELECT id FROM profile WHERE name = 'Store Manager' LIMIT 1];
        User UserStoreManager = new User(
            Username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            LastName = 'Test SM',
            Alias = 'utestSM',
            email = 'testSM@celine.fr',
            cel_Code_CGID_of_store__c = 'FR0003475993847',
            CommunityNickname = 'testUSM',
            TimeZoneSidKey = 'Europe/Paris',
            LocaleSidKey = 'fr_FR_EURO',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'fr',
            ProfileId = profileStoreManager.Id,
            cel_UserCube_ID__c = 'UtestSM'
        );
        Users.add(UserStoreManager);
        insert Users;
        Test.startTest();
        User UADM = [SELECT id FROM user WHERE LastName = 'Test Admin'];
        User UAPI = [SELECT id FROM user WHERE LastName = 'Test API'];
        Map<Id, Set<PermissionSet>> psetAssignmentToCreate = new Map<Id, Set<PermissionSet>>();
        Map<Id, Set<PermissionSet>> psetAssignmentToCreate1 = new Map<Id, Set<PermissionSet>>();
        PermissionSet ps = [SELECT Id, label, PermissionSetGroupId FROM PermissionSet WHERE Name = 'Admin'];
        PermissionSet ps1 = [SELECT Id, label, PermissionSetGroupId FROM PermissionSet WHERE Name = 'API_Integration_User'];
        psetAssignmentToCreate.put(UADM.Id, new Set<PermissionSet>{ ps });
        psetAssignmentToCreate.put(UAPI.Id, new Set<PermissionSet>{ ps1 });
        CEL_UserMgr.createPsetAssignments(psetAssignmentToCreate);
        CEL_UserMgr.createPsetAssignments(psetAssignmentToCreate1);
        Test.stopTest();
        System.runAs(userAdmin) {
            System.assertEquals(true, FeatureManagement.checkPermission('CEL_Edit_Sensitive_Fields'));
            Account a = [
                SELECT
                    cel_ext_account_id__c,
                    cel_Client_Signature__c,
                    cel_SA_code_creator__c,
                    cel_main_SA__c,
                    cel_creation_date__c,
                    cel_segmentation__c,
                    cel_origine__c,
                    cel_customer_store_code_creation__c,
                    cel_customer_main_store__c,
                    Type
                FROM Account
                WHERE FirstName = 'AdminVR'
                LIMIT 1
            ];
            Contact c = [SELECT id FROM Contact WHERE LastName = 'SA 4'];
            a.cel_ext_account_id__c = 'WAL111100';
            a.cel_Client_Signature__c = 'sign110';
            a.cel_SA_code_creator__c = 'SA110';
            a.cel_main_SA__c = c.id;
            a.cel_creation_date__c = (date) date.today().addDays(2);
            a.cel_segmentation__c = 'VVIC';
            a.cel_origine__c = 'INS';
            a.cel_customer_store_code_creation__c = 'CN041';
            a.cel_customer_main_store__c = 'CN039';
            a.Type = 'UTI';

            update a;
            Account acc = [
                SELECT
                    cel_ext_account_id__c,
                    cel_Client_Signature__c,
                    cel_SA_code_creator__c,
                    cel_main_SA__c,
                    cel_creation_date__c,
                    cel_segmentation__c,
                    cel_origine__c,
                    cel_customer_store_code_creation__c,
                    cel_customer_main_store__c,
                    Type
                FROM Account
                WHERE FirstName = 'AdminVR'
                LIMIT 1
            ];
            System.assertEquals(acc.cel_ext_account_id__c, 'WAL111100', 'field Edited ');
            System.assertEquals(acc.cel_Client_Signature__c, 'sign110', 'field Edited ');
            System.assertEquals(acc.cel_SA_code_creator__c, 'SA110', 'field Edited ');
            System.assertEquals(acc.cel_main_SA__c, c.id, 'field Edited ');
            System.assertEquals(acc.cel_main_SA__c, c.id, 'field Edited ');
            System.assertEquals(acc.cel_creation_date__c, (date) date.today().addDays(2), 'field Edited ');
            System.assertEquals(acc.cel_segmentation__c, 'VVIC', 'field Edited ');
            System.assertEquals(acc.cel_origine__c, 'INS', 'field Edited ');
            System.assertEquals(acc.cel_customer_store_code_creation__c, 'CN041', 'field Edited ');
            System.assertEquals(acc.cel_customer_main_store__c, 'CN039', 'field Edited ');
            System.assertEquals(acc.Type, 'UTI', 'field Edited ');
        }
        System.runAs(UserApi) {
            Account a1 = [
                SELECT
                    cel_ext_account_id__c,
                    cel_Client_Signature__c,
                    cel_SA_code_creator__c,
                    cel_main_SA__c,
                    cel_creation_date__c,
                    cel_segmentation__c,
                    cel_origine__c,
                    AccountSource,
                    cel_customer_store_code_creation__c,
                    cel_customer_main_store__c,
                    Type
                FROM Account
                WHERE FirstName = 'ApiuserVR'
                LIMIT 1
            ];
            Contact c1 = [SELECT id FROM Contact WHERE LastName = 'SA 5'];

            a1.cel_ext_account_id__c = 'WAL111122';
            a1.cel_Client_Signature__c = 'sign220';
            a1.cel_SA_code_creator__c = 'SA220';
            a1.cel_main_SA__c = c1.id;
            a1.cel_creation_date__c = (date) date.today().addDays(3);
            a1.cel_segmentation__c = 'FASHR';
            a1.cel_origine__c = 'WEB';
            a1.AccountSource = 'SEAMLESS';
            a1.cel_customer_store_code_creation__c = 'CN041';
            a1.cel_customer_main_store__c = 'CN039';
            a1.Type = 'UTI';

            update a1;
            Account acc1 = [
                SELECT
                    cel_ext_account_id__c,
                    cel_Client_Signature__c,
                    cel_SA_code_creator__c,
                    cel_main_SA__c,
                    cel_creation_date__c,
                    cel_segmentation__c,
                    cel_origine__c,
                    AccountSource,
                    cel_customer_store_code_creation__c,
                    cel_customer_main_store__c,
                    Type
                FROM Account
                WHERE FirstName = 'ApiuserVR'
                LIMIT 1
            ];
            System.assertEquals(acc1.cel_ext_account_id__c, 'WAL111122', 'field Edited ');
            System.assertEquals(acc1.cel_Client_Signature__c, 'sign220', 'field Edited ');
            System.assertEquals(acc1.cel_SA_code_creator__c, 'SA220', 'field Edited ');
            System.assertEquals(acc1.cel_main_SA__c, c1.id, 'field Edited ');
            System.assertEquals(acc1.cel_creation_date__c, (date) date.today().addDays(3), 'field Edited ');
            System.assertEquals(acc1.cel_segmentation__c, 'FASHR', 'field Edited ');
            System.assertEquals(acc1.cel_origine__c, 'WEB', 'field Edited ');
            System.assertEquals(acc1.AccountSource, 'SEAMLESS', 'field Edited ');
            System.assertEquals(acc1.cel_customer_store_code_creation__c, 'CN041', 'field Edited ');
            System.assertEquals(acc1.cel_customer_main_store__c, 'CN039', 'field Edited ');
            System.assertEquals(acc1.Type, 'UTI', 'field Edited ');
        }

        System.runAs(UserStoreManager) {
            Account a2 = [
                SELECT
                    cel_ext_account_id__c,
                    cel_Client_Signature__c,
                    cel_SA_code_creator__c,
                    cel_main_SA__c,
                    cel_creation_date__c,
                    cel_segmentation__c,
                    cel_origine__c,
                    cel_customer_store_code_creation__c,
                    cel_customer_main_store__c,
                    Type
                FROM Account
                WHERE FirstName = 'storemanagerVR'
                LIMIT 1
            ];
            Contact c2 = [SELECT id FROM Contact WHERE LastName = 'SA 6'];
            DmlException expectedException;
            try {
                a2.cel_ext_account_id__c = 'WAL00001';
                a2.cel_Client_Signature__c = 'sign330';
                a2.cel_SA_code_creator__c = 'SA330';
                a2.cel_main_SA__c = c2.id;
                a2.cel_creation_date__c = (date) date.today().addDays(4);
                a2.cel_segmentation__c = 'MATCH';
                a2.cel_origine__c = 'INS';
                a2.cel_customer_store_code_creation__c = 'CN041';
                a2.cel_customer_main_store__c = 'CN022';
                a2.Type = 'PRO';

                update a2;
            } catch (DmlException d) {
                expectedException = d;
            }
            system.assertNotEquals(null, expectedException, 'The record should be validated');
            Account acc3 = [
                SELECT
                    cel_ext_account_id__c,
                    cel_Client_Signature__c,
                    cel_SA_code_creator__c,
                    cel_main_SA__c,
                    cel_creation_date__c,
                    cel_segmentation__c,
                    cel_origine__c,
                    cel_customer_store_code_creation__c,
                    cel_customer_main_store__c,
                    Type
                FROM Account
                WHERE FirstName = 'storemanagerVR'
                LIMIT 1
            ];
            Contact con = [SELECT id FROM Contact WHERE LastName = 'SA 3'];

            System.assertEquals(acc3.cel_ext_account_id__c, 'WAL0000', 'Field value did not change !!!');
            System.assertEquals(acc3.cel_Client_Signature__c, 'sign33', 'Field value did not change ');
            System.assertEquals(acc3.cel_SA_code_creator__c, 'SA33', 'Field value did not change ');
            System.assertEquals(acc3.cel_main_SA__c, con.id, 'Field value did not change ');
            System.assertEquals(acc3.cel_creation_date__c, (date) date.today(), 'Field value did not change ');
            System.assertEquals(acc3.cel_segmentation__c, 'VIC', 'Field value did not change ');
            System.assertEquals(acc3.cel_origine__c, 'DCC', 'Field value did not change ');
            System.assertEquals(acc3.cel_customer_store_code_creation__c, 'CN039', 'Field value did not change ');
            System.assertEquals(acc3.cel_customer_main_store__c, 'CN061', 'Field value did not change ');
            System.assertEquals(acc3.Type, 'CLI', 'Field value did not change ');
        }
    }
}