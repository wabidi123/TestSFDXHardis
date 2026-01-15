/**
 * @description       : Unit test for Cancellation of OrederSummary that was in Fraud Check Pending since 15 days
 * @author            : Ismail Mallek
 * @group             : 
 * @last modified on  : 16-05-2024
 * @last modified by  : Ismail Mallek 
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   16-05-2024   Ismail Mallek   Initial Version
**/
@isTest
public class CEL_OMS_BAT009_Cancel_FraudPend_OS_Test {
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
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.SEAMLESS,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.Status, 'Order summary status should be Validated');

            //update OrderSummary
            os.Status = CEL_OMS_Constants.STATUS_FRAUD_CHECK_PENDING;
            update os;

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            cel_order_summary_history__c osHistory = [
                SELECT Id, CreatedDate, cel_order_summary_id__c, cel_new_value__c, cel_old_value__c
                FROM cel_order_summary_history__c
                WHERE
                    cel_new_value__c = :CEL_OMS_Constants.STATUS_FRAUD_CHECK_PENDING
                    AND cel_order_summary_id__r.Status = :CEL_OMS_Constants.STATUS_FRAUD_CHECK_PENDING
                LIMIT 1
            ];

            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.FRAUD_CHECK_PENDING_PE_TYPE,
                orderSum.Id,
                orderSum.Id
            );
            insert processE;

            //update Order summary History created date
            Datetime endDate = Datetime.now().addDays(-16);
            Test.setCreatedDate(osHistory.Id, endDate);
            update osHistory;
        }

    }

    @IsTest
    private static void testCancelFraudCheckPendingMoreFifteenDays() {
        // BEGIN
        Test.startTest();

        // Start the batch job
        Database.executeBatch(new CEL_OMS_BAT009_Cancel_FraudCheckPend_OS());

        //END
        Test.stopTest();
        Order order = [SELECT Id FROM Order];
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

        ProcessException pe = [SELECT Id, Status FROM ProcessException WHERE cel_type__c = :CEL_OMS_Constants.FRAUD_CHECK_PENDING_PE_TYPE LIMIT 1];

        System.assertEquals(CEL_OMS_Constants.status_canceled, orderSum.Status, 'OrdfdrSummary Status should be Canceled');
        System.assertEquals(CEL_OMS_Constants.status_resolved, pe.Status, 'ProcessException Status should be Resolved');
    }
}