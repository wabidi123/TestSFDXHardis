@isTest
public with sharing class CEL_Batch_KYC_Test {
    @testsetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> accounts = new List<Account>();
            Contact ct1 = new contact(Firstname = 'Test', Lastname = 'test', cel_ext_sale_associate_code__c = 'TEST-KYC');
            Contact ct2 = new contact(Firstname = 'Test', Lastname = 'test', cel_ext_sale_associate_code__c = 'TEST-KYC-Diff');
            insert ct1;
            insert ct2;
            Account anAccount1 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestKYC1',
                Salutation = 'MR',
                cel_ext_account_id__c = 'DIG0001XBB1',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_customer_main_store__c = 'DES01',
                cel_kyc_request__c = 'TEST-KYC',
                cel_segmentation__c = 'FASHC',
                cel_main_sa__c = ct2.id
            );
            accounts.add(anAccount1);

            Account anAccount2 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestKYC2',
                Salutation = 'MR',
                cel_ext_account_id__c = 'DIG0001XBB2',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_customer_main_store__c = 'AUS01',
                cel_kyc_request__c = 'TEST-KYC',
                cel_segmentation__c = 'FASHR',
                cel_main_SA__c = ct1.id,
                cel_know_your_client__c = false
            );
            accounts.add(anAccount2);

            Account anAccount3 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestKYC3',
                Salutation = 'MR',
                cel_ext_account_id__c = 'DIG0001XBB3',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_customer_main_store__c = 'AUS01',
                cel_kyc_request__c = 'TEST-KYC',
                cel_segmentation__c = 'FASHR',
                cel_main_SA__c = ct2.id
            );
            accounts.add(anAccount3);

            Account anAccount4 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestKYC4',
                Salutation = 'MR',
                cel_ext_account_id__c = 'DIG0001XBB4',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_kyc_request__c = 'TEST-KYC',
                cel_segmentation__c = 'FASHC',
                cel_main_sa__c = ct2.id
            );
            accounts.add(anAccount4);

            Account anAccount5 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestKYC5',
                Salutation = 'MR',
                cel_ext_account_id__c = 'DIG0001XBB5',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_kyc_request__c = 'TEST-KYC',
                cel_segmentation__c = 'FASHR',
                cel_main_SA__c = ct1.id,
                cel_know_your_client__c = false
            );
            accounts.add(anAccount5);

            Account anAccount6 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestKYC6',
                Salutation = 'MR',
                cel_ext_account_id__c = 'DIG0001XBB6',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_kyc_request__c = 'TEST-KYC',
                cel_segmentation__c = 'FASHR',
                cel_main_SA__c = ct2.id
            );
            accounts.add(anAccount6);
            insert accounts;
        }
    }

    @istest
    static void TestBatchWithoutStores() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_KYC());
        Test.stopTest();
        Account acc1 = [SELECT id, cel_kyc_request__c FROM Account WHERE cel_ext_account_id__c = 'DIG0001XBB4'];
        Account acc2 = [SELECT id, cel_know_your_client_SA_ID__c, cel_know_your_client__c FROM Account WHERE cel_ext_account_id__c = 'DIG0001XBB5'];
        Account acc3 = [SELECT id, cel_know_your_client__c, cel_know_your_client_SA_ID__c FROM Account WHERE cel_ext_account_id__c = 'DIG0001XBB6'];
        System.assertEquals(null, acc1.cel_kyc_request__c, 'acc1 -- the  kyc request__c must be null');
        System.assertEquals(true, acc2.cel_know_your_client__c, 'acc2 -- kyc must be true !!');
        System.assertEquals('TEST-KYC', acc2.cel_know_your_client_SA_ID__c, 'acc2 -- the kyc sa id must be equal to kyc request !!');
        System.assertEquals(null, acc3.cel_know_your_client_SA_ID__c, 'acc3 -- kyc sa id must stay null !!');
        System.assertEquals(false, acc3.cel_know_your_client__c, 'acc3 -- kyc must stay false !!');
    }

    @istest
    static void TestBatchWithStores() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_KYC(new List<String>{ 'DES01', 'AUS01' }));
        Test.stopTest();
        Account acc1 = [SELECT id, cel_kyc_request__c FROM Account WHERE cel_ext_account_id__c = 'DIG0001XBB1'];
        Account acc2 = [SELECT id, cel_know_your_client_SA_ID__c, cel_know_your_client__c FROM Account WHERE cel_ext_account_id__c = 'DIG0001XBB2'];
        Account acc3 = [SELECT id, cel_know_your_client__c, cel_know_your_client_SA_ID__c FROM Account WHERE cel_ext_account_id__c = 'DIG0001XBB3'];
        System.assertEquals(null, acc1.cel_kyc_request__c, 'acc1 -- the  kyc request__c must be null');
        System.assertEquals(true, acc2.cel_know_your_client__c, 'acc2 -- kyc must be true !!');
        System.assertEquals('TEST-KYC', acc2.cel_know_your_client_SA_ID__c, 'acc2 -- the kyc sa id must be equal to kyc request !!');
        System.assertEquals(null, acc3.cel_know_your_client_SA_ID__c, 'acc3 -- kyc sa id must stay null !!');
        System.assertEquals(false, acc3.cel_know_your_client__c, 'acc3 -- kyc must stay false !!');
    }
}