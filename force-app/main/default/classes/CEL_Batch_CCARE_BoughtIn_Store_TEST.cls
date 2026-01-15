@isTest
public class CEL_Batch_CCARE_BoughtIn_Store_TEST {
    @testSetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> accounts = new List<Account>();
            List<cel_Transaction_Line__c> transactionLines = new List<cel_Transaction_Line__c>();

            Account aCustomer = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont',
                LastName = 'Test',
                cel_ext_account_id__c = 'DIG00000CC'
            );
            Account aStore = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                name = 'France store',
                cel_addr_1_country__c = 'FRA',
                cel_store_code_Y2__c = 'FR001'
            );
            accounts.add(aCustomer);
            accounts.add(aStore);
            insert accounts;

            product2 prod1 = new product2(
                Name = 'prod1',
                cel_activity_code__c = '3',
                cel_activity_name__c = 'Shoes',
                cel_sub_activity_code__c = '4C'
            );
            insert prod1;
            Contact ct = new contact(Firstname = 'Test', Lastname = 'test', cel_ext_sale_associate_code__c = 'TEST.DUE');
            insert ct;

            cel_Transaction__c aTransaction = new cel_Transaction__c(
                cel_transaction_type__c = 'SAM',
                cel_AccountId__c = aCustomer.id,
                cel_store__c = aStore.id,
                cel_transaction_real_date__c = date.today().addDays(-1),
                cel_transaction_accounting_date__c = System.Today(),
                RecordTypeId = CEL_Constants.salesMovementRtID
            );
            insert aTransaction;

            cel_Transaction_Line__c aTransactionLine1 = new cel_Transaction_Line__c(
                Name = 'TL1',
                cel_transaction__c = aTransaction.id,
                cel_Product2Id__c = prod1.id,
                cel_sale_associate__c = ct.id,
                cel_net_value_local_tax_inc_eur__c = 100
            );
            insert aTransactionLine1;

            Case case1 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = prod1.id,
                Origin = 'CLI',
                cel_ccare_claim_status__c = 'CLAAT',
                AccountId = aCustomer.id,
                cel_ccare_purchase_date__c = System.Today()
            );
            insert case1;
            case1.cel_ccare_claim_status__c = 'CLDTC';
            update case1;
        }
    }

    @istest
    static void TestBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_CCARE_BoughtIn_Store());
        Test.stopTest();
        Case caseCcare = [
            SELECT id, cel_ccare_bought_in__c, CreatedDate, cel_ccare_claim_status__c, cel_product__r.Id
            FROM Case
            WHERE Origin = 'CLI'
            LIMIT 1
        ];
        cel_Transaction__c tr = [SELECT Id, cel_store__c FROM cel_Transaction__c LIMIT 1];
        System.assertEquals(
            tr.cel_store__c,
            caseCcare.cel_ccare_bought_in__c,
            'the Case cel_ccare_bought_in__c should have same store id as the transaction'
        );
    }
}