@isTest
public class CEL_Batch_Copy_Account_Fields_Test {
    @testsetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Account aStore = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'Test store');
            insert aStore ;
            List<Account> accounts = new List<Account>();
            Account sourceAccount = new Account(
                FirstName = 'MR Account',
                LastName = 'Source Account',
                Salutation = 'MR',
                cel_ext_account_id__c = '00156171560',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'batch@test.com',
                cel_email_2__c = 'batch@test.com',
                cel_customer_main_store__c = 'CN004',
                cel_wechat_id__c ='wechatID1',
                cel_customer_union_ID__c ='unionId1',
                cel_customer_open_ID__c = 'OPENID1',
                cel_birthdate_day__c = 25,
                cel_id_check__c = true,
                cel_main_store__c = aStore.id
            );
            accounts.add(sourceAccount);
            Account accountToFill = new Account(
                FirstName = 'MR Account',
                LastName = 'Account To Fill',
                Salutation = 'MR',
                cel_ext_account_id__c = '00156171561',
                cel_previous_cegid_id__c = '00156171560',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_customer_main_store__c = 'CN004',
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_birthdate_day__c = 0,
                cel_id_check__c =false,
                cel_PersonEmail__c = 'ToNotBeFilled@Test.com'
            );
            accounts.add(accountToFill) ;
            Account sourceAccount2 = new Account(
                FirstName = 'MR Account',
                LastName = 'Source Account2',
                Salutation = 'MR',
                cel_ext_account_id__c = '00156171570',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_email_validity__c = true,
                cel_do_not_email__c = true,
                cel_PersonEmail__c = 'TobeFilled@test.com',
                cel_email_2__c = 'batch@test.com',
                cel_wechat_id__c ='wechatID2',
                cel_customer_union_ID__c ='unionId2',
                cel_customer_open_ID__c = 'OPENID2',
                cel_main_store__c = aStore.id
            );
            accounts.add(sourceAccount2);
            Account accountToFill2 = new Account(
                FirstName = 'MR Account',
                LastName = 'Account To Fill',
                Salutation = 'MR',
                cel_ext_account_id__c = '00156171571',
                cel_previous_cegid_id__c = '00156171570',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_email_validity__c = true,
                cel_do_not_email__c = true
            );
            accounts.add(accountToFill2) ; 
            insert accounts;
        }
    }
    @istest
    static void TestBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Copy_Account_Fields());
        Test.stopTest();
        Account anAccountFilled = [
            SELECT
                id,
                cel_PersonEmail__c,
                cel_email_2__c,
                cel_wechat_id__c,
                cel_customer_union_ID__c,
                cel_customer_open_ID__c,
                cel_main_store__c,
            	cel_birthdate_day__c,
            	cel_id_check__c
            FROM Account
            WHERE cel_ext_account_id__c = '00156171571'
            LIMIT 1
        ];
         Account anAccountSource = [
            SELECT
                id,
                cel_PersonEmail__c,
                cel_customer_union_ID__c,
                cel_wechat_id__c,
                cel_email_2__c,
             	cel_birthdate_day__c,
                cel_customer_open_ID__c,
             	cel_id_check__c
            FROM Account
            WHERE cel_ext_account_id__c = '00156171570'
            LIMIT 1
        ];
        System.assertEquals(anAccountSource.cel_PersonEmail__c, anAccountFilled.cel_PersonEmail__c, 'Person Email must be filled !!');
        System.assertEquals(anAccountSource.cel_email_2__c, anAccountFilled.cel_email_2__c, 'Email 2 must be filled !!');
        System.assertEquals('wechatID2', anAccountFilled.cel_wechat_id__c, 'Wechat Id must be filled from source !!');
        System.assertEquals('unionId2', anAccountFilled.cel_customer_union_ID__c, 'Union Id must be filled from source !!');
        System.assertEquals('OPENID2', anAccountFilled.cel_customer_open_ID__c, 'Open Id must be filled from source !!');
        System.assertEquals(anAccountSource.cel_birthdate_day__c, anAccountFilled.cel_birthdate_day__c, 'Birthdate day must be filled from source !!');
        System.assertEquals(anAccountSource.cel_id_check__c, anAccountFilled.cel_id_check__c, 'Id CHECK must be filled from source !!');
        System.assertEquals(null, anAccountFilled.cel_main_store__c, 'Lookup fields must not be filled from source !!');
        System.assertEquals(null, anAccountSource.cel_wechat_id__c, 'Wechat Id must be deleted from source !!');
        System.assertEquals(null, anAccountSource.cel_customer_union_ID__c, 'Union ID must be deleted from source');
        System.assertEquals(null, anAccountSource.cel_customer_open_ID__c, 'Open ID must be deleted from source');
    }
    @istest
    static void TestBatchWithMainStore() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Copy_Account_Fields(new List<String>{ 'CN004' }));
        Test.stopTest();
        Account anAccountFilled = [
            SELECT
                id,
                cel_PersonEmail__c,
                cel_email_2__c,
                cel_wechat_id__c,
                cel_customer_union_ID__c,
                cel_customer_open_ID__c,
                cel_main_store__c
            FROM Account
            WHERE cel_ext_account_id__c = '00156171561'
            LIMIT 1
        ];
         Account anAccountSource = [
            SELECT
                id,
                cel_PersonEmail__c,
                cel_customer_union_ID__c,
                cel_wechat_id__c,
                cel_customer_open_ID__c,
                cel_email_2__c
            FROM Account
            WHERE cel_ext_account_id__c = '00156171560'
            LIMIT 1
        ];
        System.assertEquals('ToNotBeFilled@Test.com', anAccountFilled.cel_PersonEmail__c, 'Person Email must not be filled because is not empty !!');
        System.assertEquals(anAccountSource.cel_email_2__c, anAccountFilled.cel_email_2__c, 'Email 2 must be filled !!');
        System.assertEquals('wechatID1', anAccountFilled.cel_wechat_id__c, 'Wechat Id must be filled from source !!');
        System.assertEquals('unionId1', anAccountFilled.cel_customer_union_ID__c, 'Union Id must be filled from source !!');
        System.assertEquals('OPENID1', anAccountFilled.cel_customer_open_ID__c, 'Open Id must be filled from source !!');
        System.assertEquals(null, anAccountFilled.cel_main_store__c, 'Lookup field must not be filled from source !!');
        System.assertEquals(null, anAccountSource.cel_wechat_id__c, 'Wechat Id must be deleted from source !!');
        System.assertEquals(null, anAccountSource.cel_customer_union_ID__c, 'Union ID must be deleted from source');
        System.assertEquals(null, anAccountSource.cel_customer_open_ID__c, 'Open ID must be deleted from source');
    }
}