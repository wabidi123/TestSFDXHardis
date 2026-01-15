/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 09-10-2024
 * Modifications Log
 * Ver   Date         Author          Modification
 **/
@IsTest
public with sharing class CEL_SRV002_TALEND_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void testExportFO_HD() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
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
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            //API MOCK CEGID
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_EXPORT_OK');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            //END
            Test.stopTest();
            //CEGID Response OK
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_EXPORT_OK'];
            CEL_WRP002_TalendResponse responseWrpOK = CEL_WRP002_TalendResponse.parse(sr.Body.toString());

            List<FulfillmentOrder> FOList = CEL_DM003_FulfillmentOrder.getByOrderId(order.Id);

            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            System.assertEquals(1, FOList.size(), 'Size of fulfillmentOrder list should be 1');
            //Verifier que le status du FO est EXPORTED
            System.assertEquals(CEL_OMS_Constants.status_exported, FOList.get(0).status, 'Fulfillment status is not Exported');
            //Verifier que la reponse Y2
            System.assertNotEquals(null, FOList.get(0).cel_date_create__c, 'Y2 date create should not be null');
            System.assertEquals(responseWrpOK.nbr, FOList.get(0).cel_y2_number__c, 'ERROR on Fulfillment Y2 Number');
            System.assertEquals(responseWrpOK.stump, FOList.get(0).cel_y2_stump__c, 'ERROR on Fulfillment Y2 Stump');
            System.assertEquals(responseWrpOK.type, FOList.get(0).cel_y2_type__c, 'ERROR on Fulfillment Y2 Type');
            System.assertEquals(responseWrpOK.numberDeposit, FOList.get(0).cel_y2_number_deposit__c, 'ERROR on Fulfillment Y2 Number Deposit');
            System.assertEquals(responseWrpOK.stumpDeposit, FOList.get(0).cel_y2_stump_deposit__c, 'ERROR on Fulfillment Y2 Stump Deposit');
        }
    }

    @IsTest
    private static void testExportFO_CC() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';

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
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            //API MOCK CEGID
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_EXPORT_OK');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            //END
            Test.stopTest();
            //CEGID Response OK
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_EXPORT_OK'];
            CEL_WRP002_TalendResponse responseWrpOK = CEL_WRP002_TalendResponse.parse(sr.Body.toString());

            List<FulfillmentOrder> FOList = CEL_DM003_FulfillmentOrder.getByOrderId(order.Id);

            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            System.assertEquals(1, FOList.size(), 'Size of fulfillmentOrder list should be 1');
            //Verifier que le status du FO est EXPORTED
            System.assertEquals(CEL_OMS_Constants.status_exported, FOList.get(0).status, 'Fulfillment status is not Exported');
            //Verifier que la reponse Y2
            System.assertEquals(responseWrpOK.nbr, FOList.get(0).cel_y2_number__c, 'ERROR on Fulfillment Y2 Number');
            System.assertEquals(responseWrpOK.stump, FOList.get(0).cel_y2_stump__c, 'ERROR on Fulfillment Y2 Stump');
            System.assertEquals(responseWrpOK.type, FOList.get(0).cel_y2_type__c, 'ERROR on Fulfillment Y2 Type');
            System.assertEquals(responseWrpOK.numberDeposit, FOList.get(0).cel_y2_number_deposit__c, 'ERROR on Fulfillment Y2 Number Deposit');
            System.assertEquals(responseWrpOK.stumpDeposit, FOList.get(0).cel_y2_stump_deposit__c, 'ERROR on Fulfillment Y2 Stump Deposit');
        }
    }

    @IsTest
    private static void testExportFO_HD_bankTransfer() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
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
                CEL_OMS_TestDataFactory.PaymentMethod.ALTERNATIVE_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //On test que le status de l'order summary est bien validé
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            //On test que le mode de paiement est bien un AlternativePaymentMethod
            OrderPaymentSummary paymentMethodType = [
                SELECT PaymentMethod.ImplementorType
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];
            System.assertEquals(
                paymentMethodType.PaymentMethod.ImplementorType,
                'AlternativePaymentMethod',
                'Payment method should be an AlternativePaymentMethod'
            );

            //On test que le type est bien Bank transfer
            RecordType alternative = [SELECT DeveloperName FROM RecordType WHERE SobjectType = 'AlternativePaymentMethod' AND name = 'Bank Transfer'];
            System.assertEquals(alternative.DeveloperName, 'Bank_Transfer', 'alternative.DeveloperName should be bank transfer');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            //API MOCK CEGID
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_EXPORT_OK');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            //END
            Test.stopTest();
            //CEGID Response OK
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_EXPORT_OK'];
            CEL_WRP002_TalendResponse responseWrpOK = CEL_WRP002_TalendResponse.parse(sr.Body.toString());

            List<FulfillmentOrder> FOList = CEL_DM003_FulfillmentOrder.getByOrderId(order.Id);

            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            System.assertEquals(1, FOList.size(), 'Size of fulfillmentOrder list should be 1');
            //Verifier que le status du FO est EXPORTED
            System.assertEquals(CEL_OMS_Constants.status_exported, FOList.get(0).status, 'Fulfillment status is not Exported');
            //Verifier que la reponse Y2
            System.assertEquals(responseWrpOK.nbr, FOList.get(0).cel_y2_number__c, 'ERROR on Fulfillment Y2 Number');
            System.assertEquals(responseWrpOK.stump, FOList.get(0).cel_y2_stump__c, 'ERROR on Fulfillment Y2 Stump');
            System.assertEquals(responseWrpOK.type, FOList.get(0).cel_y2_type__c, 'ERROR on Fulfillment Y2 Type');
            System.assertEquals(responseWrpOK.numberDeposit, FOList.get(0).cel_y2_number_deposit__c, 'ERROR on Fulfillment Y2 Number Deposit');
            System.assertEquals(responseWrpOK.stumpDeposit, FOList.get(0).cel_y2_stump_deposit__c, 'ERROR on Fulfillment Y2 Stump Deposit');
        }
    }

    @IsTest
    private static void testExportFO_HD_Paypal() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            // BEGIN
            Test.startTest();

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
                CEL_OMS_TestDataFactory.PaymentMethod.DIGITAL_WALLET,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            OrderPaymentSummary paymentMethodType = [
                SELECT PaymentMethod.ImplementorType
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];
            System.assertEquals(paymentMethodType.PaymentMethod.ImplementorType, 'DigitalWallet', 'Payment method should be DigitalWallet');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            //API MOCK CEGID
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_EXPORT_OK');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            //END
            Test.stopTest();
            //CEGID Response OK
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_EXPORT_OK'];
            CEL_WRP002_TalendResponse responseWrpOK = CEL_WRP002_TalendResponse.parse(sr.Body.toString());

            List<FulfillmentOrder> FOList = CEL_DM003_FulfillmentOrder.getByOrderId(order.Id);

            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            System.assertEquals(1, FOList.size(), 'Size of fulfillmentOrder list should be 1');
            //Verifier que le status du FO est EXPORTED
            System.assertEquals(CEL_OMS_Constants.status_exported, FOList.get(0).status, 'Fulfillment status is not Exported');
            //Verifier que la reponse Y2
            System.assertEquals(responseWrpOK.nbr, FOList.get(0).cel_y2_number__c, 'ERROR on Fulfillment Y2 Number');
            System.assertEquals(responseWrpOK.stump, FOList.get(0).cel_y2_stump__c, 'ERROR on Fulfillment Y2 Stump');
            System.assertEquals(responseWrpOK.type, FOList.get(0).cel_y2_type__c, 'ERROR on Fulfillment Y2 Type');
            System.assertEquals(responseWrpOK.numberDeposit, FOList.get(0).cel_y2_number_deposit__c, 'ERROR on Fulfillment Y2 Number Deposit');
            System.assertEquals(responseWrpOK.stumpDeposit, FOList.get(0).cel_y2_stump_deposit__c, 'ERROR on Fulfillment Y2 Stump Deposit');
        }
    }

    @IsTest
    private static void testExportFO_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';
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
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            //API MOCK CEGID
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_EXPORT_KO');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_SERVER_ERROR);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            //END
            Test.stopTest();

            //CEGID Response KO
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_EXPORT_KO'];
            CEL_WRP002_TalendResponse responseWrpKO = CEL_WRP002_TalendResponse.parse(sr.Body.toString());

            List<FulfillmentOrder> FOList = CEL_DM003_FulfillmentOrder.getByOrderId(order.Id);

            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            System.assertEquals(1, FOList.size(), 'Size of fulfillmentOrder list should be 1');
            //Verifier que le status du FO est différent d'EXPORTED
            System.assertNotEquals(CEL_OMS_Constants.status_exported, FOList.get(0).status, 'Fulfillment status is Exported');
            //Verifier que la reponse Y2
            System.assertEquals(null, FOList.get(0).cel_y2_number__c, 'ERROR on Fulfillment Y2 Number : Should not be fulfilled');
            System.assertEquals(null, FOList.get(0).cel_y2_stump__c, 'ERROR on Fulfillment Y2 Stump  : Should not be fulfilled');
            System.assertEquals(null, FOList.get(0).cel_y2_type__c, 'ERROR on Fulfillment Y2 Type  : Should not be fulfilled');
            System.assertEquals(responseWrpKO.numberDeposit, FOList.get(0).cel_y2_number_deposit__c, 'Y2 Number Deposit should be fulfilled');
            System.assertEquals(responseWrpKO.stumpDeposit, FOList.get(0).cel_y2_stump_deposit__c, 'Y2 Stump Deposit should be fulfilled');
        }
    }

    @IsTest
    /*Test Class to test good handling of Talend both error messages*/
    private static void testExportFO_KO_BIS() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';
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
            System.assertEquals(os.status, 'Validated', 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(fo.Id, null);

            //API MOCK CEGID
            StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
            mock2.setStaticResource('CEL_CALLOUT_EXPORT_KO_BIS');
            mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_SERVER_ERROR);
            mock2.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock2);

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            //END
            Test.stopTest();

            //CEGID Response KO
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_EXPORT_KO_BIS'];
            CEL_WRP002_TalendRespError responseWrpKO = CEL_WRP002_TalendRespError.parse(sr.Body.toString());
            List<FulfillmentOrder> FOList = CEL_DM003_FulfillmentOrder.getByOrderId(order.Id);
            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            System.assertEquals(1, FOList.size(), 'Size of fulfillmentOrder list should be 1');
            //Verifier que le status du FO est différent d'EXPORTED
            System.assertNotEquals(CEL_OMS_Constants.status_exported, FOList.get(0).status, 'Fulfillment status is Exported');
            //Verifier que la reponse Y2
            System.assertEquals(null, FOList.get(0).cel_y2_number__c, 'ERROR on Fulfillment Y2 Number : Should not be fulfilled');
            System.assertEquals(null, FOList.get(0).cel_y2_stump__c, 'ERROR on Fulfillment Y2 Stump  : Should not be fulfilled');
            System.assertEquals(null, FOList.get(0).cel_y2_type__c, 'ERROR on Fulfillment Y2 Type  : Should not be fulfilled');
            System.assertEquals(responseWrpKO.numberDeposit, FOList.get(0).cel_y2_number_deposit__c, 'Y2 Number Deposit should be fulfilled');
            System.assertEquals(responseWrpKO.stumpDeposit, FOList.get(0).cel_y2_stump_deposit__c, 'Y2 Stump Deposit should be fulfilled');

            //Tester que la PE s'est crée avec les infos retournées par Talend (MOCK).
            Set<Id> fulIds = new Map<Id, FulfillmentOrder>(FOList).keyset();
            List<ProcessException> createdPeAfterKO = CEL_DM009_ProcessExcept.getByFulfillmentIds(fulIds);

            CEL_OMS_ProcessException_information__mdt peMetadata = CEL_OMS_Utils.getProcessExceptionMetadata(
                CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE
            );

            System.assertEquals(
                CEL_OMS_Utils.concatInfos(peMetadata.cel_message__c, responseWrpKO.getMessage()),
                createdPeAfterKO.get(0).Message,
                'Talend Response is not well mapped !'
            );
        }
    }

    /**
     * @description
     * @author Ismail Mallek | 17-04-2024
     **/
    @IsTest
    private static void testExportFO_with_Tax_lines() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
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
            OrderSummary os = [SELECT Id, OriginalOrderId, cel_external_sales_reference__c, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            FulfillmentOrderLineItem FulfillmentOrderLineItem = [
                SELECT Id, OrderItemId
                FROM FulfillmentOrderLineItem
                WHERE FulfillmentOrderId = :fo.Id
            ][0];
            List<OrderItemTaxLineItemSummary> taxLineItems = [
                SELECT Id, Amount
                FROM OrderItemTaxLineItemSummary
                WHERE OriginalOrderItemTaxLineItem.OrderItem.Id = :FulfillmentOrderLineItem.OrderItemId
            ];
            List<FulfillmentOrderItemTax> fulfillmentTaxLineItems = new List<FulfillmentOrderItemTax>();
            if (!taxLineItems.isEmpty()) {
                for (OrderItemTaxLineItemSummary taxLineItem : taxLineItems) {
                    FulfillmentOrderItemTax fulfillmentTaxLineItem = new FulfillmentOrderItemTax(
                        FulfillmentOrderLineItemId = FulfillmentOrderLineItem.Id, // Par exemple, tu peux ajuster selon tes besoins
                        OrderItemTaxLineItemSummaryId = taxLineItem.Id,
                        FulfillmentOrderId = fo.Id,
                        Type = 'Estimated',
                        Amount = taxLineItem.Amount,
                        Rate = 0.20,
                        TaxEffectiveDate = Date.today()
                    );
                    fulfillmentTaxLineItems.add(fulfillmentTaxLineItem);
                }
                insert fulfillmentTaxLineItems;
            }

            //END
            Test.stopTest();

            FulfillmentOrder fulfillment = CEL_DM003_FulfillmentOrder.getById(fo.Id);
            CEL_WRP002_TalendExportFO_Request exportFORequestWR = CEL_EM002_TALEND.buildTalendFORequest(orderSum, fulfillment, null, null);

            Boolean federalTaxLineExist = false;
            Boolean provincialTaxLineExist = false;

            for (
                CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentTaxeLine taxLine : exportFORequestWR.fulfillmentOrder[0]
                    .fulfillmentOrderLine[0]
                    .fulfillmentTaxeLines
            ) {
                if (taxLine.type == 'Federal' && taxLine.amount == 200.0) {
                    federalTaxLineExist = true;
                }
                if (taxLine.type == 'Provincial' && taxLine.amount == 90.0) {
                    provincialTaxLineExist = true;
                }
            }

            // Assertion to check the existance of tax lines in export FO query
            System.assertEquals(true, federalTaxLineExist, 'Federal tax line should be present');
            System.assertEquals(true, provincialTaxLineExist, 'Provincial tax line should be present');
            System.assertEquals(exportFORequestWR.externalSaleReference, os.cel_external_sales_reference__c, 'externalSaleReference must mapped');
        }
    }
}