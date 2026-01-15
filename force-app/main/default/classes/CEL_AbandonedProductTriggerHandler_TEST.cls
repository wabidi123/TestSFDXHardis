@isTest
public class CEL_AbandonedProductTriggerHandler_TEST {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> accounts = new List<Account>();
            List<Product2> products = new List<Product2>();
            List<cel_abandoned_product__c> abandProds = new List<cel_abandoned_product__c>();
            List<cel_transaction__c> transactions = new List<cel_transaction__c>();
            List<cel_Transaction_Line__c> transactionLines = new List<cel_Transaction_Line__c>();

            Account aCustomer = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont',
                LastName = 'Test',
                cel_ext_account_id__c = 'DIG0001XBB'
            );
            Account aStore = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'a test store', cel_store_code_Y2__c = 'TNW01');
            accounts.add(aCustomer);
            accounts.add(aStore);
            insert accounts;
            Product2 aProduct = new Product2(Name = 'Abandoned product', cel_id_sku__c = 'SKUX0001', cel_color_gen_code__c = 'SKUX0001.C1');
            Product2 aProductNC = new Product2(Name = 'Abandoned product NC', cel_id_sku__c = 'SKUX0002', cel_color_gen_code__c = 'SKUX0002.C2');
            products.add(aProduct);
            products.add(aProductNC);
            insert products;
            cel_abandoned_product__c anAbandonnedProduct = new cel_abandoned_product__c(
                cel_store_id__c = aStore.Id,
                cel_customer_id__c = aCustomer.Id,
                cel_abandon_product_date__c = DateTime.now(),
                cel_sku_code__c = 'SKUX0001'
            );
            abandProds.add(anAbandonnedProduct);
            cel_abandoned_product__c anAbandonnedProductNC = new cel_abandoned_product__c(
                cel_store_id__c = aStore.Id,
                cel_customer_id__c = aCustomer.Id,
                cel_abandon_product_date__c = DateTime.now(),
                cel_sku_code__c = 'SKUX0002'
            );
            abandProds.add(anAbandonnedProductNC);
            insert abandProds;
            cel_Transaction__c aTransaction = new cel_Transaction__c(
                cel_AccountId__c = aCustomer.id,
                cel_transaction_real_date__c = datetime.now().addhours(24),
                cel_store__c = aStore.id
            );
            transactions.add(aTransaction);
            cel_Transaction__c aTransactionNC = new cel_Transaction__c(
                cel_AccountId__c = aCustomer.id,
                cel_transaction_real_date__c = datetime.now().addDays(91),
                cel_store__c = aStore.id
            );
            transactions.add(aTransactionNC);
            insert transactions;
            cel_Transaction_Line__c aTransactionLine = new cel_Transaction_Line__c(
                Name = 'Abandoned product transacion',
                cel_transaction__c = aTransaction.id,
                cel_Product2Id__c = aProduct.id
            );
            transactionLines.add(aTransactionLine);
            cel_Transaction_Line__c aTransactionLineNC = new cel_Transaction_Line__c(
                Name = 'Abandoned product transacion NC',
                cel_transaction__c = aTransactionNC.id,
                cel_Product2Id__c = aProductNC.id
            );
            transactionLines.add(aTransactionLineNC);
            insert transactionLines;
        }
    }
    @isTest
    static void testExternalId() {
        Product2 aProduct = [SELECT Id FROM Product2 WHERE Name = 'Abandoned product' LIMIT 1];
        Product2 aProductNC = [SELECT Id FROM Product2 WHERE Name = 'Abandoned product NC' LIMIT 1];
        cel_abandoned_product__c anAbandonnedProduct = [
            SELECT
                Id,
                cel_store_id__c,
                cel_store_id__r.cel_store_code_Y2__c,
                cel_customer_id__c,
                cel_customer_id__r.cel_ext_account_id__c,
                cel_abandon_product_date__c,
                cel_transaction_line_id__c,
                cel_sku_code__c,
                cel_converted__c,
                cel_external_id__c,
                cel_product_id__c
            FROM cel_abandoned_product__c
            WHERE cel_sku_code__c = 'SKUX0001'
            LIMIT 1
        ];
        cel_abandoned_product__c anAbandonnedProductNC = [
            SELECT
                Id,
                cel_store_id__c,
                cel_store_id__r.cel_store_code_Y2__c,
                cel_customer_id__c,
                cel_customer_id__r.cel_ext_account_id__c,
                cel_abandon_product_date__c,
                cel_transaction_line_id__c,
                cel_sku_code__c,
                cel_converted__c,
                cel_external_id__c,
                cel_product_id__c
            FROM cel_abandoned_product__c
            WHERE cel_sku_code__c = 'SKUX0002'
            LIMIT 1
        ];
        cel_Transaction_Line__c aTransactionLine = [SELECT Id FROM cel_Transaction_Line__c WHERE Name = 'Abandoned product transacion' LIMIT 1];
        System.assertequals(
            anAbandonnedProduct.cel_external_id__c,
            String.join(
                new List<String>{
                    anAbandonnedProduct.cel_customer_id__r.cel_ext_account_id__c,
                    anAbandonnedProduct.cel_store_id__r.cel_store_code_Y2__c,
                    anAbandonnedProduct.cel_abandon_product_date__c.format('yyyy-MM-ddHH:mm:ss', 'Europe/Paris'),
                    anAbandonnedProduct.cel_sku_code__c
                },
                '_'
            ),
            'External ID should be equal to contact (Customer cegid, store code y2, product date, sku) !!!'
        );
        System.assertequals(aProduct.Id, anAbandonnedProduct.cel_product_id__c, 'Both ids (product and abandoned product id) should be equals !!!');
        System.assertequals(aTransactionLine.Id, anAbandonnedProduct.cel_transaction_line_id__c, 'Both ids should be equals !!!');
        System.assertequals(true, anAbandonnedProduct.cel_converted__c, 'Converted should be true !!!');
        System.assertequals(
            aProductNC.Id,
            anAbandonnedProductNC.cel_product_id__c,
            'Both ids (product and abandoned product id) should be equals !!!'
        );
        System.assertequals(
            aProductNC.Id,
            anAbandonnedProductNC.cel_product_id__c,
            'Both ids (product and abandoned product id) should be equals !!!'
        );
        Assert.isNull(anAbandonnedProductNC.cel_transaction_line_id__c, 'Transaction line id should be null !!!');
        Assert.isFalse(anAbandonnedProductNC.cel_converted__c, 'Converted should be false !!!');
    }
}