/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 23-03-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   23-03-2024   Ismail Mallek   Initial Version
 **/
@IsTest
public with sharing class CEL_SRV008_Create_TA_Reservation_Test {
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

            CEL_OMS_CustomSettings__c setting = new CEL_OMS_CustomSettings__c();
            setting.cel_enable_reservation__c = true;
            insert setting;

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
     * @description
     * @author Ismail Mallek | 23-03-2024
     **/
    @IsTest
    public static void testCreateReservationTA_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();

        //API MOCK TALEND
        CEL_OMS_Reservation_Mock multiMock = createMock();
        Test.setMock(HttpCalloutMock.class, multiMock);

        // Create OrderSummary
        Order order = [SELECT Id FROM Order LIMIT 1];
        order.status = 'Created';
        update order;

        //OrderSummary
        OrderSummary os = [
            SELECT Id, OriginalOrderId, Status, cel_global_delivery_type__c, cel_allocation_done__c
            FROM OrderSummary
            WHERE OriginalOrderId = :order.Id
        ];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
        System.assertEquals(CEL_OMS_Constants.DELIVERY_TA_SMALL, os.cel_global_delivery_type__c, 'Global delivery type of OrderSummary should be TA');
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

        os.Status = CEL_OMS_Constants.status_paymentPending;
        os.cel_payment_journey__c = 'PBL';
        update os;

        //END
        Test.stopTest();
        // get Reservation
        List<cel_reservation__c> reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);
        // get OrderDeliveryGroupSummary
        String deliveryTypeTA = CEL_OMS_Constants.DELIVERY_TA_SMALL;
        OrderDeliveryGroupSummary odgSummary = [
            SELECT Id, OrderDeliveryMethod.cel_delivery_type__c, cel_delivery_point__c
            FROM OrderDeliveryGroupSummary
            WHERE OrderSummaryId = :os.Id AND OrderDeliveryMethod.cel_delivery_type__c = :deliveryTypeTA
            LIMIT 1
        ];

        // assert that reservation is created & has the same deliveryPoint as OrderDeliveryGroupSummary
        System.assertEquals(1, reservationList.size(), 'Reservations must be created');
        System.assertEquals(
            odgSummary.cel_delivery_point__c,
            reservationList.get(0).cel_location__c,
            'Reservation deliveryPoint should be the same as OrderDeliveryGroupSummary deliveryPoint'
        );
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_EXPORTED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should be EXPORTED'
        );
        System.assertEquals('ACTIVE', reservationList.get(0).cel_reservation_status_algo__c, 'Reservation status algo should be ACTIVE');
        System.assertEquals('ACTIVE', reservationList.get(0).cel_reservation_status_Y2__c, 'Reservation status Y2 should be ACTIVE');
    }

    /**
     * @description
     * @author Ismail Mallek | 23-03-2024
     **/
    @IsTest
    public static void testCreateReservationTA_HD_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();
        String deliveryMethode_SalesChannelHD = 'ExpressTestHD';

        //API MOCK TALEND
        CEL_OMS_Reservation_Mock multiMock = createMock();
        Test.setMock(HttpCalloutMock.class, multiMock);

        // Create OrderSummary
        Order order = [SELECT Id FROM Order LIMIT 1];

        // Get Created OrderDeliveryMethod
        OrderDeliveryMethod odmHD = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelHD LIMIT 1];

        // PRODUCTS
        List<Product2> listProduct = [SELECT Id, cel_color_gen_name__c FROM Product2 WHERE cel_id_sku__c = '10B643BRU.30VL.test'];

        String orderId = String.valueOf(order.Id);
        Schema.location loc = new Schema.Location(
            Name = 'PARIS VICTOR HUGO X',
            LocationType = 'RETAIL',
            ExternalReference = 'TEST2',
            cel_store_status__c = 'OPEN',
            cel_store_external_reference__c = 'TEST2'
        );
        insert loc;

        OrderDeliveryGroup odgHd = new OrderDeliveryGroup(
            EmailAddress = 'antoine.richard@celine.fr',
            DeliverToCity = 'Paris',
            DeliverToCountry = 'FR',
            DeliverToName = 'Antoine Richard',
            DeliverToPostalCode = '75002',
            DeliverToState = '',
            DeliverToStreet = '10 rue Charls',
            PhoneNumber = '0658745635',
            OrderDeliveryMethodId = odmHD.Id,
            OrderId = orderId,
            cel_delivery_point__c = loc.Id
        );
        insert odgHd;

        String odgHdId = String.valueOf(odgHd.Id);

        OrderItem orderItem1 = new OrderItem(
            Description = listProduct.get(0).cel_color_gen_name__c,
            Type = 'Order Product',
            Quantity = 1,
            TotalLineAmount = 100,
            LineNumber = 1,
            UnitPrice = 100,
            ListPrice = 100,
            OrderId = orderId,
            OrderDeliveryGroupId = odgHdId,
            Product2Id = listProduct.get(0).Id
        );

        // SHIPPING PRODUCT
        Product2 shippingProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = NULL AND ProductCode = :deliveryMethode_SalesChannelHD
        ][0];

        //INSERT OrderItem
        List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odgHd);

        // Create OrderSummary
        order.status = 'Created';
        update order;

        //OrderSummary
        OrderSummary os = [SELECT Id, OriginalOrderId, Status, cel_global_delivery_type__c FROM OrderSummary WHERE OriginalOrderId = :order.Id];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
        System.assertEquals('MU', os.cel_global_delivery_type__c, 'Global delivery type of OrderSummary should be MU');
        //OrderDeliveryGroupSummary Datas
        List<OrderDeliveryGroupSummary> odgSummaries = CEL_DM005_OrderDeliveryGroupSummary.getDeliveryGroupSummariesByOS(os.Id);
        System.assertEquals(2, odgSummaries.size(), 'Number of OrderDeliveryGroupSummaries should be 2');

        // trigger update of OS
        os.Status = CEL_OMS_Constants.status_paymentPending;
        os.cel_payment_journey__c = 'PBL';
        update os;
        //END
        Test.stopTest();
        List<cel_reservation__c> reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        // assert that 3 reservation are created
        System.assertEquals(3, reservationList.size(), '3 Reservations must be created');
        for (cel_reservation__c resa : reservationList) {
            System.assertEquals(CEL_OMS_Constants.RESERVATION_EXPORTED, resa.cel_reservation_status__c, 'Reservation status should be EXPORTED');
            System.assertEquals('ACTIVE', resa.cel_reservation_status_algo__c, 'Reservation status algo should be ACTIVE');
            System.assertEquals('ACTIVE', resa.cel_reservation_status_Y2__c, 'Reservation status Y2 should be ACTIVE');
        }
    }

    public static CEL_OMS_Reservation_Mock createMock() {
        // API MOCK
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource('callout:CEL_Algo/algo/api/v3/allocations/calculate-homedelivery', 'CEL_CALLOUT_ALGO_ALLOCATION_OK');
        multimock.setStaticResource('callout:Cel_Talend/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/sale/oms/create', 'CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
        multimock.setStaticResource('callout:Cel_Talend/sale/oms/update', 'CEL_CALLOUT_TALEND_EMPTY_BODY_RESPONSE');
        multimock.setStaticResource('callout:Cel_Talend/reservation/oms/create', 'CEL_CALLOUT_TALEND_EXPORT_RESERVATION_OK');

        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/sale/oms/create', 'CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/sale/oms/update', 'CEL_CALLOUT_TALEND_EMPTY_BODY_RESPONSE');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/reservation/oms/create', 'CEL_CALLOUT_TALEND_EXPORT_RESERVATION_OK');
        multimock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        multimock.setHeader('Content-Type', 'application/json');

        CEL_OMS_Reservation_Mock rsMock = new CEL_OMS_Reservation_Mock();
        rsMock.setMultiStaticResourceCalloutMock(multimock);
        return rsMock;
    }
}