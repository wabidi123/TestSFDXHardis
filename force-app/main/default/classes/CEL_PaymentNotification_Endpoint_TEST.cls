/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 17-05-2024
 **/
@IsTest
public with sharing class CEL_PaymentNotification_Endpoint_TEST {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void PaymentNotification_Captured() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            PaymentAuthorization paymentAuthoriz = [
                SELECT Id, GatewayRefNumber, Status, GatewayAuthCode, OrderPaymentSummaryId, PaymentGatewayId, Amount
                FROM PaymentAuthorization
                ORDER BY CreatedDate DESC
            ][0];

            PaymentGatewayProvider pgp = [SELECT id, MasterLabel FROM PaymentGatewayProvider WHERE MasterLabel = 'Adyen_Provider'][0];

            // create Payment
            Payment payment = new Payment(
                Amount = paymentAuthoriz.Amount,
                Status = 'Failed',
                ProcessingMode = 'External',
                Type = 'Capture',
                GatewayRefNumber = paymentAuthoriz.GatewayRefNumber
            );
            insert payment;

            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_PAYMENT_NOTIF_OK' LIMIT 1];
            String body = sr.Body.toString();

            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
            req.requestURI = '/services/apexrest/payment/notification?provider=' + pgp.Id;
            req.httpMethod = 'POST';
            req.requestBody = Blob.valueof(body);
            req.addHeader('Content-Type', 'application/json');
            req.addParameter('provider', pgp.Id);
            RestContext.request = req;
            RestContext.response = res;
           
            CEL_PaymentNotification_REST_Endpoint.notification();
            //END
            Test.stopTest();

            FulfillmentOrder fulfillment = [SELECT Id, Status, cel_capture_status__c FROM FulfillmentOrder WHERE OrderId = :order.Id LIMIT 1];

            //Verifier que le capture status du FO est Captured
            System.assertEquals(
                CEL_OMS_Constants.captureStatus_captured,
                fulfillment.cel_capture_status__c,
                'Fulfillment Capture status is not Captured'
            );
        }
    }

    @IsTest
    private static void PaymentNotification_Capture_failed() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            String store_external_reference = '101010101010';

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
                Name = 'HAVANA',
                RecordTypeId = CEL_Constants.storeRtID,
                cel_store_email__c = 'test@test.test'
            );
            insert store;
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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');


            //insert Location
            Schema.Location testLocation = new Schema.Location(
                Name = 'test Location',
                cel_store_external_reference__c = store_external_reference,
                cel_store_status__c = 'OPEN',
                cel_email__c = 'test2@test.test'
            );
            insert testLocation;
            //update FulfillmentOrder
            fo.FulfilledFromLocationId = testLocation.Id;
            update fo;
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
                    FulfillmentOrderId = fo.Id,
                    OrderItemId = oi.get(i).Id
                );
                fulOrderItems.add(fulOrderItem);
            }
            insert fulOrderItems;

            PaymentAuthorization paymentAuthoriz = [
                SELECT Id, GatewayRefNumber, Status, GatewayAuthCode, OrderPaymentSummaryId, PaymentGatewayId, Amount
                FROM PaymentAuthorization
                ORDER BY CreatedDate DESC
            ][0];

            PaymentGatewayProvider pgp = [SELECT id, MasterLabel FROM PaymentGatewayProvider WHERE MasterLabel = 'Adyen_Provider'][0];

            // create Payment
            Payment payment = new Payment(
                Amount = paymentAuthoriz.Amount,
                Status = 'Failed',
                ProcessingMode = 'External',
                Type = 'Capture',
                GatewayRefNumber = paymentAuthoriz.GatewayRefNumber
            );
            insert payment;

            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_PAYMENT_NOTIF_KO' LIMIT 1];
            String body = sr.Body.toString();

            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
           req.requestURI = '/services/apexrest/payment/notification?provider=' + pgp.Id;
            req.httpMethod = 'POST';
            req.requestBody = Blob.valueof(body);
            req.addHeader('Content-Type', 'application/json');
            req.addParameter('provider', pgp.Id);
            RestContext.request = req;
            RestContext.response = res;

            CEL_PaymentNotification_REST_Endpoint.notification();

            //END
            Test.stopTest();

            FulfillmentOrder fulfillment = [SELECT Id, Status, cel_capture_status__c FROM FulfillmentOrder WHERE OrderId = :order.Id LIMIT 1];

            // System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            //Verifier que le capture status du FO est Capture Failed
            System.assertEquals(
                CEL_OMS_Constants.captureStatus_captureFailed,
                fulfillment.cel_capture_status__c,
                'Fulfillment Capture status is Capture Failed'
            );

            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress FROM EmailMessage WHERE RelatedToId = :fo.Id];

            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals('test2@test.test', emailMessages.get(0).ToAddress, 'Email adresse should be test2@test.test');
        }
    }

    @IsTest
    private static void PaymentNotification_Capture_failed_TRANSACTION_EXPIRED() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            PaymentAuthorization paymentAuthoriz = [
                SELECT Id, GatewayRefNumber, Status, GatewayAuthCode, OrderPaymentSummaryId, PaymentGatewayId, Amount
                FROM PaymentAuthorization
                ORDER BY CreatedDate DESC
            ][0];

            // create Payment
            Payment payment = new Payment(
                Amount = paymentAuthoriz.Amount,
                Status = 'Failed',
                ProcessingMode = 'External',
                Type = 'Capture',
                GatewayRefNumber = paymentAuthoriz.GatewayRefNumber
            );
            insert payment;

            PaymentGatewayProvider pgp = [SELECT id, MasterLabel FROM PaymentGatewayProvider WHERE MasterLabel = 'Adyen_Provider'][0];

            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_PAYMENT_NOTIF_KO_TRANSACTION_EXPIRED' LIMIT 1];
            String body = sr.Body.toString();

            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
           req.requestURI = '/services/apexrest/payment/notification?provider=' + pgp.Id;
            req.httpMethod = 'POST';
            req.requestBody = Blob.valueof(body);
            req.addHeader('Content-Type', 'application/json');
            req.addParameter('provider', pgp.Id);
            RestContext.request = req;
            RestContext.response = res;

            CEL_PaymentNotification_REST_Endpoint.notification();

            //END
            Test.stopTest();

            FulfillmentOrder fullfillment = [
                SELECT Id, Status, cel_capture_status__c, OrderSummaryId
                FROM FulfillmentOrder
                WHERE OrderId = :order.Id
            ][0];
            OrderPaymentSummary ops = [
                SELECT Id, cel_reauth_status__c
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :fullfillment.OrderSummaryId
                LIMIT 1
            ];

            //Verifier que le capture status du FO est Capture Failed
            System.assertEquals(
                CEL_OMS_Constants.captureStatus_captureFailed,
                fullfillment.cel_capture_status__c,
                'Fulfillment Capture status is Capture Failed'
            );

            //Verifier que la reauth status de l'OrderPaymentSummary est RE_AUTH_PENDING
            System.assertEquals(
                CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_PENDING,
                ops.cel_reauth_status__c,
                'OrderPaymentSummary reauth status is RE_AUTH_PENDING'
            );
        }
    }

    @IsTest
    private static void PaymentNotification_Authorization() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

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

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');
            // create Invoice
            fo.cel_Y2_status__c = 'Prepared';
            update fo;
            List<Invoice> invoice = [SELECT id, ReferenceEntityId, TotalAmountWithTax FROM Invoice WHERE ReferenceEntityId = :os.Id];
            System.assertNotEquals(0, invoice.size(), 'Invoice should be created ');

            //Create new PaymentAuthorization (DRAFT)
            PaymentAuthorization paymentAutoriz = [
                SELECT
                    Id,
                    AccountId,
                    Amount,
                    CurrencyIsoCode,
                    Date,
                    GatewayAuthCode,
                    GatewayRefNumber,
                    ProcessingMode,
                    OrderPaymentSummaryId,
                    PaymentGatewayId,
                    PaymentGroupId,
                    PaymentMethodId
                FROM PaymentAuthorization
                ORDER BY CreatedDate DESC
            ][0];
            PaymentAuthorization newPaymentAutoriz = new PaymentAuthorization();
            newPaymentAutoriz.AccountId = paymentAutoriz.AccountId;
            newPaymentAutoriz.Amount = paymentAutoriz.Amount;
            newPaymentAutoriz.CurrencyIsoCode = paymentAutoriz.CurrencyIsoCode;
            newPaymentAutoriz.Date = paymentAutoriz.Date;
            newPaymentAutoriz.GatewayAuthCode = paymentAutoriz.GatewayAuthCode;
            newPaymentAutoriz.ProcessingMode = paymentAutoriz.ProcessingMode;
            //reference and relationship
            newPaymentAutoriz.OrderPaymentSummaryId = paymentAutoriz.OrderPaymentSummaryId;
            newPaymentAutoriz.PaymentGatewayId = paymentAutoriz.PaymentGatewayId;
            newPaymentAutoriz.PaymentGroupId = paymentAutoriz.PaymentGroupId;
            newPaymentAutoriz.PaymentMethodId = paymentAutoriz.PaymentMethodId;
            newPaymentAutoriz.cel_previous_authorization__c = paymentAutoriz.Id;
            // Others
            newPaymentAutoriz.GatewayRefNumber = '11new00psp00reference11'; // GatewayRefNumber
            newPaymentAutoriz.Status = CEL_OMS_Constants.PAYMENT_AUTH_STATUS_DRAFT;
            // insert new Authorization
            insert newPaymentAutoriz;

            PaymentGatewayProvider pgp = [SELECT id, MasterLabel FROM PaymentGatewayProvider WHERE MasterLabel = 'Adyen_Provider'][0];

            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_PAYMENT_NOTIF_AUTHORIZATION' LIMIT 1];
            String body = sr.Body.toString();

            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
            req.requestURI = '/services/apexrest/payment/notification?provider=' + pgp.Id;
            req.httpMethod = 'POST';
            req.requestBody = Blob.valueof(body);
            req.addHeader('Content-Type', 'application/json');
            req.addParameter('provider', pgp.Id);
            RestContext.request = req;
            RestContext.response = res;

            CEL_PaymentNotification_REST_Endpoint.notification();

            //END
            Test.stopTest();

            OrderPaymentSummary ops = [SELECT Id, cel_reauth_status__c FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id LIMIT 1];
            PaymentAuthorization paymentAuthoriz = [
                SELECT Id, GatewayRefNumber, Status, GatewayAuthCode, OrderPaymentSummaryId, PaymentGatewayId
                FROM PaymentAuthorization
                WHERE OrderPaymentSummaryId = :ops.Id
                ORDER BY CreatedDate DESC
            ][0];

            //Verifier que le status du PA est Processed
            System.assertEquals(
                CEL_OMS_Constants.PAYMENT_AUTH_STATUS_PROCESSED,
                paymentAuthoriz.Status,
                'PaymentAuthorization status should be Processed'
            );

            //Verifier que le reauth status du OrderPaymentSummary est RE_AUTH_SUCCESSFUL
            System.assertEquals(
                CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_SUCCESSFUL,
                ops.cel_reauth_status__c,
                'OrderPaymentSummary reauth status should be RE_AUTH_SUCCESSFUL'
            );
        }
    }
}