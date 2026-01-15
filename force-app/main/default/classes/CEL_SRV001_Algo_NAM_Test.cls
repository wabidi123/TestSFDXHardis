/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 20-06-2025
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   21-05-2024   Ismail Mallek   Initial Version
 **/
@IsTest
public with sharing class CEL_SRV001_Algo_NAM_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas('CAD');
    }

    @IsTest
    private static void testAllocation_transfer_HD() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_TRANSFER_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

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
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrderAdyen(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK,
                'CAD'
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
            // Request Body
            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryHD_small
            );

            //END
            Test.stopTest();

            FulfillmentOrder foUpdated = [SELECT Id, Status FROM Fulfillmentorder WHERE OrderSummaryId = :os.Id LIMIT 1];
            List<cel_transfer_fulfillment_order__c> tfo = [
                SELECT Id, cel_status__c, CurrencyIsoCode
                FROM cel_transfer_fulfillment_order__c
                WHERE cel_parent_fulfillment__c = :fo.Id
            ];

            System.assertNotEquals(null, tfo, 'tfo should not be null');

            System.assertNotEquals(null, tfo, 'tfo should not be null');
            for (cel_transfer_fulfillment_order__c transfer : tfo) {
                System.assertEquals('CAD', transfer.CurrencyIsoCode, 'TransferFulfillmentOrder currency code must be CAD');
            }
        }
    }

    @IsTest
    private static void testAllocation_transfert_CC() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_TRANSFER_CC_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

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
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrderAdyen(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK,
                'CAD'
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            OrderDeliveryGroupSummary odgs = [
                SELECT Id, cel_delivery_point__c, OrderSummaryId
                FROM OrderDeliveryGroupSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];

            Schema.Location loc = [SELECT Id, ExternalReference FROM Location WHERE ExternalReference = 'YOUPI' LIMIT 1];
            odgs.cel_delivery_point__c = loc.Id;
            update odgs;
            // Request Body

            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryCC_small
            );

            //END
            Test.stopTest();

            FulfillmentOrder foUpdated = [SELECT Id, Status FROM Fulfillmentorder WHERE OrderSummaryId = :os.Id LIMIT 1];
            List<cel_transfer_fulfillment_order__c> tfo = [
                SELECT Id, cel_status__c, CurrencyIsoCode
                FROM cel_transfer_fulfillment_order__c
                WHERE cel_parent_fulfillment__c = :fo.Id
            ];

            System.assertNotEquals(null, tfo, 'tfo should not be null');
            for (cel_transfer_fulfillment_order__c transfer : tfo) {
                System.assertEquals('CAD', transfer.CurrencyIsoCode, 'TransferFulfillmentOrder currency code must be CAD');
            }
        }
    }

    @IsTest
    private static void testAllocation_Reservation_HD() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            CEL_OMS_CustomSettings__c setting = new CEL_OMS_CustomSettings__c();
            setting.cel_enable_reservation__c = true;
            insert setting;
            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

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
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK,
                'CAD'
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            orderSum.Status = CEL_OMS_Constants.status_paymentPending;
            orderSum.cel_payment_journey__c = CEL_OMS_Constants.PAYMENT_JOURNEY_PBL;
            update orderSum;

            //END
            Test.stopTest();

            List<cel_reservation__c> reservations = CEL_DM016_Reservation.getByOrderSummaryId(orderSum.Id);

            List<cel_reservation_line_item__c> listReservLineItems = [
                SELECT ID, cel_reservation_line_number__c, cel_reservation__c, cel_order_product_summary__c
                FROM cel_reservation_line_item__c
                WHERE cel_reservation__c IN :reservations
            ];

            System.assertEquals(2, reservations.size(), 'Reservations must be created');
            System.assertEquals(2, listReservLineItems.size(), 'ReservationLineItems must be created');
            for (cel_reservation__c reservation : reservations) {
                System.assertEquals('CAD', reservation.CurrencyIsoCode, 'Reservation currency code must be CAD');
            }
        }
    }

    @IsTest
    private static void testAllocation_Reservation_CC() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';

            CEL_OMS_CustomSettings__c setting = new CEL_OMS_CustomSettings__c();
            setting.cel_enable_reservation__c = true;
            insert setting;
            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_CC_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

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
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK,
                'CAD'
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            OrderDeliveryGroupSummary odgs = [
                SELECT Id, cel_delivery_point__c, OrderSummaryId
                FROM OrderDeliveryGroupSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];

            Schema.Location loc = [SELECT Id, ExternalReference FROM Location WHERE ExternalReference = 'YOUPI' LIMIT 1];
            odgs.cel_delivery_point__c = loc.Id;
            update odgs;

            orderSum.Status = CEL_OMS_Constants.status_paymentPending;
            orderSum.cel_payment_journey__c = CEL_OMS_Constants.PAYMENT_JOURNEY_PBL;
            update orderSum;

            //END
            Test.stopTest();

            List<cel_reservation__c> reservations = CEL_DM016_Reservation.getByOrderSummaryId(orderSum.Id);

            List<cel_reservation_line_item__c> listReservLineItems = [
                SELECT ID, cel_reservation_line_number__c, cel_reservation__c, cel_order_product_summary__c
                FROM cel_reservation_line_item__c
                WHERE cel_reservation__c IN :reservations
            ];

            System.assertEquals(2, reservations.size(), 'Reservations must be created');
            System.assertEquals(2, listReservLineItems.size(), 'ReservationLineItems must be created');
            for (cel_reservation__c reservation : reservations) {
                System.assertEquals('CAD', reservation.CurrencyIsoCode, 'Reservation currency code must be CAD');
            }
        }
    }
}