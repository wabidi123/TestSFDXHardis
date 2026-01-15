/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 18-02-2025
 * @last modified by  : Quentin Debauaudringhien
* @ticket CELOMS-1850 [PRE ORDER][LOT 1] : create PE for PRE ORDER process
 **/

@IsTest
public with sharing class CEL_OMS_BAT014_Close_PreOrder_TEST {
    @TestSetup
    public static void setupData() {
        // CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();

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
            cel_external_reference_anaplan__c = 'Campaign_test',
            cel_status__c = 'VALIDATED',
            cel_collection__c = 'Collection_test',
            cel_product__c = product.Id,
            cel_sales_channel__c = 'ECOMMERCE',
            cel_stock_zone__c = 'EUECO',
            cel_region__c = 'Americas',
            cel_default_stock_location__c = loc.Id,
            cel_start_date__c = Date.today().addDays(-10),
            cel_end_date__c = Date.today().addDays(-1),
            cel_delivery_date__c = Date.today().addDays(20),
            cel_pre_order_quantity__c = 40,
            cel_algo_initialization_status__c = 'EXPORTED',
            cel_algo_quota_id__c = 207
        );
        insert preOrderCampaign;
    }

    @IsTest
    public static void Test_preOrder_Close_OK() {
        // Run the batch
        Test.startTest();
        // API MOCK
        Test.setMock(HttpCalloutMock.class, createMock());

        Database.executeBatch(new CEL_OMS_BAT014_Close_PreOrder());
        Test.stopTest();

        cel_pre_order_campaign__c preOrderCampaignUpdated = [
            SELECT cel_algo_initialization_status__c, cel_status__c
            FROM cel_pre_order_campaign__c
            WHERE cel_external_reference_anaplan__c = 'Campaign_test'
            LIMIT 1
        ];

        System.assertEquals(
            CEL_OMS_Constants.COMPLETED,
            preOrderCampaignUpdated.cel_algo_initialization_status__c,
            'algo init status should be COMPLETED'
        );
        System.assertEquals(CEL_OMS_Constants.CLOSED, preOrderCampaignUpdated.cel_status__c, 'PreOrder Status should be CLOSED');
    }

    @IsTest
    public static void Test_preOrder_Close_KO() {
        // Run the batch
        Test.startTest();
        // API MOCK
        Test.setMock(HttpCalloutMock.class, createMockKO());

        Database.executeBatch(new CEL_OMS_BAT014_Close_PreOrder());
        Test.stopTest();

        cel_pre_order_campaign__c preOrderCampaignUpdated = [
            SELECT Id,cel_algo_initialization_status__c, cel_status__c
            FROM cel_pre_order_campaign__c
            WHERE cel_external_reference_anaplan__c = 'Campaign_test'
            LIMIT 1
        ];     
        List<ProcessException> pe = CEL_DM009_ProcessExcept.getPE_ByPreOrderIdAndType(
            preOrderCampaignUpdated.Id,
            CEL_OMS_Constants.ALGO_CLOSING_PREORDER_PE_TYPE
        );

        System.assertEquals('ERROR', preOrderCampaignUpdated.cel_algo_initialization_status__c, 'algo init status should be Error');
        System.assertEquals(CEL_OMS_Constants.CLOSED, preOrderCampaignUpdated.cel_status__c, 'PreOrder Status should be CLOSED');
        System.assertEquals(1, pe.size(), 'a Prcess Exception should be created');

    }

    public static MultiStaticResourceCalloutMock createMock() {
        // API MOCK
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource(
            'callout:CEL_Algo_2/algo/api/v3/fictiveStock/WEU01/2000J865C.07MR.40?quantity=0',
            'CEL_CALLOUT_ALGO_INIT_STOCK_OK'
        );
        multimock.setStaticResource('callout:CEL_Algo_2/algo/api/v3/external/quota/207', 'CEL_CALLOUT_ALGO_QUOTA_OK');
        multimock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        multimock.setHeader('Content-Type', 'application/json');
        return multimock;
    }

    public static MultiStaticResourceCalloutMock createMockKO() {
        // API MOCK
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource('callout:CEL_Algo_2/algo/api/v3/fictiveStock/WEU01/bad_sku?quantity=0', 'CEL_CALLOUT_ALGO_INIT_STOCK_OK');
        multimock.setStaticResource('callout:CEL_Algo_2/algo/api/v3/external/quota/207', 'CEL_CALLOUT_ALGO_QUOTA_OK');
        multimock.setStatusCode(CEL_HTTP_Utils.StatusCode_SERVER_ERROR);
        multimock.setHeader('Content-Type', 'application/json');
        return multimock;
    }
}