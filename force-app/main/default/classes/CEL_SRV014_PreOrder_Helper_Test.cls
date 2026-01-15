/**
 * @description       : 
 * @author            : Ahmed JOUINI
 * @group             : 
 * @last modified on  : 07-04-2025
 * @last modified by  : Ahmed JOUINI 
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   07-04-2025   Ahmed JOUINI   Initial Version
**/
@isTest
public class CEL_SRV014_PreOrder_Helper_Test {
    public final static String PRODUCT_PREORDER_SKU = '2R142152D.35OB.40.test';
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
        // The following code runs as user 'u'
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            Account acc = new Account(
                FirstName = 'CustomerCSC BIS PREORDER',
                LastName = 'Account',
                cel_hierarchy_region__c = 'Americas',
                cel_store_code_Y2__c = 'FR001',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_No_transactions_18Months__c = 10,
                cel_total_sales_18_months__c = 1000000,
                cel_firstname_2__c = 'FN test1',
                cel_segmentation__c = 'PR',
                cel_lastname_2__c = 'LN test1',
                cel_addr_1_line_1__c = 'addr1l14',
                cel_addr_1_line_2__c = 'addr2l24',
                cel_addr_1_zipcode__c = 'zip3l34',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_bis_4@celine.fr.invalid',
                cel_origine__c = 'GNO',
                ownerId = u.id
            );
            insert acc;
            // Get Created OrderDeliveryMethod
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertPreorder(
                acc,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, cel_purchase_store__c, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.debug('cel_purchase_store__c ' + os.cel_purchase_store__c);
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
        }
    }
    @IsTest
    private static void testLinkProrderCampiagnToOrderProduct() {
        Test.startTest();
        cel_pre_order_campaign__c campaign = [SELECT id FROM cel_pre_order_campaign__c WHERE cel_region__c = 'Americas' LIMIT 1];
        // 3 product : 1 preorder , 2 not preorder
        List<OrderItemSummary> orderItems = [SELECT Id, cel_pre_order_campaign__c FROM OrderItemSummary];
        // product preorder
        OrderItemSummary orderItemExpressTestHD = [SELECT Id, cel_pre_order_campaign__c FROM OrderItemSummary WHERE ProductCode = 'ExpressTestHD'];

        Test.stopTest();
        System.assertEquals(orderItems.size(), 3, '3 Products insereted');
        System.assertEquals(campaign.Id, orderItemExpressTestHD.cel_pre_order_campaign__c, 'preorder campaign should be linked to orderItem');
    }

    @IsTest
    private static void testLinkProrderCampiagnToOrderProductKO() {
        Test.startTest();

        list<ProcessException> peList = [
            SELECT id, cel_type__c, Description
            FROM ProcessException
            WHERE cel_type__c = :CEL_OMS_Constants.PREORDER_CAMPAIGN_LINK_PRODUCT
        ];

        Test.stopTest();
        System.debug('peList '+peList);
        System.assertEquals(peList[0].cel_type__c, 'POP', 'Type PE Must Be POP');
        // 2 product ODGS : Preorder mais SKU NOT found in Campaign
        System.assertEquals(peList.size(), 2, '2 Process Exception POA Type should be Created');
    }

    @IsTest
    private static void testUpdateConsumption() {
        Test.startTest();

        cel_pre_order_campaign__c campaign = [
            SELECT id, cel_pre_order_quantity__c, cel_quantity_consumption__c
            FROM cel_pre_order_campaign__c
            WHERE cel_region__c = 'Americas'
            LIMIT 1
        ];

        Test.stopTest();

        System.assertEquals(campaign.cel_quantity_consumption__c, 1, 'consumption PREORDER must be 1');
    }
}