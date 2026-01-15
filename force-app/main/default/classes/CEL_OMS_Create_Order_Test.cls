@IsTest
public with sharing class CEL_OMS_Create_Order_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void createOrderTriggerTest() {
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

        Test.startTest();
        Order order = null;
        try {
            order = CEL_OMS_TestDataFactory.insertOrderTriggerKO(a, sc);
        } catch (Exception e) {
        }

        Test.stopTest();

        System.assertEquals(null, order, 'order should be null');
    }

    @IsTest
    private static void testCreateOrder_ValidationRule_OK() {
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
            //END
            Test.stopTest();

            // L'order existe et le cel_order_key doit etre != null
            System.assertNotEquals(null, order, 'request wrapper should not be null');
            System.assertNotEquals(null, order.cel_order_key__c, 'cel_order_key__c should not be null for E-commerce order');
        }
    }

    @IsTest
    private static void testCreateOrderCSC_ValidationRule_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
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

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = null;
            try {
                order = CEL_OMS_TestDataFactory.insertOrder(
                    a,
                    sc,
                    deliveryMethode_SalesChannel,
                    deliveryMethode_SalesChannel,
                    CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                    CEL_OMS_TestDataFactory.Channel.CSC,
                    CEL_OMS_TestDataFactory.status_KO
                );
            } catch (Exception e) {
            }
            //END
            Test.stopTest();

            System.assertEquals(null, order, 'order should be null');
        }
    }

    @IsTest
    private static void testOrderPaymentPending_3Days() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN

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
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.CSC,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            os.status = CEL_OMS_Constants.status_paymentPending;
            update os;

            cel_order_summary_history__c orderSumHistory = [
                SELECT Id, CreatedDate
                FROM cel_order_summary_history__c
                WHERE cel_order_summary_id__c = :os.Id AND cel_new_value__c = :CEL_OMS_Constants.status_paymentPending
            ][0];
            Datetime fourDaysAgo = Datetime.now().addDays(-4);
            Test.setCreatedDate(orderSumHistory.Id, fourDaysAgo);
            orderSumHistory = [
                SELECT Id, CreatedDate
                FROM cel_order_summary_history__c
                WHERE cel_order_summary_id__c = :os.Id AND cel_new_value__c = :CEL_OMS_Constants.status_paymentPending
            ][0];

            Test.startTest();
            Database.executeBatch(new CEL_OMS_BAT003_CancelPendingOrder());
            Test.stopTest();

            // Process Exception List
            ProcessException processE = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                os.Id,
                CEL_OMS_Constants.PAYMENT_PENDING_ORDER_PE_TYPE
            )[0];

            //GET last OS status
            os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            // ASSERTIONS
            System.assertEquals('New', processE.Status, 'a PE should be Rised');
            System.assertEquals(CEL_OMS_Constants.status_paymentPending, os.Status, 'OS should be Payment pending');
            System.assertEquals(
                'Payment pending for more than 3 days',
                processE.Description,
                'the PE should have the Descriptino field : Payment pending for more than 3 days'
            );
        }
    }

    @IsTest
    private static void testOrderPaymentPending_7Days() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN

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
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.CSC,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            os.status = CEL_OMS_Constants.status_paymentPending;
            update os;

            cel_order_summary_history__c orderSumHistory = [
                SELECT Id, CreatedDate
                FROM cel_order_summary_history__c
                WHERE cel_order_summary_id__c = :os.Id AND cel_new_value__c = 'Payment Pending'
            ][0];
            Datetime fourDaysAgo = Datetime.now().addDays(-8);
            Test.setCreatedDate(orderSumHistory.Id, fourDaysAgo);
            orderSumHistory = [
                SELECT Id, CreatedDate
                FROM cel_order_summary_history__c
                WHERE cel_order_summary_id__c = :os.Id AND cel_new_value__c = :CEL_OMS_Constants.status_paymentPending
            ][0];

            Test.startTest();
            Database.executeBatch(new CEL_OMS_BAT003_CancelPendingOrder());
            Test.stopTest();

            // Process Exception List
            List<ProcessException> processE = CEL_DM009_ProcessExcept.getOpenPEByOrderSummaryIdAndTypes(
                os.Id,
                new List<String>{ CEL_OMS_Constants.PAYMENT_PENDING_ORDER_PE_TYPE }
            );

            os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];

            // ASSERTIONS
            System.assertEquals(0, processE.size(), 'No PE should be found');
            System.assertEquals(CEL_OMS_Constants.status_canceled, os.status, 'Os should be Canceled since it\'s more than 7 days');
        }
    }

    @IsTest
    private static void testOrderPaymentPending_PBL() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN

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

            // Contact c = CEL_OMS_TestDataFactory.createContact(a);
            // Insert Lead
            Lead l = new Lead(LastName = 'Test', Company = 'Test', Status = 'Open - Not Contacted');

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
                CEL_OMS_TestDataFactory.Channel.CSC,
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

            os.status = CEL_OMS_Constants.status_paymentPending;
            update os;

            //authorization
            PaymentAuthorization pAuth = [SELECT Id FROM PaymentAuthorization][0];
            //order payment sum
            OrderPaymentSummary ops = [SELECT Id FROM OrderPaymentSummary WHERE OrderSummaryId = :os.Id][0];

            //link the PBL and update his expiration date
            // cel_payment_link__c pLink = [SELECT Id,cel_expiration_date__c from cel_payment_link__c][0];
            pLink.cel_authorization__c = pAuth.Id;
            pLink.cel_order_payment_summary_id__c = ops.Id;
            pLink.cel_expiration_date__c = Datetime.now().addHours(2);
            update pLink;

            Test.startTest();

            CEL_INV013_OMS_TaskCreation.CEL_FlowCreateTaskInput param = new CEL_INV013_OMS_TaskCreation.CEL_FlowCreateTaskInput();
            param.orderSummaryId = os.Id;
            param.fulfillmentOrderId = null;
            param.whatId = a.Id;
            param.whoId = l.Id;
            param.ownerId = u.Id;
            param.actionType = 'PBL';
            param.recordType = 'cel_clienteling_task';
            param.spokenLanguage = 'ENG';
            List<String> response = CEL_INV013_OMS_TaskCreation.createTask_Invocable(
                new List<CEL_INV013_OMS_TaskCreation.CEL_FlowCreateTaskInput>{ param }
            );
            Test.stopTest();

            // //GET PBL updated
            // pLink = [SELECT Id,cel_expiration_date__c, cel_status__c from cel_payment_link__c where Id = :pLink.Id][0];
            // //GET OS updated
            // os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            Task taskCreated = [SELECT Id, Status FROM Task WHERE cel_order_summary__c = :os.Id][0];
            // ASSERTIONS
            System.assertEquals('OPEN', taskCreated.Status, 'Task should be created');
            System.assertNotEquals(null, response, 'Task id should not be null');
        }
    }
}