/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 09-04-2025
 * @last modified by  : Quentin Debauaudringhien
 **/
@isTest
public class CEL_OMS_BAT010_BankPaymentPending_TEST {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();

        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';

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
            System.assertEquals('Validated', os.Status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            OrderPaymentSummary osPayment = [
                SELECT Id, CreatedDate, Type, CapturedAmount
                FROM OrderPaymentSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];

            FulfillmentOrder foCreated = [SELECT Id, CreatedDate FROM FulfillmentOrder WHERE OrderSummaryId = :os.Id LIMIT 1];

            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.FRAUD_CHECK_PENDING_PE_TYPE,
                orderSum.Id,
                orderSum.Id
            );
            insert processE;

            Test.setCreatedDate(osPayment.Id, System.now().addDays(-5));

            Test.setCreatedDate(foCreated.Id, System.now().addDays(-3));
            // update foCreated;
        }

    }

    @IsTest
    private static void testBankTransferPending_3days() {
        // BEGIN

        // Start the batch job
        Order order = [SELECT Id FROM Order];
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
        OrderPaymentSummary osPaymentupdated = [SELECT Id, CreatedDate, Type, CapturedAmount FROM OrderPaymentSummary LIMIT 1];

        Test.startTest();
        Database.executeBatch(new CEL_OMS_BAT010_BankPaymentPending());

        //END
        Test.stopTest();

        Task task = [SELECT Id FROM Task WHERE cel_order_summary__c = :os.Id AND cel_action_type__c = 'OOP' LIMIT 1];

        System.assertNotEquals(null, task, 'Task should exist');
    }

    @IsTest
    private static void testBankTransferPending_5days() {
        // BEGIN

        // Start the batch job
        Order order = [SELECT Id FROM Order];
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];

        FulfillmentOrder foToUpdate = [SELECT Id FROM FulfillmentOrder WHERE OrderSummaryId = :os.Id LIMIT 1];
        Test.setCreatedDate(foToUpdate.Id, System.now().addDays(-5));

        Test.startTest();
        Database.executeBatch(new CEL_OMS_BAT010_BankPaymentPending());

        //END
        Test.stopTest();

        ProcessException pe = [SELECT Id, Status FROM ProcessException WHERE cel_type__c = :CEL_OMS_Constants.OUTSTANDING_PAYMENT_PE_TYPE LIMIT 1];

        System.assertNotEquals(null, pe, 'PE should existe');
    }

    @IsTest
    private static void testBankTransferPending_3days_EMEA() {
        // BEGIN

        // Start the batch job
        Order order = [SELECT Id FROM Order];
        OrderSummary os = [SELECT Id, OriginalOrderId, Status, AccountId FROM OrderSummary WHERE OriginalOrderId = :order.Id];
        Account acc = [SELECT Id, RecordTypeId, cel_hierarchy_region__c, cel_store_code_Y2__c FROM Account WHERE Id = :os.AccountId];
        Id storeRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Store' LIMIT 1].Id;

        acc.RecordTypeId = storeRecordTypeId;
        update acc;

        acc.cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA';
        acc.cel_store_code_Y2__c = 'FR001';
        update acc;

        OrderPaymentSummary osPaymentupdated = [SELECT Id, CreatedDate, Type, CapturedAmount FROM OrderPaymentSummary LIMIT 1];

        Test.startTest();
        Database.executeBatch(new CEL_OMS_BAT010_BankPaymentPending());

        //END
        Test.stopTest();

        List<Task> tasks = [SELECT Id FROM Task WHERE cel_order_summary__c = :os.Id AND cel_action_type__c = 'OOP' LIMIT 1];

        System.assertEquals(true, tasks.isEmpty(), 'Task should NOT exist');
    }
}