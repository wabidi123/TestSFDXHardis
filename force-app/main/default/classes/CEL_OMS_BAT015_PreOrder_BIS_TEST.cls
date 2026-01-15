/**
 * @description       : TEST CLASS FOR Change tracking line sales channel To Empty at campaign expiration
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 12-03-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   07-03-2025   Ahmed JOUINI   Initial Version
 **/

@isTest
public with sharing class CEL_OMS_BAT015_PreOrder_BIS_TEST {
    public final static String STORE_CODE = 'US007';
    public final static String PRODUCT_SKU = 'M01363360.XXXX';

    @TestSetup
    public static void setupData() {
        List<Account> accounts = new List<Account>();

        Account account = new Account(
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
        accounts.add(account);

        Account account2 = new Account(
            FirstName = 'Customer BIS 2',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'cutomer_bis_2@celine.fr.invalid'
        );
        accounts.add(account2);
        insert accounts;

        Product2 product = new Product2(
            Description = 'produit de test',
            Name = 'produit de test',
            ProductCode = '2000J865C.07MR',
            cel_id_sku__c = '2000J865C.07MR.40',
            IsActive = true,
            cel_color_gen_name__c = 'produit de test'
        );
        insert product;

        Schema.Location loc = new Schema.Location(
            Name = 'PARIS VICTOR HUGO',
            LocationType = 'RETAIL',
            ExternalReference = 'WEU01B',
            cel_store_status__c = 'OPEN',
            cel_store_external_reference__c = 'WEU01'
        );
        insert loc;

        cel_pre_order_campaign__c preOrderCampaign = new cel_pre_order_campaign__c(
            cel_product__c = product.Id,
            cel_region__c = 'Americas',
            cel_external_reference_anaplan__c = 'test',
            cel_status__c = 'CREATED',
            cel_collection__c = 'test',
            cel_sales_channel__c = 'ECOMMERCE',
            cel_stock_zone__c = 'EUECO',
            cel_default_stock_location__c = loc.Id,
            cel_start_date__c = Date.today().addDays(-10), // Commencée il y a 10 jours
            cel_end_date__c = Date.today().addDays(-5), // Terminée il y a 5 jours
            cel_delivery_date__c = Date.today(),
            cel_pre_order_quantity__c = 50,
            cel_quantity_consumption__c = 10,
            cel_algo_quota_id__c = 234,
            cel_algo_initialization_status__c = 'EXPORTED'
        );
        insert preOrderCampaign;
        // Créer des tracking lines associées avec cel_channel__c = 'SPO' et cel_tracking_status = 'ACT'
        List<cel_tracking_line__c> trackingLines = new List<cel_tracking_line__c>();

        cel_tracking_line__c tr1 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = account.Id,
            cel_channel__c = 'SPO',
            cel_tracking_status__c = 'ALE',
            cel_pre_order_campaign__c = preOrderCampaign.Id
        );
        trackingLines.add(tr1);

        cel_tracking_line__c tr2 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = account2.Id,
            cel_channel__c = 'SPO',
            cel_tracking_status__c = 'ACT',
            cel_pre_order_campaign__c = preOrderCampaign.Id
        );
        trackingLines.add(tr2);
        cel_tracking_line__c tr3 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = 'M01363360.ZZZZ',
            cel_customer__c = account.Id,
            cel_channel__c = 'SPO',
            cel_tracking_status__c = 'CLS',
            cel_pre_order_campaign__c = preOrderCampaign.Id
        );
        trackingLines.add(tr3);
        insert trackingLines;
    }

    @isTest
    static void testChangeTrackingLineChannelToEmtyOK() {
        List<cel_tracking_line__c> beforeBatch = [
            SELECT Id, cel_channel__c
            FROM cel_tracking_line__c
            WHERE cel_channel__c = 'SPO'
        ];
        System.assertEquals(3, beforeBatch.size());

        Test.startTest();
        Database.executeBatch(new CEL_OMS_BAT015_PreOrder_BIS());
        Test.stopTest();

        List<cel_tracking_line__c> afterBatch = [
            SELECT Id, cel_channel__c
            FROM cel_tracking_line__c
            WHERE cel_tracking_status__c IN ('ACT', 'ALE')
        ];
        System.assertEquals(2, afterBatch.size());


        for (cel_tracking_line__c tracking : afterBatch) {
            System.assertEquals(null, tracking.cel_channel__c);
        }
    }

    @isTest
    static void testChangeTrackingLineChannelToEmtyKO() {
        List<cel_tracking_line__c> beforeBatch = [
            SELECT Id, cel_channel__c
            FROM cel_tracking_line__c
            WHERE cel_channel__c = 'SPO'
        ];
        System.assertEquals(3, beforeBatch.size());

        Test.startTest();
        Database.executeBatch(new CEL_OMS_BAT015_PreOrder_BIS());
        Test.stopTest();

        List<cel_tracking_line__c> afterBatch2 = [
            SELECT Id, cel_channel__c
            FROM cel_tracking_line__c
            WHERE cel_tracking_status__c = 'CLS'
        ];

        for (cel_tracking_line__c tracking : afterBatch2) {
            System.assertNotEquals(null, tracking.cel_channel__c);
        }
    }
}