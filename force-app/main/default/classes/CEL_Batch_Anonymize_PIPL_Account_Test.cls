@istest
public class CEL_Batch_Anonymize_PIPL_Account_Test {
    @TestSetup
    static void setup() {
        List<Account> listAccounts = new List<Account>();
        Account aAccount = new Account(
            cel_ext_account_id__c = '123456789',
            FirstName = 'Test',
            LastName = 'Anonyme',
            cel_PersonEmail__c = 'test@LVMH.com',
            cel_birthdate_day__c = 18,
            cel_birthdate_month__c = 7,
            cel_birthdate_year__c = 2000,
            PersonMobilePhone = '+8615900001234',
            cel_email_validity__c = true,
            cel_mobile_validity__c = true,
            cel_customer_union_ID__c = '1234',
            cel_privacy_policy_consent__c = 'Y',
            cel_cross_border_data_transfer_consent__c = 'N',
            cel_origine__c = 'CUS'
        );
        Account aAccount1 = new Account(
            cel_ext_account_id__c = '12345677',
            FirstName = 'Test',
            LastName = 'Anonyme1',
            cel_PersonEmail__c = 'test1@LVMH.com',
            cel_birthdate_day__c = 18,
            cel_birthdate_month__c = 7,
            cel_birthdate_year__c = 2000,
            PersonMobilePhone = '+8615900001234',
            cel_email_validity__c = true,
            cel_mobile_validity__c = true,
            cel_customer_union_ID__c = '1234',
            cel_privacy_policy_consent__c = 'N',
            cel_cross_border_data_transfer_consent__c = 'N',
            cel_origine__c = 'DCC'
        );
        Account aAccount2 = new Account(
            cel_ext_account_id__c = '1235677',
            FirstName = 'Test',
            LastName = 'Anonyme2',
            cel_PersonEmail__c = 'test2@LVMH.com',
            cel_birthdate_day__c = 18,
            cel_birthdate_month__c = 7,
            cel_birthdate_year__c = 2001,
            PersonMobilePhone = '+86159000012345',
            cel_email_validity__c = true,
            cel_mobile_validity__c = true,
            cel_customer_union_ID__c = '1234',
            cel_privacy_policy_consent__c = 'N',
            cel_cross_border_data_transfer_consent__c = 'N',
            cel_origine__c = 'WEB'
        );
        listAccounts.add(aAccount);
        listAccounts.add(aAccount1);
        listAccounts.add(aAccount2);
        insert listAccounts;
    }

    @istest
    static void testBatch() {
        Test.startTest();
        list<String> ls = new List<String>{ 'WEB' };
        database.executeBatch(new CEL_Batch_Anonymize_PIPL_Account(ls));
        Test.stopTest();

        Account aAccount = [
            SELECT
                id,
                Firstname,
                LastName,
                cel_email_validity__c,
                cel_PersonEmail__c,
                cel_mobile_validity__c,
                cel_customer_union_ID__c,
                cel_birthdate_day__c,
                cel_birthdate_month__c,
                cel_birthdate_year__c,
                PersonMobilePhone,
                cel_anonymization_date__c,
                cel_origine__c
            FROM account
            WHERE cel_privacy_policy_consent__c = 'Y'
            LIMIT 1
        ];
        System.assertEquals(aAccount.Firstname.contains('PIPL_CN_'), true, 'firstname should be annonymized');
        System.assertEquals(aAccount.LastName, aAccount.Firstname, 'Lastname should be annonymized');
        System.assertEquals(aAccount.cel_PersonEmail__c, 'noemail@LVMH.com', 'PersonEmail should be annonymized');
        System.assertEquals(aAccount.cel_email_validity__c, false, 'email_validity should be annonymized');
        System.assertEquals(aAccount.PersonMobilePhone, '+86159****1234', 'PersonMobilePhone should be annonymized');
        System.assertEquals(aAccount.cel_mobile_validity__c, false, 'mobile_validity should be annonymized');
        System.assertEquals(aAccount.cel_customer_union_ID__c, null, ' customer_union_ID should be annonymized');
        System.assertEquals(aAccount.cel_birthdate_day__c, null, 'birthdate day should be annonymized');
        System.assertEquals(aAccount.cel_birthdate_month__c, null, 'birthdate month should be annonymized');
        System.assertEquals(aAccount.cel_birthdate_year__c, null, 'birthdate year should be annonymized');

        Account aAccount1 = [
            SELECT
                id,
                Firstname,
                LastName,
                cel_email_validity__c,
                cel_PersonEmail__c,
                cel_mobile_validity__c,
                cel_customer_union_ID__c,
                cel_birthdate_day__c,
                cel_birthdate_month__c,
                cel_birthdate_year__c,
                PersonMobilePhone,
                cel_anonymization_date__c,
                cel_origine__c
            FROM account
            WHERE cel_privacy_policy_consent__c = 'N'
            LIMIT 1
        ];

        System.assertEquals(aAccount1.Firstname.contains('GUEST_'), true, 'firstname should be annonymized');
        System.assertEquals(aAccount1.LastName.contains('ECOCHINA_'), true, 'Lastname should be annonymized');
        System.assertEquals(aAccount1.cel_PersonEmail__c, 'noemail@LVMH.com', 'PersonEmail should be annonymized');
        System.assertEquals(aAccount1.cel_email_validity__c, false, 'email_validity should be annonymized');
        System.assertEquals(aAccount1.PersonMobilePhone, '+86159****1234', 'PersonMobilePhone should be annonymized');
        System.assertEquals(aAccount1.cel_mobile_validity__c, false, 'mobile_validity should be annonymized');
        System.assertEquals(aAccount1.cel_customer_union_ID__c, null, ' customer_union_ID should be annonymized');
        System.assertEquals(aAccount1.cel_birthdate_day__c, null, 'birthdate day should be annonymized');
        System.assertEquals(aAccount1.cel_birthdate_month__c, null, 'birthdate month should be annonymized');
        System.assertEquals(aAccount1.cel_birthdate_year__c, null, 'birthdate year should be annonymized');

        Account aAccount2 = [
            SELECT
                id,
                Firstname,
                LastName,
                cel_email_validity__c,
                cel_PersonEmail__c,
                cel_mobile_validity__c,
                cel_customer_union_ID__c,
                cel_birthdate_day__c,
                cel_birthdate_month__c,
                cel_birthdate_year__c,
                PersonMobilePhone,
                cel_anonymization_date__c,
                cel_origine__c
            FROM account
            WHERE cel_origine__c = 'WEB'
            LIMIT 1
        ];
        System.assertEquals(aAccount2.Firstname, 'Test', 'firstname should not be annonymized for this origin');
        System.assertEquals(aAccount2.cel_PersonEmail__c, 'test2@LVMH.com', 'email address should not be annonymized for this origin');
        System.assertEquals(aAccount2.cel_anonymization_date__c, null, 'Record should not be annonymized for this origin');
    }
}