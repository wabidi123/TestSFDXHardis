@isTest
private class CEL_OMS_Task_Helper_TEST {

    static Map<String, CEL_OMS_Task_information__mdt> TaskOmsContent = CEL_CustomMetadataMgr.getOmsTasksMetadatas();

    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void test_Translate_task() {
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

            // TEST CASE
            // Get Account
            Account a = [
                SELECT
                    Id,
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

            // Update Order status
            order.Status = 'Created';
            update order;

            // Get OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            // Insert FulfillmentOrder
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);

            // Verify FulfillmentOrder exists
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            FulfillmentOrder foCreated = CEL_DM003_FulfillmentOrder.getById(fo.Id);

            // Get Task Queue
            List<Group> gr = [SELECT Id, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName = 'cel_ecom_task_assignation'];

            // Create Task
            Task aTask = CEL_OMS_Task_Helper.createTask(
                orderSum,
                foCreated,
                orderSum.AccountId,
                null,
                gr.get(0).Id,
                null,
                'OPU',
                'cel_clienteling_task',
                null
            );
            aTask.cel_owner_store__c = 'FR001';
            insert aTask;

            // Verify Task creation
            Task taskCreated = [SELECT Id, Subject FROM Task WHERE cel_order_summary__c = :orderSum.Id];
            System.assertEquals(
                TaskOmsContent.get('OPU').cel_subject_ENG__c,
                taskCreated.Subject,
                'Task OPU should be translated'
            );

            // Get English user
            User userTranslate = [
                SELECT Id, Name
                FROM User
                WHERE cel_Retail_User_Spoken_Language__c = 'JPN' AND IsActive = true
                LIMIT 1
            ];

            // Update Task Owner
            aTask.OwnerId = userTranslate.Id;
            update aTask;

            Test.stopTest();

            // Verify Task translation
            taskCreated = [SELECT Id, Subject FROM Task WHERE Id = :aTask.Id];
            System.assertEquals(
                TaskOmsContent.get('OPU').cel_subject_JPN__c,
                taskCreated.Subject,
                'Task OPU should be translated'
            );
        }
    }
}