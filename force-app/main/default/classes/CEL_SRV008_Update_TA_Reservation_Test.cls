/**
 * @description       : 
 * @author            : Ismail Mallek
 * @group             : 
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 17-05-2024
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   23-03-2024   Ismail Mallek   Initial Version
**/
@IsTest
public with sharing class CEL_SRV008_Update_TA_Reservation_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();        
    }

    /**
    * @description 
    * @author Ismail Mallek | 23-03-2024 
    **/
    @IsTest
    public static void testCancelReservationTA_HD_OK() {
        // The following code runs as user 'u'
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannelTA = 'ExpressTestTA';

            CEL_OMS_CustomSettings__c setting = new CEL_OMS_CustomSettings__c();
            setting.cel_enable_reservation__c = true;
            insert setting;

            // TEST CASE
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
                    cel_addr_1_country__c,
                    cel_store_code_Y2__c,
                    cel_store_preferred_communication_lang__c ,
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
        // BEGIN
        Test.startTest();
        String deliveryMethode_SalesChannelHD = 'ExpressTestHD';

        // API MOCK TALEND
        CEL_OMS_Reservation_Mock multiMock = CEL_SRV008_Create_TA_Reservation_Test.createMock();
        Test.setMock(HttpCalloutMock.class, multiMock);

        // Create OrderSummary
        Order order = [SELECT Id FROM Order LIMIT 1];

        // Get Created OrderDeliveryMethod
        OrderDeliveryMethod odmHD = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelHD LIMIT 1];

        // PRODUCTS
        List<Product2> listProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = '10B643BRU.30VL.test'
        ];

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

        // SHIPPING PRODUCT
        Product2 shippingProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = NULL AND ProductCode = :deliveryMethode_SalesChannelHD
        ][0];

        // INSERT OrderItem
        List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odgHd);

        // Create OrderSummary
        order.status = 'Created';
        update order;

        // OrderSummary
        OrderSummary os = [
            SELECT Id, OriginalOrderId, Status, cel_global_delivery_type__c,cel_purchase_store__c
            FROM OrderSummary
            WHERE OriginalOrderId = :order.Id
        ];
        System.assertEquals('MU', os.cel_global_delivery_type__c, 'Global delivery type of OrderSummary should be MU');

        // OrderDeliveryGroupSummary Datas
        List<OrderDeliveryGroupSummary> odgSummaries = CEL_DM005_OrderDeliveryGroupSummary.getDeliveryGroupSummariesByOS(os.Id);
        System.assertEquals(2, odgSummaries.size(), 'Number of OrderDeliveryGroupSummaries should be 2');
        for (OrderDeliveryGroupSummary odgs : odgSummaries) {
        }

        // trigger update of OS for create reservations
        os.Status = CEL_OMS_Constants.status_paymentPending;
        os.cel_payment_journey__c = 'PBL';
        update os;

        OrderPaymentSummary orderPaymentSum = [SELECT Id FROM OrderPaymentSummary LIMIT 1];
        PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSum.Id }).get(0);
        String endpoint = 'callout:CEL_CyberSourcePSP/pts/v2/payments/' + paymentAutoriz.GatewayRefNumber + '/reversals';

        // API MOCK CYBERSOURCE_REVERSAL_AUTHORIZATION
        multiMock.multiMock.setStaticResource(endpoint, 'CEL_CALLOUT_CYBERSOURCE_REVERSAL_AUTHORIZATION_OK');

        // END
        Test.stopTest();

        // Cancel OS
        os.Status = CEL_OMS_Constants.status_canceled;
        update os;

        // get reservations
        List<cel_reservation__c> reservationsList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        // assert that 3 reservation are created
        System.assertEquals(3, reservationsList.size(), '3 Reservations must be created');
        for (cel_reservation__c resa : reservationsList) {
            System.assertEquals(
                CEL_OMS_Constants.RESERVATION_CANCELLED,
                resa.cel_reservation_status__c,
                'Reservation status should be CANCELLED'
            );
        }
    }

    /**
    * @description 
    * @author Ismail Mallek | 23-03-2024 
    **/
    @IsTest
    public static void testCompleteReservationTA_HD_OK() {
        // The following code runs as user 'u'
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannelTA = 'ExpressTestTA';

            CEL_OMS_CustomSettings__c setting = new CEL_OMS_CustomSettings__c();
            setting.cel_enable_reservation__c = true;
            insert setting;

            // TEST CASE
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
            Order order = CEL_OMS_TestDataFactory.insertOrderWithoutAuth(
                a,
                sc,
                deliveryMethode_SalesChannelTA,
                deliveryMethode_SalesChannelTA,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );
        }
        // BEGIN
        Test.startTest();
        String deliveryMethode_SalesChannelHD = 'ExpressTestHD';

        // API MOCK TALEND
        CEL_OMS_Reservation_Mock multiMock = CEL_SRV008_Create_TA_Reservation_Test.createMock();
        Test.setMock(HttpCalloutMock.class, multiMock);

        // get Account
        Account a = [SELECT Id FROM Account LIMIT 1];

        // get Original Order
        Order order = [SELECT Id FROM Order LIMIT 1];

        // Get Created OrderDeliveryMethod
        OrderDeliveryMethod odmHD = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelHD LIMIT 1];

        // PRODUCTS
        List<Product2> listProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = '10B643BRU.30VL.test'
        ];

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

        // SHIPPING PRODUCT
        Product2 shippingProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = NULL AND ProductCode = :deliveryMethode_SalesChannelHD
        ][0];

        // INSERT OrderItem
        List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odgHd);     

        // Create OrderSummary
        order.status = 'Created';
        order.cel_payment_journey__c = 'PBL';
        update order;

        // OrderSummary
        OrderSummary os = [
            SELECT Id, OriginalOrderId, Status, cel_global_delivery_type__c, CurrencyIsoCode,cel_purchase_store__c
            FROM OrderSummary
            WHERE OriginalOrderId = :order.Id
        ];
        System.assertEquals('MU', os.cel_global_delivery_type__c, 'Global delivery type of OrderSummary should be MU');

        // OrderDeliveryGroupSummary Datas
        List<OrderDeliveryGroupSummary> odgSummaries = CEL_DM005_OrderDeliveryGroupSummary.getDeliveryGroupSummariesByOS(os.Id);
        System.assertEquals(2, odgSummaries.size(), 'Number of OrderDeliveryGroupSummaries should be 2');
        for (OrderDeliveryGroupSummary odgs : odgSummaries) {
            // (empty loop)
        }

        // payment group
        PaymentGroup pg = [SELECT Id FROM PaymentGroup WHERE SourceObjectId = :order.Id];
        // payment method
        PaymentMethod pm = [SELECT Id FROM PaymentMethod LIMIT 1];
        // payment gateway
        PaymentGateway pgat = [SELECT Id FROM PaymentGateway LIMIT 1];

        Payment payment = new Payment(
            Amount = 3000,
            ProcessingMode = 'External',
            Status = 'Processed',
            PaymentGroupId = pg.Id,
            AccountId = a.Id,
            PaymentMethodId = pm.Id,
            PaymentGatewayId = pgat.Id,
            EffectiveDate = System.today(),
            CurrencyIsoCode = os.CurrencyIsoCode,           
            GatewayRefNumber = '6576363270216916204951',
            Type = 'Sale'
        );
        insert payment;

        OrderPaymentSummary ops = new OrderPaymentSummary(
            OrderSummaryId = os.Id,
            Type = 'Visa',
            Method = 'Visa - 3271'
        );
        insert ops;

        // insert FO
        FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, os, odmHD);

        os.cel_allocation_done__c = true;
        update os;

        // END          
        Test.stopTest();

        CEL_SRV011_Sale.registerSale(odgSummaries);
        List<FulfillmentOrder> FOs = CEL_DM003_FulfillmentOrder.getByOrderId(orderId);
        FOs[0].Status = CEL_OMS_Constants.status_onHold;
        update FOs[0]; 

        // OrderSummary
        os = [
            SELECT Id, OriginalOrderId, Status, cel_global_delivery_type__c, cel_allocation_done__c
            FROM OrderSummary
            WHERE OriginalOrderId = :order.Id
        ];

        // get OrderDeliveryGroupSummary
        List<OrderDeliveryGroupSummary> odgSums = [
            SELECT Id, OrderDeliveryMethod.cel_delivery_type__c, cel_delivery_point__c, cel_y2_sales_stump__c, cel_y2_sales_number__c
            FROM OrderDeliveryGroupSummary
            WHERE OrderSummaryId = :os.Id
        ];

        // get reservations
        List<cel_reservation__c> reservationsList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);       
        // assert that 3 reservation are created
        System.assertEquals(3, reservationsList.size(), '3 Reservations must be created');
        for (cel_reservation__c resa : reservationsList) {
            System.assertEquals(
                CEL_OMS_Constants.RESERVATION_COMPLETED,
                resa.cel_reservation_status__c,
                'Reservation status should be COMPLETED'
            );
        }
    }
}