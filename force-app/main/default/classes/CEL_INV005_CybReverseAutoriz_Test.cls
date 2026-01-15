@isTest
public with sharing class CEL_INV005_CybReverseAutoriz_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @isTest
    static void testReverseAutorization_Invocable_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_REVERSAL_AUTHORIZATION_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_CREATED);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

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
                    BillingAddress,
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
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id LIMIT 1];
            //Check OrderSummary status is Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // Update OrderSummary Status to Canceled
            os.Status = 'Canceled';
            update os;

            Test.stopTest();

            // OrderPaymentSummary
            OrderPaymentSummary ops = [
                SELECT Id, AuthorizationAmount, AuthorizationReversalAmount
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];
            // PaymentAuthorization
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
    static void testReverseAutorization_Invocable_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        list<ProcessException> peList = [SELECT id FROM ProcessException];
        Integer peCount = peList.size();

        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_CYBERSOURCE_REVERSAL_AUTHORIZATION_KO');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_BAD_REQUEST);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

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
                    BillingAddress,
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
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id LIMIT 1];
            //Check OrderSummary status is Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // Update OrderSummary Status to Canceled
            os.Status = 'Canceled';
            update os;

            Test.stopTest();

            //OrderPaymentSummary
            OrderPaymentSummary ops = [
                SELECT Id, AuthorizationAmount, AuthorizationReversalAmount
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];

            //Payment Authorization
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
}