/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 10-10-2024
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   09-10-2024   Ahmed JOUINI   Initial Version
 **/

@IsTest
public with sharing class CEL_OMS_BAT011_LinkFoToTran_TEST {
    public CEL_OMS_BAT011_LinkFoToTran_TEST() {
    }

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

            // Update fo
            fo.Status = 'Ready for Pickup';
            fo.cel_Y2_status__c = 'Prepared';
            fo.cel_invoice_num__c = 'DEW02-14056';
            fo.cel_transaction_linked__c = false;
            update fo;

            // Insert cel_Transaction__c with matching SID
            cel_Transaction__c trans = new cel_Transaction__c(
                Name = 'a0C6900004YYR45',
                cel_transaction_sid__c = 'FFODEW0214056',
                cel_fulfillment__c = null,
                cel_AccountId__c = a.Id // linking the Account to the transaction
            );
            insert trans;
        }
    }

    @IsTest
    public static void testLinkFulfillmentToTransaction() {
        // Run the batch
        Test.startTest();
        Database.executeBatch(new CEL_OMS_BAT011_LinkFoToTransaction());
        Test.stopTest();

        cel_Transaction__c linkedTransaction = [
            SELECT
                cel_fulfillment__c,
                cel_fulfillment_order_number__c,
                cel_delivery_datetime__c,
                cel_purchase_store__c,
                cel_sales_channel__c,
                cel_order_number__c
            FROM cel_Transaction__c
            WHERE cel_transaction_sid__c = 'FFODEW0214056'
            LIMIT 1
        ];
        FulfillmentOrder fo = [
            SELECT Id
            FROM FulfillmentOrder
            WHERE cel_fulfillment_transaction_sid__c = 'FFODEW0214056'
            LIMIT 1
        ];

        System.assertNotEquals(null, linkedTransaction.cel_fulfillment__c, 'FulfillmentOrder should Not be null');
        System.assertEquals(fo.Id, linkedTransaction.cel_fulfillment__c, 'FulfillmentOrder should be linked to the transaction');

        FulfillmentOrder linkedFulfillment = [
            SELECT
                Id,
                cel_fulfillment_transaction_sid__c,
                cel_fulfillment_order_external_id__c,
                cel_delivery_datetime__c,
                OrderSummary.cel_purchase_store__c,
                OrderSummary.cel_sales_channel__c,
                OrderSummary.OrderNumber
            FROM FulfillmentOrder
            WHERE Id = :linkedTransaction.cel_fulfillment__c
        ];

        System.assertEquals('FFODEW0214056', linkedFulfillment.cel_fulfillment_transaction_sid__c, 'Fulfillment SID should match');

        System.assertEquals(
            linkedFulfillment.cel_delivery_datetime__c,
            linkedTransaction.cel_delivery_datetime__c,
            'Delivery date/time must match FO'
        );

        System.assertEquals(
            linkedFulfillment.OrderSummary.cel_purchase_store__c,
            linkedTransaction.cel_purchase_store__c,
            'Purchase store must match OrderSummary'
        );

        System.assertEquals(
            linkedFulfillment.OrderSummary.cel_sales_channel__c,
            linkedTransaction.cel_sales_channel__c,
            'Sales channel must match OrderSummary'
        );

        System.assertEquals(
            linkedFulfillment.OrderSummary.OrderNumber,
            linkedTransaction.cel_order_number__c,
            'Order number must match OrderSummary'
        );
    }
}