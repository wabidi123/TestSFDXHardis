@isTest
public class CEL_Batch_Close_Tracking_Line_GNO_Test {
    public final static String STORE_CODE = 'US007';
    public final static String PRODUCT_SKU = 'M01363360.XXXX';

    @testSetup
    static void testSetup() {
        List<cel_tracking_line__c> trackingLines = new List<cel_tracking_line__c>();
        List<Account> accounts = new List<Account>();
        Account account1 = new Account(
            FirstName = 'Customer BIS 1',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'cutomer_bis_1@celine.fr.invalid',
            cel_origine__c = 'GNO'
        );
        accounts.add(account1);
        Account account2 = new Account(
            FirstName = 'Customer BIS 2',
            LastName = 'Account 2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'cutomer_bis_2@celine.fr.invalid',
            cel_origine__c = 'GNO'
        );
        accounts.add(account2);
        Account account3 = new Account(
            FirstName = 'Customer BIS 3',
            LastName = 'Account 3',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'cutomer_bis_3@celine.fr.invalid',
            cel_origine__c = 'GNO'
        );
        accounts.add(account3);
        Account account4 = new Account(
            FirstName = 'Customer BIS 4',
            LastName = 'Account 4',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'cutomer_bis_4@celine.fr.invalid',
            cel_origine__c = 'GNO'
        );
        accounts.add(account4);
        insert accounts;
        Account store1 = new Account(NAME = 'Store BIS 1', RecordTypeID = CEL_Constants.storeRtID, cel_store_code_Y2__c = STORE_CODE);
        insert store1;
        Product2 p2 = new Product2(Name = 'Product 02', cel_product_category__c = 'SHOES', cel_id_sku__c = PRODUCT_SKU);
        insert p2;

        cel_tracking_line__c tr1 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = account1.Id,
            cel_channel__c = 'ECO',
            cel_customer_creation_date__c = Date.today().addDays(-95)
        );
        trackingLines.add(tr1);

        cel_tracking_line__c tr2 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = account2.Id,
            cel_channel__c = 'SIS',
            cel_customer_creation_date__c = Date.today().addDays(-90)
        );
        trackingLines.add(tr2);

        // tr3 should not be closed
        cel_tracking_line__c tr3 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = account3.Id,
            cel_channel__c = 'ECO',
            cel_customer_creation_date__c = Date.today().addDays(-91)
        );
        trackingLines.add(tr3);

        // tr4 should not be closed
        cel_tracking_line__c tr4 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = account4.Id,
            cel_customer_creation_date__c = Date.today().addDays(-91)
        );
        trackingLines.add(tr4);
        insert trackingLines;
    }
    @isTest
    public static void testInsert() {
        List<cel_tracking_line__c> ls = [SELECT Id FROM cel_tracking_line__c];
        System.assertEquals(4, ls.size(), '4 tracking lines should be inserted !!!');
    }
    @isTest
    public static void testBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Close_Tracking_Line_GNO());
        Test.stopTest();
        List<cel_tracking_line__c> ls = [SELECT Id, cel_tracking_status__c FROM cel_tracking_line__c WHERE cel_tracking_status__c = 'AUT'];
        System.assertEquals(2, ls.size(), '2 tracking lines should be closed !!!');
    }
}