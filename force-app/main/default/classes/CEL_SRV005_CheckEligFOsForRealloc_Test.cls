/**
 * @File Name          : CEL_SRV005_CheckEligibleFOsForRealloc_Test.cls
 * @Description        : Test Class for CEL_SRV005_CheckEligibleFOsForRealloc.cls.
 * @Author             : Amine KHARMACH
 * * @Created Date     : 20-01-2023
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 17-05-2024
 * Ver       Date            Author      		    Modification
 * 1.0    20/01/2023      Amine KHARMACH          Initial Version
 **/
@isTest
public with sharing class CEL_SRV005_CheckEligFOsForRealloc_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    public static void OneFORejectedForOS() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            // Get Created Account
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
                WHERE ownerId = :u.Id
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

            // Get Created OrderSummary
            OrderSummary orderSum = [SELECT Id, OriginalOrderId, Status, OrderNumber FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', orderSum.status, 'Order summary status should be Validated');

            // Simulate Allocation Failed
            orderSum.Status = 'Allocation Failed';
            update orderSum;

            FulfillmentOrder fulCaseOne = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            fulCaseOne.cel_Y2_status__c = 'Closed';
            fulCaseOne.status = 'Rejected';
            fulCaseOne.cel_fulfillment_order_external_id__c = orderSum.OrderNumber + '-01_R1';
            fulCaseOne.cel_fo_original_ref__c = 'Test-01';
            update fulCaseOne;

            List<FulfillmentOrder> fulList = [
                SELECT
                    ID,
                    OrderSummaryId,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :fulCaseOne.Id
            ];
           
            CEL_SRV005_CheckEligibleFOsForRealloc.checkEligibleReallocField(fulList);
            Test.stopTest();

            List<FulfillmentOrder> fulListAfter = [
                SELECT
                    ID,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :fulCaseOne.Id
            ];            
            System.assertEquals(1, fulListAfter.size(), 'Size of fulfillmentOrder list should be 1');
            System.assert(fulListAfter.get(0).cel_elligible_for_realloc__c == true, 'Fulfillment elligible for reallocation must be true');
        }
    }

    @IsTest
    static void sameShipmentsWithTwoRejectedFOs() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            // Get Created Account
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
                WHERE ownerId = :u.Id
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

            // Get Created OrderSummary
            OrderSummary orderSum = [SELECT Id, OriginalOrderId, Status, OrderNumber FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', orderSum.status, 'Order summary status should be Validated');

            // Simulate Allocation Failed
            orderSum.Status = 'Allocation Failed';
            update orderSum;

            FulfillmentOrder fulCaseOne = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            fulCaseOne.cel_Y2_status__c = 'Closed';
            fulCaseOne.status = 'Rejected';
            fulCaseOne.cel_fulfillment_order_external_id__c = orderSum.OrderNumber + '-01_R1';
            fulCaseOne.cel_fo_original_ref__c = 'Test-01';
            update fulCaseOne;

            FulfillmentOrder fulCaseTwo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            fulCaseTwo.cel_Y2_status__c = 'Closed';
            fulCaseTwo.status = 'Rejected';
            fulCaseTwo.cel_fulfillment_order_external_id__c = orderSum.OrderNumber + '-01_R2';
            fulCaseTwo.cel_retry_counter_allocation__c = 1;
            fulCaseTwo.cel_fo_original_ref__c = 'Test-01';
            update fulCaseTwo;

            List<FulfillmentOrder> fulList = [
                SELECT
                    ID,
                    OrderSummaryId,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND (Id = :fulCaseOne.Id OR Id = :fulCaseTwo.Id)
            ];

            CEL_SRV005_CheckEligibleFOsForRealloc.checkEligibleReallocField(fulList);
            Test.stopTest();

            FulfillmentOrder fulOneAfter = [
                SELECT
                    ID,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :fulCaseOne.Id
            ];
            FulfillmentOrder fulTwoAfter = [
                SELECT
                    ID,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :fulCaseTwo.Id
            ];
            System.assert(fulOneAfter.cel_elligible_for_realloc__c == false, 'Fulfillment elligible for reallocation must be false');
            System.assert(fulTwoAfter.cel_elligible_for_realloc__c == true, 'Fulfillment elligible for reallocation must be true');
        }
    }

    @IsTest
    static void splitShipmentsWithOneRejectedAndThreeRejected() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            // Get Created Account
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
                WHERE ownerId = :u.Id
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

            // Get Created OrderSummary
            OrderSummary orderSum = [SELECT Id, OriginalOrderId, Status, OrderNumber FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', orderSum.status, 'Order summary status should be Validated');

            // Simulate Allocation Failed
            orderSum.Status = 'Allocation Failed';
            update orderSum;

            FulfillmentOrder ful = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            ful.cel_Y2_status__c = 'Closed';
            ful.status = 'Rejected';
            ful.cel_fulfillment_order_external_id__c = orderSum.OrderNumber + '-01_R1';
            ful.cel_fo_original_ref__c = 'Test-01';
            update ful;

            FulfillmentOrder fulTwo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            fulTwo.cel_Y2_status__c = 'Closed';
            fulTwo.status = 'Rejected';
            fulTwo.cel_fulfillment_order_external_id__c = orderSum.OrderNumber + '-02_R1';
            fulTwo.cel_fo_original_ref__c = 'Test-02';
            update fulTwo;

            FulfillmentOrder fulTwo2 = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            fulTwo2.cel_Y2_status__c = 'Closed';
            fulTwo2.status = 'Rejected';
            fulTwo2.cel_retry_counter_allocation__c = 1;
            fulTwo2.cel_fulfillment_order_external_id__c = orderSum.OrderNumber + '-02_R2';
            fulTwo2.cel_fo_original_ref__c = 'Test-02';
            update fulTwo2;

            FulfillmentOrder fulTwo3 = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            fulTwo3.cel_Y2_status__c = 'Closed';
            fulTwo3.status = 'Rejected';
            fulTwo3.cel_retry_counter_allocation__c = 2;
            fulTwo3.cel_fulfillment_order_external_id__c = orderSum.OrderNumber + '-02_R3';
            fulTwo3.cel_fo_original_ref__c = 'Test-02';
            update fulTwo3;
            Test.stopTest();

            List<FulfillmentOrder> fulList = [
                SELECT
                    ID,
                    OrderSummaryId,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND (Id = :ful.Id OR Id = :fulTwo.Id OR Id = :fulTwo2.Id OR Id = :fulTwo3.Id)
            ];

            CEL_SRV005_CheckEligibleFOsForRealloc.checkEligibleReallocField(fulList);

            FulfillmentOrder fulAfter = [
                SELECT
                    ID,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :ful.Id
            ];
            FulfillmentOrder fulTwoAfter = [
                SELECT
                    ID,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :fulTwo.Id
            ];
            FulfillmentOrder fulTwo2After = [
                SELECT
                    ID,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :fulTwo2.Id
            ];
            FulfillmentOrder fulTwo3After = [
                SELECT
                    ID,
                    cel_Y2_status__c,
                    cel_fo_original_ref__c,
                    cel_retry_counter_allocation__c,
                    cel_fulfillment_order_external_id__c,
                    Status,
                    cel_elligible_for_realloc__c
                FROM FulfillmentOrder
                WHERE Status = 'Rejected' AND Id = :fulTwo3.Id
            ];

            System.assert(fulAfter.cel_elligible_for_realloc__c == true, 'Fulfillment elligible for reallocation must be true');
            System.assert(fulTwoAfter.cel_elligible_for_realloc__c == false, 'Fulfillment elligible for reallocation must be false');
            System.assert(fulTwo2After.cel_elligible_for_realloc__c == false, 'Fulfillment elligible for reallocation must be false');
            System.assert(fulTwo3After.cel_elligible_for_realloc__c == true, 'Fulfillment elligible for reallocation must be true');
        }
    }
}