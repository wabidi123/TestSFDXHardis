/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 23-06-2025
 * @last modified by  : Ahmed JOUINI
 * Ticket : CELOMS-2067 [PBL EXPIRED] : update flow to cancel item if pbl cancelled
 **/
@IsTest
public class CEL_SRV007_AdyenPSP_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void test_reverseAuth_adyen() {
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
            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
            // Request Body
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(orderSum, CEL_OMS_Constants.deliveryHD_small);

            os.status = 'Canceled';
            update os;
            //OrderSummary
            // OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Canceled', os.status, 'Order summary status should be Canceled');
            //END
            Test.stopTest();

            /*Assertion pour vérifier que la requete n'est pas null, 
            vérifier que l'auth est bien reversed        
            */
            PaymentAuthorization paymentAuth = [SELECT Id, cel_auth_reversal_triggered__c FROM PaymentAuthorization][0];
            System.assertEquals(true, paymentAuth.cel_auth_reversal_triggered__c, 'Auth reversal should be triggered');
        }
    }

    @IsTest
    private static void test_reauthorization_adyen_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Integer PayAuthCount;
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK ALLOCATION
            MultiStaticResourceCalloutMock mock = new MultiStaticResourceCalloutMock();
            mock.setStaticResource('callout:CEL_Algo/algo/api/v3/allocations/calculate-homedelivery', 'CEL_CALLOUT_ALGO_ALLOCATION_OK');
            mock.setStaticResource('callout:Adyen_Checkout/v69/payments', 'CEL_CALLOUT_REAUTH_ADYEN_OK');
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

            List<PaymentAuthorization> PayAuthList = [
                SELECT Id, Status, Amount, GatewayRefNumber
                FROM PaymentAuthorization
                ORDER BY CreatedDate DESC
            ];
            PayAuthCount = PayAuthList.size();
            System.assertEquals(1, PayAuthCount, 'Payment Authorizations Count should be 1');
            System.assertEquals('Processed', PayAuthList.get(0).status, 'Payment Authorizations Status should be Processed');

            // create Payment
            Payment payment = new Payment(
                Amount = PayAuthList.get(0).Amount,
                Status = 'Failed',
                ProcessingMode = 'External',
                Type = 'Capture',
                GatewayRefNumber = PayAuthList.get(0).GatewayRefNumber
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

            //Verifier que le reauth status du OPS est RE_AUTH_PENDING
            System.assertEquals(
                CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_PENDING,
                ops.cel_reauth_status__c,
                'OrderPaymentSummary reauth status is RE_AUTH_PENDING'
            );

            List<PaymentAuthorization> PayAuthList2 = [SELECT Id, Status, CreatedDate FROM PaymentAuthorization ORDER BY CreatedDate DESC];
            PayAuthCount = PayAuthList2.size();

            System.assertEquals(2, PayAuthCount, 'Payment Authorizations Count should be 2');
            System.assertEquals(
                CEL_OMS_Constants.PAYMENT_AUTH_STATUS_DRAFT,
                PayAuthList2.get(0).status,
                'New Payment Authorizations Status should be Draft'
            );
            System.assertEquals('Canceled', PayAuthList2.get(1).status, 'Old Payment Authorizations Status should be Canceled');
        }
    }

    @IsTest
    private static void test_reauthorization_adyen_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Integer PayAuthCount;
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            String store_external_reference = '101010101010';

            // API MOCK ALLOCATION
            MultiStaticResourceCalloutMock mock1 = new MultiStaticResourceCalloutMock();
            mock1.setStaticResource('callout:CEL_Algo/algo/api/v3/allocations/calculate-homedelivery', 'CEL_CALLOUT_ALGO_ALLOCATION_OK');
            mock1.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock1.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock1);
            // API MOCK REAUTHORIZATION
            MultiStaticResourceCalloutMock mock2 = new MultiStaticResourceCalloutMock();
            mock2.setStaticResource('callout:Adyen_Checkout/v69/payments', 'CEL_CALLOUT_REAUTH_ADYEN_KO');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_BAD_REQUEST);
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

            List<PaymentAuthorization> PayAuthList = [
                SELECT Id, Status, Amount, GatewayRefNumber
                FROM PaymentAuthorization
                ORDER BY CreatedDate DESC
            ];
            PayAuthCount = PayAuthList.size();
            System.assertEquals(1, PayAuthCount, 'Payment Authorizations Count should be 1');
            System.assertEquals('Processed', PayAuthList.get(0).status, 'Payment Authorizations Status should be Processed');

            // create Payment
            Payment payment = new Payment(
                Amount = PayAuthList.get(0).Amount,
                Status = 'Failed',
                ProcessingMode = 'External',
                Type = 'Capture',
                GatewayRefNumber = PayAuthList.get(0).GatewayRefNumber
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

            //Verifier que le reauth status du OPS est RE_AUTH_FAILED
            System.assertEquals(
                CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_FAILED,
                ops.cel_reauth_status__c,
                'OrderPaymentSummary reauth status is RE_AUTH_FAILED'
            );

            List<PaymentAuthorization> PayAuthList2 = [SELECT Id, Status, CreatedDate FROM PaymentAuthorization ORDER BY CreatedDate DESC];
            PayAuthCount = PayAuthList2.size();

            System.assertEquals(1, PayAuthCount, 'Payment Authorizations Count should be 1');
            System.assertEquals('Processed', PayAuthList2.get(0).status, 'Payment Authorizations Status should still Processed');

            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress FROM EmailMessage WHERE RelatedToId = :fo.Id];

            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals('test2@test.test', emailMessages.get(0).ToAddress, 'Email adresse should be test2@test.test');
        }
    }
    @IsTest
    private static void test_force_PBL_expiration() {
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
            mock.setStaticResource('CEL_CALLOUT_ADYEN_PBL_EXPIRATION_OK');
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

            cel_payment_link__c pLink = CEL_OMS_TestDataFactory.insertPaymentLinkTest();    

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
            
            orderSum.cel_payment_journey__c = CEL_OMS_Constants.PAYMENT_JOURNEY_PBL;
            orderSum.status = 'Allocation Failed';
            update orderSum;
            

            //link the PBL
           
            pLink.cel_order_summary_id__c = os.Id;
            pLink.cel_expiration_date__c = Datetime.now().addHours(2);
            update pLink;     
            
            ID jobID = System.enqueueJob(new CEL_SRV010_ForcePBLExpiration( os.Id )); 

            //END
            Test.stopTest();
          
            cel_payment_link__c pLinkUpdated = CEL_DM019_PaymentLink.getByOrderSummary(os.Id);
            OrderSummary orderSumAftreCancelation = CEL_DM001_OrderSummary.getById(os.Id);

            System.assertEquals(CEL_OMS_Constants.status_cancelled, pLinkUpdated.cel_status__c, 'PBL should be cancelled');
            System.assertEquals(CEL_OMS_Constants.status_canceled, orderSumAftreCancelation.Status, 'OS should be cancelled');

            List<OrderItemSummary> orderProductSummaries = CEL_DM012_OrderItemSummary.getByOrderSummaryId(orderSumAftreCancelation.Id);

            for (OrderItemSummary ois : orderProductSummaries) {
                System.assertEquals(CEL_OMS_Constants.status_canceled, ois.cel_status__c, 'OrderItemSummary should be cancelled ');
            }
        }
    }
}