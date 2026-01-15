/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 20-06-2025
 **/
@IsTest
public with sharing class CEL_SRV001_Algo_Test {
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
    }

    @IsTest
    private static void testAllocation_HD() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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
                CEL_OMS_TestDataFactory.status_OK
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
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryHD_small
            );

            //END
            Test.stopTest();

            /*Assertion pour vérifier que la requete n'est pas null, 
            -suivis de son address, 
            -les stock exclus
            -qu'il y a qu'un seul delivery mode
            -qu'il y a bien 2 produits
            -le channel d'achat            
            */
            System.assertNotEquals(null, algoAllocRequestWR, 'request wrapper should not be null');
            System.assertNotEquals(null, algoAllocRequestWR.address, 'address should not be null');
            System.assertEquals(null, algoAllocRequestWR.excludedStockLocations, 'excluded locations should be null in this test');
            System.assertEquals(1, algoAllocRequestWR.deliveryModes.size(), 'There should be only 1 delivery mode for this test');
            System.assertEquals(2, algoAllocRequestWR.products.size(), 'product list size has to be 2 for this test');
            System.assertEquals('CELINE-ONLINE-STORE', algoAllocRequestWR.caller.channel, 'Sell channel has to be CELINE-ONLINE-STORE in this test');
        }
    }

    @IsTest
    private static void testAllocation_CC() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';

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
                CEL_OMS_TestDataFactory.status_OK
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
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryCC_small
            );

            //END
            Test.stopTest();

            System.assertNotEquals(null, algoAllocRequestWR, 'request wrapper should not be null');
            System.assertEquals(null, algoAllocRequestWR.address, 'address should be null');
            System.assertEquals(null, algoAllocRequestWR.excludedStockLocations, 'excluded locations should be null in this test');
            System.assertEquals(null, algoAllocRequestWR.deliveryModes, 'Delivery mode should be null in this test');
            System.assertEquals(2, algoAllocRequestWR.products.size(), 'product list size has to be 2 for this test');
            System.assertEquals('CELINE-ONLINE-STORE', algoAllocRequestWR.caller.channel, 'Sell channel has to be CELINE-ONLINE-STORE in this test');
        }
    }

    @IsTest
    private static void testAllocation_CC_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_NO_CONTENT);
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
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //Nb of FOs before allocation request
            Integer nbOfFOsBefore = [SELECT COUNT() FROM FulfillmentOrder WHERE OrderSummaryId = :orderSum.Id];

            // Request Body
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryCC_small
            );

            //END
            Test.stopTest();

            //Nb of FOs after allocation request
            Integer nbOfFOsAfter = [SELECT COUNT() FROM FulfillmentOrder WHERE OrderSummaryId = :orderSum.Id];

            //As The Allocation Failed There is no FO Created
            //The number of FOs before Allocation Request should be the same that the number of FOs after/
            System.assert(nbOfFOsAfter == nbOfFOsBefore, 'No FO should be created when Allocation is failed.');
        }
    }

    @IsTest
    private static void testAllocation_HD_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_NO_CONTENT);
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
                CEL_OMS_TestDataFactory.status_OK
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

            //Nb of FOs before allocation request
            Integer nbOfFOsBefore = [SELECT COUNT() FROM FulfillmentOrder WHERE OrderSummaryId = :orderSum.Id];

            // Request Body
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryHD_small
            );

            //END
            Test.stopTest();

            //Nb of FOs after allocation request
            Integer nbOfFOsAfter = [SELECT COUNT() FROM FulfillmentOrder WHERE OrderSummaryId = :orderSum.Id];

            //As The Allocation Failed There is no FO Created
            //The number of FOs before Allocation Request should be the same that the number of FOs after/
            System.assert(nbOfFOsAfter == nbOfFOsBefore, 'No FO should be created when Allocation is failed.');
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
                CEL_OMS_TestDataFactory.status_OK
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

            List<cel_reservation__c> reservations = [
                SELECT ID, cel_reservation_number__c, cel_reservation_status__c, cel_order_summary__c, cel_location__c
                FROM cel_reservation__c
                WHERE cel_order_summary__c = :orderSum.Id
            ];
            Set<Id> reservationIds = (new Map<Id, SObject>(reservations)).keySet();

            List<cel_reservation_line_item__c> listReservLineItems = [
                SELECT ID, cel_reservation_line_number__c, cel_reservation__c, cel_order_product_summary__c
                FROM cel_reservation_line_item__c
                WHERE cel_reservation__c IN :reservationIds
            ];

            System.assertEquals(2, reservations.size(), 'Reservations must be created');
            System.assertEquals(2, listReservLineItems.size(), 'ReservationLineItems must be created');
        }
    }

    @IsTest
    private static void testAllocation_Reservation_HD_KO() {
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
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_NO_CONTENT);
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
                CEL_OMS_TestDataFactory.status_OK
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

            List<cel_reservation__c> reservations = [
                SELECT ID, cel_reservation_number__c, cel_reservation_status__c, cel_order_summary__c, cel_location__c
                FROM cel_reservation__c
                WHERE cel_order_summary__c = :orderSum.Id
            ];

            OrderSummary orderSumary = CEL_DM001_OrderSummary.getById(os.Id);

            // Process Exception List
            list<ProcessException> processExceptions = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                orderSum.Id,
                CEL_OMS_Constants.RESERVATION_SHORTAGE_PE_TYPE
            );
            Integer peCount = 0;
            for (ProcessException pe :processExceptions) {
                if (pe.ExternalReference == 'Algo_Reservation_Allocation')
                peCount++;
            }

            System.assertEquals(0, reservations.size(), 'Reservations must not be created');
            System.assertEquals(1, peCount, 'PE must be created');
            System.assertEquals(CEL_OMS_Constants.status_ReservationFailed, orderSumary.Status, 'OrderSummary Status should be Allocation Failed');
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
                CEL_OMS_TestDataFactory.status_OK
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

            List<cel_reservation__c> reservations = [
                SELECT ID, cel_reservation_number__c, cel_reservation_status__c, cel_order_summary__c, cel_location__c
                FROM cel_reservation__c
                WHERE cel_order_summary__c = :orderSum.Id
            ];
            Set<Id> reservationIds = (new Map<Id, SObject>(reservations)).keySet();

            List<cel_reservation_line_item__c> listReservLineItems = [
                SELECT ID, cel_reservation_line_number__c, cel_reservation__c, cel_order_product_summary__c
                FROM cel_reservation_line_item__c
                WHERE cel_reservation__c IN :reservationIds
            ];

            System.assertEquals(2, reservations.size(), 'Reservations must be created');
            System.assertEquals(2, listReservLineItems.size(), 'ReservationLineItems must be created');
        }
    }

    @IsTest
    private static void testReAllocation() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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
                CEL_OMS_TestDataFactory.status_OK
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

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            Schema.Location loc = [SELECT Id, Name, LocationType, ExternalReference, cel_store_external_reference__c FROM Location LIMIT 1];

            fo.cel_Y2_status__c = 'Closed';
            fo.cel_fulfillment_order_external_id__c = fo.cel_fulfillment_order_external_id__c + '_R1';
            fo.FulfilledFromLocationId = loc.Id;
            update fo;

            FulfillmentOrder foSum = CEL_DM003_FulfillmentOrder.getById(fo.Id);

            CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs input = new CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs();
            input.OrderSummaryId = orderSum.Id;
            input.FulfillmentOrderId = foSum.Id;
            CEL_INV002_AlgoReAllocation.allocAndCreateFO_Invocable(new List<CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs>{ input });

            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo_ReAllocation.buildAlgoAllocationRequest(
                orderSum,
                foSum,
                CEL_OMS_Constants.deliveryHD_small
            );

            //END
            Test.stopTest();

            List<FulfillmentOrder> FOList = [SELECT Id, Status, FulfillmentOrderNumber FROM FulfillmentOrder WHERE OrderId = :order.Id];

            System.assertNotEquals(null, FOList, 'FO should exists');
        }
    }

    @IsTest
    private static void testReAllocation_maxAttempt() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        list<ProcessException> peList = [SELECT id FROM ProcessException];
        Integer peCount = peList.size();
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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
                CEL_OMS_TestDataFactory.status_OK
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

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            fo.cel_Y2_status__c = 'Closed';
            fo.cel_fulfillment_order_external_id__c = fo.cel_fulfillment_order_external_id__c + '_R1';
            fo.cel_retry_counter_allocation__c = 4;
            update fo;

            CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs input = new CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs();
            input.OrderSummaryId = orderSum.Id;
            input.FulfillmentOrderId = fo.Id;
            CEL_INV002_AlgoReAllocation.allocAndCreateFO_Invocable(new List<CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs>{ input });

            //END
            Test.stopTest();

            List<FulfillmentOrder> FOList = [SELECT Id, Status, FulfillmentOrderNumber FROM FulfillmentOrder WHERE OrderId = :order.Id];

            // Process Exception List
            list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(os.Id, CEL_OMS_Constants.TALEND_LOG_PE_TYPE);

            System.assertNotEquals(null, FOList, 'FO should exists');
            System.assertEquals(peCount + 1, peNewList.size(), 'Process Exception should be Created');
        }
    }

    @IsTest
    private static void testAllocation_HD_transfers() {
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
                CEL_OMS_TestDataFactory.status_OK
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
                SELECT Id, cel_status__c
                FROM cel_transfer_fulfillment_order__c
                WHERE cel_parent_fulfillment__c = :fo.Id
            ];

            System.assertNotEquals(null, tfo, 'tfo should not be null');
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
                CEL_OMS_TestDataFactory.status_OK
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
                SELECT Id, cel_status__c
                FROM cel_transfer_fulfillment_order__c
                WHERE cel_parent_fulfillment__c = :fo.Id
            ];

            System.assertNotEquals(null, tfo, 'tfo should not be null');
        }
    }

    @IsTest
    private static void testAllocation_TA_HD() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannelHD = 'ExpressTestHD';
            String deliveryMethode_SalesChannelTA = 'ExpressTestTA';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

            //API MOCK TALEND
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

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

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannelHD,
                deliveryMethode_SalesChannelHD,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Get Created OrderDeliveryMethod
            OrderDeliveryMethod odmTA = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelTA LIMIT 1];

            // PRODUCTS
            List<Product2> listProduct = [SELECT Id, cel_color_gen_name__c FROM Product2 WHERE cel_id_sku__c = 'A254FG874.40ZS.test'];

            String orderId = String.valueOf(order.Id);
            Schema.location loc = new Schema.Location(
                Name = 'PARIS VICTOR HUGO X',
                LocationType = 'RETAIL',
                ExternalReference = 'TEST2',
                cel_store_status__c = 'OPEN',
                cel_store_external_reference__c = 'TEST2'
            );
            insert loc;

            OrderDeliveryGroup odgTA = new OrderDeliveryGroup(
                EmailAddress = 'antoine.richard@celine.fr',
                DeliverToCity = 'Paris',
                DeliverToCountry = 'FR',
                DeliverToName = 'Antoine Richard',
                DeliverToPostalCode = '75002',
                DeliverToState = '',
                DeliverToStreet = '10 rue Charls',
                PhoneNumber = '0658745635',
                OrderDeliveryMethodId = odmTA.Id,
                OrderId = orderId,
                cel_delivery_point__c = loc.Id
            );
            insert odgTA;

            // SHIPPING PRODUCT
            Product2 shippingProduct = [
                SELECT Id, cel_color_gen_name__c
                FROM Product2
                WHERE cel_id_sku__c = NULL AND ProductCode = :deliveryMethode_SalesChannelTA
            ][0];

            //INSERT OrderItem
            List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odgTA);

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :orderId];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //OrderDeliveryGroupSummary Datas
            Integer nbrOdgs = [SELECT COUNT() FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :orderSum.Id];
            System.assertEquals(2, nbrOdgs, 'Number of OrderDeliveryGroupSummaries should be 2');

            // Request Body
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryHD_small
            );

            //END
            Test.stopTest();

            System.assertNotEquals(null, algoAllocRequestWR, 'request wrapper should not be null');
            System.assertNotEquals(null, algoAllocRequestWR.address, 'address should not be null');
            System.assertEquals(null, algoAllocRequestWR.excludedStockLocations, 'excluded locations should be null in this test');
            System.assertEquals(1, algoAllocRequestWR.deliveryModes.size(), 'There should be only 1 delivery mode for this test');
            System.assertEquals(2, algoAllocRequestWR.products.size(), 'product list size has to be 2 for this test');
            System.assertEquals('CELINE-ONLINE-STORE', algoAllocRequestWR.caller.channel, 'Sell channel has to be CELINE-ONLINE-STORE in this test');
        }
    }

    @IsTest
    private static void testAllocation_TA_CC() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';
            String deliveryMethode_SalesChannelTA = 'ExpressTestTA';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_CC_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

            //API MOCK TALEND
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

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
                CEL_OMS_TestDataFactory.status_OK
            );

            // Get Created OrderDeliveryMethod
            OrderDeliveryMethod odmTA = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelTA LIMIT 1];

            // PRODUCTS
            List<Product2> listProduct = [SELECT Id, cel_color_gen_name__c FROM Product2 WHERE cel_id_sku__c = 'A254FG874.40ZS.test'];

            String orderId = String.valueOf(order.Id);
            Schema.location loc = new Schema.Location(
                Name = 'PARIS VICTOR HUGO X',
                LocationType = 'RETAIL',
                ExternalReference = 'TEST2',
                cel_store_status__c = 'OPEN',
                cel_store_external_reference__c = 'TEST2'
            );
            insert loc;

            OrderDeliveryGroup odgTA = new OrderDeliveryGroup(
                EmailAddress = 'antoine.richard@celine.fr',
                DeliverToCity = 'Paris',
                DeliverToCountry = 'FR',
                DeliverToName = 'Antoine Richard',
                DeliverToPostalCode = '75002',
                DeliverToState = '',
                DeliverToStreet = '10 rue Charls',
                PhoneNumber = '0658745635',
                OrderDeliveryMethodId = odmTA.Id,
                OrderId = orderId,
                cel_delivery_point__c = loc.Id
            );
            insert odgTA;

            // SHIPPING PRODUCT
            Product2 shippingProduct = [
                SELECT Id, cel_color_gen_name__c
                FROM Product2
                WHERE cel_id_sku__c = NULL AND ProductCode = :deliveryMethode_SalesChannelTA
            ][0];

            //INSERT OrderItem
            List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odgTA);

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
                WHERE OrderSummaryId = :os.Id AND OrderDeliveryMethod.cel_need_allocation__c = TRUE
                LIMIT 1
            ];

            Schema.Location deliveryLoc = [SELECT Id, ExternalReference FROM Location WHERE ExternalReference = 'YOUPI' LIMIT 1];
            odgs.cel_delivery_point__c = deliveryLoc.Id;
            update odgs;
            // Request Body
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryCC_small
            );

            //END
            Test.stopTest();

            System.assertNotEquals(null, algoAllocRequestWR, 'request wrapper should not be null');
            System.assertEquals(null, algoAllocRequestWR.address, 'address should be null');
            System.assertEquals(null, algoAllocRequestWR.excludedStockLocations, 'excluded locations should be null in this test');
            System.assertEquals(null, algoAllocRequestWR.deliveryModes, 'Delivery mode should be null in this test');
            System.assertEquals(2, algoAllocRequestWR.products.size(), 'product list size has to be 2 for this test');
            System.assertEquals('CELINE-ONLINE-STORE', algoAllocRequestWR.caller.channel, 'Sell channel has to be CELINE-ONLINE-STORE in this test');
        }
    }

    @IsTest
    private static void testReAllocation_Split_seamless() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_MULTI_SHIP_OK');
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
                CEL_OMS_TestDataFactory.Channel.SEAMLESS,
                CEL_OMS_TestDataFactory.status_OK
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

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            Schema.Location loc = [SELECT Id, Name, LocationType, ExternalReference, cel_store_external_reference__c FROM Location LIMIT 1];

            fo.cel_Y2_status__c = 'Closed';
            fo.cel_fulfillment_order_external_id__c = fo.cel_fulfillment_order_external_id__c + '_R1';
            fo.FulfilledFromLocationId = loc.Id;
            update fo;

            FulfillmentOrder foSum = CEL_DM003_FulfillmentOrder.getById(fo.Id);

            CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs input = new CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs();
            input.OrderSummaryId = orderSum.Id;
            input.FulfillmentOrderId = foSum.Id;
            CEL_INV002_AlgoReAllocation.allocAndCreateFO_Invocable(new List<CEL_INV002_AlgoReAllocation.CEL_FlowReAllocInputs>{ input });

            // CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(orderSum, foSum, CEL_OMS_Constants.deliveryHD_small);

            //END
            Test.stopTest();
            Integer nbExistingPes = CEL_DM009_ProcessExcept.countByOrderSummaryIdAndTypes(
                orderSum.Id,
                CEL_OMS_Constants.PROCESS_EXCEPTION_ALLOCATION_TYPES
            );
            List<FulfillmentOrder> FOList = [SELECT Id, Status, FulfillmentOrderNumber FROM FulfillmentOrder WHERE OrderId = :order.Id];

            System.assertEquals(1, FOList.size(), 'should be only 1 FO');
            System.assertEquals(1, nbExistingPes, 'should be  1 PE split');
        }
    }

    @IsTest
    private static void testAllocation_Reservation_Fraudcheck() {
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
                CEL_OMS_TestDataFactory.status_OK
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

            orderSum.cel_fraud_check_status__c = 'FRAUDCHECK_PENDING';           
            update orderSum;

            //END
            Test.stopTest();

            List<cel_reservation__c> reservations = [
                SELECT ID, cel_reservation_number__c, cel_reservation_status__c, cel_order_summary__c, cel_location__c
                FROM cel_reservation__c
                WHERE cel_order_summary__c = :orderSum.Id
            ];
            Set<Id> reservationIds = (new Map<Id, SObject>(reservations)).keySet();

            List<cel_reservation_line_item__c> listReservLineItems = [
                SELECT ID, cel_reservation_line_number__c, cel_reservation__c, cel_order_product_summary__c
                FROM cel_reservation_line_item__c
                WHERE cel_reservation__c IN :reservationIds
            ];

            System.assertEquals(2, reservations.size(), 'Reservations must be created');
            System.assertEquals(2, listReservLineItems.size(), 'ReservationLineItems must be created');
        }
    }
    @IsTest
    private static void testAllocation_ExcludedStockLocationsNotNull_Seamless() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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
                CEL_OMS_TestDataFactory.Channel.SEAMLESS,
                CEL_OMS_TestDataFactory.status_OK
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
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryHD_small
            );

            //END
            Test.stopTest();

            System.assertNotEquals(null, algoAllocRequestWR, 'request wrapper should be not null');
            System.assertNotEquals(null, algoAllocRequestWR.excludedStockLocations, 'excluded locations should be not null in this test');
        }
    }

    @IsTest
    private static void testAllocation_PreOrder() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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
            Order order = CEL_OMS_TestDataFactory.insertPreOrder(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.SEAMLESS,
                CEL_OMS_TestDataFactory.status_OK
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
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(
                orderSum,
                CEL_OMS_Constants.deliveryHD_small
            );

            //END
            Test.stopTest();

            System.assertNotEquals(null, algoAllocRequestWR, 'request wrapper should be not null');
            System.assertEquals(true, algoAllocRequestWR.preorder, 'preorder should be true in this test');
        }
    }
}