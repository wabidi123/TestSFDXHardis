/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 05-03-2024
 * @last modified by  : Ismail Mallek
 **/
@IsTest
private class CEL_SRV003_CyberSourcePSP_Test {
    private final static String clientKey = 'fd51913b-ffd0-4c5c-bc3f-b8ee34913a2e';
    private final static String clientSecret = 'y3N3PoBHvudHvmeCQtkYBiQRW6j5zoxsNY/kTtoulV4=';
    private final static String merchantId = 'celine_ecommerce_fr';
    private final static String postTarget = '/pts/v2/payments';
    private final static String testHost = 'apitest.cybersource.com';

    private final static String jsonBody =
        '{\n' +
        '  "clientReferenceInformation": {\n' +
        '    "code": "TC50171_3ZZZ"\n' +
        '  },\n' +
        '  "reversalInformation": {\n' +
        '    "amountDetails": {\n' +
        '      "totalAmount": "102.21",\n' +
        '      "currency": ""\n' +
        '    },\n' +
        '    "reason": "testing"\n' +
        '  }\n' +
        '}';

    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    static void getDigestTest() {
        //when: calculating digest for JSON body
        String result = CEL_SRV003_CBS_OAuthUtils.getDigest(jsonBody);

        //then: expect correct value
        System.assertEquals('SHA-256=WI7UydSqqeT09gIoZn0onjl0889v69K9DnpsU5LawmA=', result, 'Sha is not valid');
    }

    @IsTest
    static void getSignatureHeaderTest() {
        //when: building signature header for JSON POST body
        String result = CEL_SRV003_CBS_OAuthUtils.getSignatureHeader(
            'POST',
            testHost,
            postTarget,
            'Wed, 14 Sep 2022 09:24:52 GMT',
            jsonBody,
            merchantId,
            clientKey,
            clientSecret
        );

        //then: expect correct value
        System.assertEquals(
            'keyid="fd51913b-ffd0-4c5c-bc3f-b8ee34913a2e", algorithm="HmacSHA256", headers="host date request-target digest v-c-merchant-id", signature="AB8Z4HOHk/Z/oJjV84QcV24JMVRgPwCxgN/Dx4bYRkk="',
            result,
            'Header signature is not valid'
        );
    }

    @IsTest
    static void GetCaptureStatus_OK_Test() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_TRANSACTION_OK');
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
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder FoCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];

            // Get capture status manually

            CEL_SRV003_CyberSourcePSP.transactionDetails_future(FoCreated.Id, paymentAuth.GatewayRefNumber);

            Test.stopTest();

            FulfillmentOrder FOFinal = [
                SELECT Id, Status, FulfillmentOrderNumber, cel_capture_status_exported__c
                FROM FulfillmentOrder
                WHERE OrderId = :order.Id
            ][0];

            System.assertEquals(FOFinal.cel_capture_status_exported__c, true, 'Capture should be exported');
        }
    }

    @IsTest
    static void GetCaptureStatus_KONotFound_Test() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_TRANSACTION_NOT_FOUND');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_NOT_FOUND);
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
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder FoCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];
            // Get capture status manually
            CEL_SRV003_CyberSourcePSP.transactionDetails_future(FoCreated.Id, paymentAuth.GatewayRefNumber);

            // //END
            Test.stopTest();

            FulfillmentOrder FOFinal = [
                SELECT Id, Status, FulfillmentOrderNumber, cel_capture_status_exported__c
                FROM FulfillmentOrder
                WHERE OrderId = :order.Id
            ][0];

            System.assertEquals(FOFinal.cel_capture_status_exported__c, false, 'Capture should not be exported');
        }
    }

    @IsTest
    static void GetCaptureStatus_KONotEqual_Test() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_TRANSACTION_AMOUNT_NOT_OK');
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
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder FoCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];

            // Get capture status manually
            CEL_SRV003_CyberSourcePSP.transactionDetails_future(FoCreated.Id, paymentAuth.GatewayRefNumber);

            Test.stopTest();

            FulfillmentOrder FOFinal = [
                SELECT Id, Status, FulfillmentOrderNumber, cel_capture_status_exported__c
                FROM FulfillmentOrder
                WHERE OrderId = :order.Id
            ][0];

            System.assertEquals(FOFinal.cel_capture_status_exported__c, false, 'Capture should not be exported');
        }
    }

    @isTest
    static void reAuthorization_Future_test_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_RE_AUTHORIZATION_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_CREATED);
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
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            // OrderPayementSummary
            OrderPaymentSummary ops = [SELECT Id, AuthorizationAmount FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id LIMIT 1];

            //insert FO
            FulfillmentOrder foCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            // create Invoice *Celine OMS Subflow Capture After ReAuth' need this info*
            foCreated.cel_Y2_status__c = 'Prepared';
            update foCreated;
            List<Invoice> invoice = [SELECT id, ReferenceEntityId, TotalAmountWithTax FROM Invoice WHERE ReferenceEntityId = :os.Id];
            System.assertNotEquals(0, invoice.size(), 'Invoice should be created ');

            //grandTotalAmount
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];

            // Get capture status manually
            CEL_SRV003_CyberSourcePSP.reAuthorization_Future(os.Id, foCreated.Id, ops.Id);

            Test.stopTest();

            //PaymentAuthorization
            list<PaymentAuthorization> paymentAutoriz = [
                SELECT Id, Status
                FROM PaymentAuthorization
                WHERE OrderPaymentSummaryId = :ops.Id
                ORDER BY createdDate ASC
            ];
            //FulfillmentOrder
            FulfillmentOrder foUpdated = [SELECT Id, cel_capture_status__c FROM FulfillmentOrder WHERE OrderSummaryId = :os.Id LIMIT 1];

            System.assertEquals(
                CEL_OMS_Constants.status_canceled,
                paymentAutoriz[0].Status,
                'The old Payment Authorization Status should be Canceled'
            );
            System.assertEquals(
                CEL_OMS_Constants.payment_status_processed,
                paymentAutoriz[1].Status,
                'New Payment Authorization should be created with Status Processed'
            );

            System.assertEquals(
                CEL_OMS_Constants.captureStatus_needReAuth,
                foUpdated.cel_capture_status__c,
                'FulfillmentOrder Status should be Capture Failed - Need reAuth'
            );
        }
    }

    @isTest
    static void reAuthorization_Future_test_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        list<ProcessException> peList = [SELECT id FROM ProcessException];
        Integer peCount = peList.size();
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            String store_external_reference = '101010101010';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_RE_AUTHORIZATION_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_BAD_REQUEST);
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
                    Phone,
                    cel_addr_1_country__c,
                    cel_store_preferred_communication_lang__c
                FROM Account
                LIMIT 1
            ];
                //Account Store
                Account store = new Account(
                    cel_store_code_Y2__c = 'FR001',
                    Name = 'HAVANA' + 'to',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testto@test.test'
                );
                insert store;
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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            // OrderPayementSummary
            OrderPaymentSummary ops = [SELECT Id, AuthorizationAmount FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id LIMIT 1];

            //insert FO
            FulfillmentOrder foCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);


            //insert Location
            Schema.Location testLocation = new Schema.Location(
                Name = 'test Location',
                cel_store_external_reference__c = store_external_reference,
                cel_store_status__c = 'OPEN',
                cel_email__c = 'test2@test.test'
            );
            insert testLocation;
            //update FulfillmentOrder
            foCreated.FulfilledFromLocationId = testLocation.Id;
            update foCreated;
            //orderItem
            List<OrderItem> oi = [SELECT Id FROM OrderItem];

            //insert FulfillmentOrderLineItem
            List<FulfillmentOrderLineItem> fulOrderItems = new List<FulfillmentOrderLineItem>();
            for (Integer i = 0; i < oi.size(); i++) {
                FulfillmentOrderLineItem fulOrderItem = new FulfillmentOrderLineItem(
                    Type = 'Order Product',
                    TypeCode = 'Product',
                    Quantity = i + 1,
                    OriginalQuantity = 1,
                    TotalLineAmount = 100,
                    UnitPrice = 100,
                    FulfillmentOrderId = foCreated.Id,
                    OrderItemId = oi.get(i).Id
                );
                fulOrderItems.add(fulOrderItem);
            }
            insert fulOrderItems;

            //grandTotalAmount
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];

            // Get capture status manually
            CEL_SRV003_CyberSourcePSP.reAuthorization_Future(os.Id, foCreated.Id, ops.Id);

            Test.stopTest();

            //PaymentAuthorization
            list<PaymentAuthorization> paymentAutoriz = [
                SELECT Id, Status
                FROM PaymentAuthorization
                WHERE OrderPaymentSummaryId = :ops.Id
                ORDER BY createdDate ASC
            ];
            //FulfillmentOrder
            FulfillmentOrder foUpdated = [SELECT Id, cel_capture_status__c FROM FulfillmentOrder WHERE OrderSummaryId = :os.Id LIMIT 1];

            // Process Exception List
            list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                os.Id,
                CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE
            );

            System.assertEquals(peNewList.size(), peCount + 1, 'Process Exception should be Created');
            System.assertNotEquals(
                CEL_OMS_Constants.captureStatus_needReAuth,
                foUpdated.cel_capture_status__c,
                'FulfillmentOrder Status should not be Capture Failed - Need reAuth'
            );

            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress FROM EmailMessage WHERE RelatedToId = :foUpdated.Id];

            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals('test2@test.test', emailMessages.get(0).ToAddress, 'Email adresse should be test2@test.test');
        }
    }

    @isTest
    static void reAuthorization_test_KO_error500() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        list<ProcessException> peList = [SELECT id FROM ProcessException];
        Integer peCount = peList.size();
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            String store_external_reference = '101010101010';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_RE_AUTHORIZATION_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_SERVER_ERROR);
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
                    Phone,
                    cel_addr_1_country__c,
                    cel_store_preferred_communication_lang__c
                    FROM Account
                LIMIT 1
            ];
            //Account Store
            Account store = new Account(
                cel_store_code_Y2__c = 'FR001',
                Name = 'HAVANA' + 'to',
                RecordTypeId = CEL_Constants.storeRtID,
                cel_store_email__c = 'testto@test.test'
                );
            insert store;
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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            // OrderPayementSummary
            OrderPaymentSummary ops = [SELECT Id, AuthorizationAmount FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id LIMIT 1];

            //insert FO
            FulfillmentOrder foCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            //insert Location
            Schema.Location testLocation = new Schema.Location(
                Name = 'test Location',
                cel_store_external_reference__c = store_external_reference,
                cel_store_status__c = 'OPEN',
                cel_email__c = 'test2@test.test'
            );
            insert testLocation;
            //update FulfillmentOrder
            foCreated.FulfilledFromLocationId = testLocation.Id;
            update foCreated;
            //orderItem
            List<OrderItem> oi = [SELECT Id FROM OrderItem];

            //insert FulfillmentOrderLineItem
            List<FulfillmentOrderLineItem> fulOrderItems = new List<FulfillmentOrderLineItem>();
            for (Integer i = 0; i < oi.size(); i++) {
                FulfillmentOrderLineItem fulOrderItem = new FulfillmentOrderLineItem(
                    Type = 'Order Product',
                    TypeCode = 'Product',
                    Quantity = i + 1,
                    OriginalQuantity = 1,
                    TotalLineAmount = 100,
                    UnitPrice = 100,
                    FulfillmentOrderId = foCreated.Id,
                    OrderItemId = oi.get(i).Id
                );
                fulOrderItems.add(fulOrderItem);
            }
            insert fulOrderItems;

            //grandTotalAmount
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];

            // Get capture status manually
            CEL_SRV003_CyberSourcePSP.reAuthorization_Future(os.Id, foCreated.Id, ops.Id);

            Test.stopTest();

            //PaymentAuthorization
            list<PaymentAuthorization> paymentAutoriz = [
                SELECT Id, Status
                FROM PaymentAuthorization
                WHERE OrderPaymentSummaryId = :ops.Id
                ORDER BY createdDate ASC
            ];
            //FulfillmentOrder
            FulfillmentOrder foUpdated = [SELECT Id, cel_capture_status__c FROM FulfillmentOrder WHERE OrderSummaryId = :os.Id LIMIT 1];
            list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                os.Id,
                CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE
            );
            ops = [SELECT Id, AuthorizationAmount, AuthorizationReversalAmount FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id LIMIT 1];
            list<PaymentGatewayLog> pglList = [
                SELECT Id
                FROM PaymentGatewayLog
                WHERE orderPaymentSummaryId = :ops.Id AND GatewayMessage LIKE '%reAuth failed%'
            ];

            System.assertEquals(peCount + 1, peNewList.size(), 'Process Exception should be Created');
            System.assertEquals(1, pglList.size(), 'Payment gatewayLog reAuth failed should be Created');

            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress FROM EmailMessage WHERE RelatedToId = :foCreated.Id];

            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals('test2@test.test', emailMessages.get(0).ToAddress, 'Email adresse should be test2@test.test');
        }
    }

    @isTest
    static void reAuthorization_Future_Paypal_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_RE_AUTHORIZATION_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_CREATED);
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
                CEL_OMS_TestDataFactory.PaymentMethod.DIGITAL_WALLET,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            // OrderPayementSummary
            OrderPaymentSummary ops = [SELECT Id, AuthorizationAmount FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id LIMIT 1];

            //insert FO
            FulfillmentOrder foCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            // create Invoice *Celine OMS Subflow Capture After ReAuth' need this info*
            foCreated.cel_Y2_status__c = 'Prepared';
            update foCreated;
            List<Invoice> invoice = [SELECT id, ReferenceEntityId, TotalAmountWithTax FROM Invoice WHERE ReferenceEntityId = :os.Id];
            System.assertNotEquals(0, invoice.size(), 'Invoice should be created ');

            //grandTotalAmount
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];

            // Get capture status manually
            CEL_SRV003_CyberSourcePSP.reAuthorization_Future(os.Id, foCreated.Id, ops.Id);

            Test.stopTest();

            //PaymentAuthorization
            list<PaymentAuthorization> paymentAutoriz = [
                SELECT Id, Status
                FROM PaymentAuthorization
                WHERE OrderPaymentSummaryId = :ops.Id
                ORDER BY createdDate ASC
            ];
            //FulfillmentOrder
            FulfillmentOrder foUpdated = [SELECT Id, cel_capture_status__c FROM FulfillmentOrder WHERE OrderSummaryId = :os.Id LIMIT 1];

            System.assertEquals(
                CEL_OMS_Constants.status_canceled,
                paymentAutoriz[0].Status,
                'The old Payment Authorization Status should be Canceled'
            );
            System.assertEquals(
                CEL_OMS_Constants.payment_status_processed,
                paymentAutoriz[1].Status,
                'New Payment Authorization should be created with Status Processed'
            );

            System.assertEquals(
                CEL_OMS_Constants.captureStatus_needReAuth,
                foUpdated.cel_capture_status__c,
                'FulfillmentOrder Status should be Capture Failed - Need reAuth'
            );
        }
    }

    @isTest
    static void reAuthorization_Future_alternativePayment_OK() {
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
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_RE_AUTHORIZATION_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_CREATED);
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
                CEL_OMS_TestDataFactory.PaymentMethod.ALTERNATIVE_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            // OrderPayementSummary
            OrderPaymentSummary ops = [SELECT Id, AuthorizationAmount FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id LIMIT 1];

            //insert FO
            FulfillmentOrder foCreated = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            // create Invoice *Celine OMS Subflow Capture After ReAuth' need this info*
            foCreated.cel_Y2_status__c = 'Prepared';
            update foCreated;

            //grandTotalAmount
            PaymentAuthorization paymentAuth = [SELECT Id, status, GatewayRefNumber FROM PaymentAuthorization][0];

            // Get capture status manually
            CEL_SRV003_CyberSourcePSP.reAuthorization_Future(os.Id, foCreated.Id, ops.Id);

            Test.stopTest();            

             list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                os.Id,
                CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE
            );
            System.assertEquals(peNewList.size(), peCount + 1, 'Process Exception should be Created');
        }
    }

    @isTest
    static void reverseAuthorization_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_REVERSAL_AUTHORIZATION_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_CREATED);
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

            // Update OrderSummary Status to Canceled
            os.Status = 'Canceled';
            update os;

            Test.stopTest();

            OrderPaymentSummary ops = [
                SELECT Id, AuthorizationAmount, AuthorizationReversalAmount
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];
            PaymentAuthorization paymentAutoriz = [SELECT Id, Status FROM PaymentAuthorization WHERE OrderPaymentSummaryId = :ops.Id LIMIT 1];

            System.assertEquals('Canceled', paymentAutoriz.Status, 'Payment Authorization Status should be Canceled');
            System.assertEquals(
                ops.AuthorizationAmount,
                ops.AuthorizationReversalAmount,
                'Authorization Amount should be equal Authorization Reversal Amount'
            );
        }
    }

    @isTest
    static void reverseAuthorization_KO() {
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
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_REVERSAL_AUTHORIZATION_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_BAD_REQUEST);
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

            // Update OrderSummary Status to Canceled
            os.Status = 'Canceled';
            update os;

            Test.stopTest();

            OrderPaymentSummary ops = [
                SELECT Id, AuthorizationAmount, AuthorizationReversalAmount
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];
            PaymentAuthorization paymentAutoriz = [SELECT Id, Status FROM PaymentAuthorization WHERE OrderPaymentSummaryId = :ops.Id LIMIT 1];

            // Process Exception List
            list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                os.Id,
                CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE
            );

            System.assertEquals('Processed', paymentAutoriz.Status, 'Payment Authorization Status should be Canceled');
            System.assertEquals(0, ops.AuthorizationReversalAmount, 'Authorization Amount should be equal Authorization Reversal Amount');
            System.assertEquals(peNewList.size(), peCount + 1, 'Process Exception should be Created');
        }
    }

    @isTest
    static void reverseAuthorization_PAYPAL_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_REVERSAL_AUTHORIZATION_PAYPAL_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'text/xml');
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
                CEL_OMS_TestDataFactory.PaymentMethod.DIGITAL_WALLET,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];

            // Update OrderSummary Status to Canceled
            os.Status = 'Canceled';
            update os;

            Test.stopTest();

            OrderPaymentSummary ops = [
                SELECT Id, AuthorizationAmount, AuthorizationReversalAmount
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];
            PaymentAuthorization paymentAutoriz = [SELECT Id, Status FROM PaymentAuthorization WHERE OrderPaymentSummaryId = :ops.Id LIMIT 1];

            System.assertEquals('Canceled', paymentAutoriz.Status, 'Payment Authorization Status should be Canceled');
            System.assertEquals(
                ops.AuthorizationAmount,
                ops.AuthorizationReversalAmount,
                'Authorization Amount should be equal Authorization Reversal Amount'
            );
        }
    }

    @isTest
    static void reverseAuthorization_PAYPAL_KO() {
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
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_REVERSAL_AUTHORIZATION_PAYPAL_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'text/xml');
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
                CEL_OMS_TestDataFactory.PaymentMethod.DIGITAL_WALLET,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];

            // Update OrderSummary Status to Canceled
            os.Status = 'Canceled';
            update os;

            Test.stopTest();

            OrderPaymentSummary ops = [
                SELECT Id, AuthorizationAmount, AuthorizationReversalAmount
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];
            PaymentAuthorization paymentAutoriz = [SELECT Id, Status FROM PaymentAuthorization WHERE OrderPaymentSummaryId = :ops.Id LIMIT 1];
            list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                os.Id,
                CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE
            );

            System.assertEquals('Processed', paymentAutoriz.Status, 'Payment Authorization Status should be Canceled');
            System.assertEquals(0, ops.AuthorizationReversalAmount, 'Authorization Amount should be equal Authorization Reversal Amount');
            System.assertEquals(peNewList.size(), peCount + 1, 'Process Exception should be Created');
        }
    }
}