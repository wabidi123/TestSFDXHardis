/**
 * @description       : this test used for the case of Global Delivery Type is TA
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 08-02-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   08-02-2024   Ismail Mallek   Initial Version
 **/
@IsTest
public with sharing class CEL_SRV011_TakeAway_delivery_type_Test {
    /**
     * @description
     * @author Ismail Mallek | 08-02-2024
     **/
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
            Account acc = new Account(
            FirstName = 'Antoine',
            LastName = 'Richard',
            PersonEmail = 'antoine.richard@celine.fr',
            BillingStreet = '15 rue Vivienne',
            BillingCity = 'Paris',
            BillingPostalCode = '75002',
            BillingState = '',
            BillingCountry = 'FR',
            Phone = '0658745635',
            cel_store_code_Y2__c='FR001',
            cel_store_email__c='ahmed@test.com'
        );
        insert acc;

        // The following code runs as user 'u'
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannelTA = 'ExpressTestTA';

            //TEST CASE
            Account a = [
                SELECT
                    id,
                    FirstName,
                    LastName,
                    RecordTypeID,
                    OwnerId,
                    cel_firstname_local_2__c,
                    cel_lastname_local_2__c,
                    PersonEmail,
                    cel_total_sales_12_months__c,
                    BillingStreet,
                    BillingCity,
                    BillingPostalCode,
                    BillingState,
                    BillingCountry,
                    Phone
                FROM Account
                LIMIT 1
            ];
            // Get Created OrderDeliveryMethod
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelTA LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannelTA,
                deliveryMethode_SalesChannelTA,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );
        }
    }

    /**
     * @description Test if Sale registration is succeeded
     * @author Ismail Mallek | 08-02-2024
     **/
    @IsTest
    private static void test_Export_TA_Sale_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();

        //API MOCK TALED
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
        mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        mock.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock);

        // Create OrderSummary
        Order order = [SELECT Id FROM Order LIMIT 1];
        order.status = 'Created';
        update order;

        //OrderSummary
        OrderSummary os = [SELECT Id, OriginalOrderId, Status, cel_global_delivery_type__c FROM OrderSummary WHERE OriginalOrderId = :order.Id];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
        System.assertEquals(
            CEL_OMS_Constants.DELIVERY_TA_SMALL,
            os.cel_global_delivery_type__c,
            'Global delivery type of OrderSummary should be TA'
        );
        //OrderDeliveryGroupSummary Datas
        List<OrderDeliveryGroupSummary> odgSummaries = [
            SELECT Id, OrderDeliveryMethod.cel_delivery_type__c
            FROM OrderDeliveryGroupSummary
            WHERE OrderSummaryId = :os.Id
        ];
        System.assertEquals(1, odgSummaries.size(), 'Number of OrderDeliveryGroupSummaries should be 1');
        System.assertEquals(
            CEL_OMS_Constants.DELIVERY_TA_SMALL,
            odgSummaries[0].OrderDeliveryMethod.cel_delivery_type__c,
            'Delivery type of OrderDeliveryGroupSummaries should be TA'
        );

        //END
        Test.stopTest();

        // OrderDeliveryGroupSummary Datas
        OrderDeliveryGroupSummary odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsTakeAwayByOS(os.Id);
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
        // Order Datas
        Order updatedOrder = CEL_DM011_Order.getByIds(new Set<Id>{ odgs.OrderSummary.OriginalOrderId })[0];

        // Request Body
        List<OrderItemSummary> orderProductSummaries = CEL_DM012_OrderItemSummary.getByOrderDeliveryGroupSummaryIds(new Set<Id>{ odgs.Id });
        CEL_WRP013_TalendRegisterSaleReq registerSaleRequestWR = CEL_EM006_Sale.buildRegisterSaleRequest(odgs, orderProductSummaries);

        //Talend Response OK
        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_TALEND_REGISTER_SALE_OK'];
        CEL_WRP013_TalendRegisterSaleResp responseWrpOK = CEL_WRP013_TalendRegisterSaleResp.parse(sr.Body.toString());

        System.assertEquals(String.valueOf(responseWrpOK.stump), odgs.cel_y2_sales_stump__c, 'cel_y2_sales_stump__c should be filled');
        System.assertEquals(String.valueOf(responseWrpOK.cel_number), odgs.cel_y2_sales_number__c, 'cel_y2_sales_number__c should be filled');
        System.assertEquals(CEL_OMS_Constants.STATUS_DELIVERED, orderSum.Status, 'OrderSummary Status should be Delivered');
        System.assertEquals(CEL_OMS_Constants.STATUS_DELIVERED, updatedOrder.Status, 'Original Order Status should be Delivered');

        System.assertNotEquals(null, registerSaleRequestWR, 'request wrapper should not be null');
        System.assertNotEquals(null, registerSaleRequestWR.salePayment, 'salePayment should not be null');
        System.assertNotEquals(null, registerSaleRequestWR.saleLine, 'saleLine should not be null');
        System.assertEquals('CREDIT_CARD', registerSaleRequestWR.salePayment[0].methodName, 'saleLine should be CREDIT_CARD');
        System.assertEquals('Visa', registerSaleRequestWR.salePayment[0].cardType, 'cardType should be VISA');
        System.assertEquals(2, registerSaleRequestWR.saleLine.size(), 'saleLine size should be 2');
    }
}