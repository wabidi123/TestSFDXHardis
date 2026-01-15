/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 17-05-2024
 * @last modified by  : Ismail Mallek
**/
@IsTest
public class CEL_PaymentAllocationService_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void testPaymentAllocation() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannelHD = 'ExpressTestHD';
            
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
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelHD LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannelHD,
                deliveryMethode_SalesChannelHD,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // PRODUCTS
            List<Product2> listProduct = [
                SELECT Id, cel_color_gen_name__c
                FROM Product2
                WHERE cel_id_sku__c = 'A254FG874.40ZS.test'
            ];
            
            String orderId = String.valueOf(order.Id);
            
            // PRODUCTS
            List<Product2> listProducts = [
                SELECT Id, cel_color_gen_name__c
                FROM Product2
                WHERE cel_id_sku__c IN ('A254FG874.40ZS.test')
            ];
            System.assertEquals(listProducts.size(), 1, 'product list size should be 1');
            
            // PAYMENT GATEWAY
            PaymentGateway paymentGateway = [
                SELECT id, ExternalReference, MerchantCredentialId, PaymentGatewayName, PaymentGatewayProviderId, Status
                FROM PaymentGateway WHERE ExternalReference like '%CYBERSOURCE%'
            ][0];
            
            // Payment Group
            PaymentGroup paymentGroup = [SELECT Id, SourceObjectId FROM paymentGroup LIMIT 1];
            
            // insert second CardPaymentMethod
            CardPaymentMethod cardPaymentMethod = CEL_OMS_TestDataFactory.insertCardPaymentMethodTest(a, paymentGateway);
            List<CardPaymentMethod> cpMethods = [Select Id FROM CardPaymentMethod];
            
            List<Payment> paymentList = new List<Payment>();
            Payment payment1 = new Payment(
                Amount = 170,            
                ProcessingMode = 'External',
                Status = 'Processed',			
                PaymentGroupId = paymentGroup.id,
                AccountId = a.Id,
                PaymentMethodId = cpMethods.get(0).Id,
                PaymentGatewayId = paymentGateway.Id,
                CurrencyIsoCode = 'EUR',
                GatewayRefNumber = '6576363270216916204951',
                Type = 'Sale'
            );
            paymentList.add(payment1);
            Payment payment2 = new Payment(
                Amount = 130,            
                ProcessingMode = 'External',
                Status = 'Processed',			
                PaymentGroupId = paymentGroup.id,
                AccountId = a.Id,
                PaymentMethodId = cpMethods.get(1).Id,
                PaymentGatewayId = paymentGateway.Id,
                CurrencyIsoCode = 'EUR',
                GatewayRefNumber = '6576363270216916204951',
                Type = 'Sale'
            );
            paymentList.add(payment2);
            insert(paymentList);
            

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status, cel_is_multi_payment__c FROM OrderSummary WHERE OriginalOrderId = :orderId];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
            System.assertEquals(true, os.cel_is_multi_payment__c, 'Order summary isMultiPayment should true');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
            
            //insert FO
            FulfillmentOrder fo1 = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            
        	OrderItemSummary orderItemSummary = [SELECT OrderDeliveryGroupSummaryId FROM OrderItemSummary WHERE OrderSummaryId = :orderSum.Id LIMIT 1];
            OrderItem orderItem = [SELECT Id FROM OrderItem WHERE OrderId = :orderSum.OriginalOrderId LIMIT 1];
            FulfillmentOrder fo2 = CEL_OMS_TestDataFactory.insertFulfillmentOrderTest(order, a, orderSum, odm);
        	System.assertNotEquals(fo2.Id, null, 'fulfillmentOrder.Id must not be null');
            
            //FulfillmentOrderLineItems
            List<FulfillmentOrderLineItem> fulfillmentOrderLineItems = CEL_OMS_TestDataFactory.insertFulfillmentOrderLineItemTest(
                fo2,
                listProducts,
                orderItemSummary,
                orderItem
            );
            System.assertEquals(fulfillmentOrderLineItems.size(), 1, 'fulfillmentOrderLineItems list size should be 1.');
            
            // Call PaymentAllocationService
            CEL_PaymentAllocationService.createPaymentAllocation(orderSum.Id);
            
            //END
            Test.stopTest();
            
            List<FulfillmentOrder> FOs = CEL_DM003_FulfillmentOrder.getByOrderId(orderId);
            
            List<cel_payment_alloc__c> paymentAllocations = [SELECT Id, Name, CurrencyIsoCode, cel_fulfillment_order__c, cel_allocated_amount__c, cel_order_payment_summary__c, cel_status__c, cel_type__c FROM cel_payment_alloc__c order by CreatedDate];
            
            List<OrderPaymentSummary> orderPaymentSummaries = CEL_DM014_OrderPaymentSummary.getByOrderSumOrderedByBalanceAmount(orderSum.Id);

            System.assertEquals(2, FOs.size(), 'should be 2 FulfillmentOrder');
            System.assertEquals(3, paymentAllocations.size(), 'should be 3 Payment Allocations');
            System.assertEquals(100, paymentAllocations[0].cel_allocated_amount__c, 'Allocated Amount should be 100');
            System.assertEquals(fo2.Id, paymentAllocations[0].cel_fulfillment_order__c, 'FulfillmentOrder Id should be fo2 Id: ' + fo2.Id);
            System.assertEquals(70, paymentAllocations[1].cel_allocated_amount__c, 'Allocated Amount should be 70');
            System.assertEquals(fo1.Id, paymentAllocations[1].cel_fulfillment_order__c, 'FulfillmentOrder Id should be fo1 Id: ' + fo1.Id);
            System.assertEquals(130, paymentAllocations[2].cel_allocated_amount__c, 'Allocated Amount should be 130');
            System.assertEquals(fo1.Id, paymentAllocations[2].cel_fulfillment_order__c, 'FulfillmentOrder Id should be fo1 Id: ' + fo1.Id);
            System.assertEquals(orderPaymentSummaries[0].BalanceAmount, orderPaymentSummaries[0].cel_allocated_amount__c, 'BalanceAmount and allocatedAmount should be equal');
            System.assertEquals(orderPaymentSummaries[1].BalanceAmount, orderPaymentSummaries[1].cel_allocated_amount__c, 'BalanceAmount and allocatedAmount should be equal');
        }
    }

    @IsTest
    private static void testPaymentAllocation_oneFulfillmentRejected() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // The following code runs as user 'u'
            // BEGIN
            Test.startTest();

            // Context
            String deliveryMethode_SalesChannelHD = 'ExpressTestHD';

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
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelHD LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannelHD,
                deliveryMethode_SalesChannelHD,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // PRODUCTS
            List<Product2> listProduct = [
                SELECT Id, cel_color_gen_name__c
                FROM Product2
                WHERE cel_id_sku__c = 'A254FG874.40ZS.test'
            ];
            
            String orderId = String.valueOf(order.Id);
            
            // PRODUCTS
            List<Product2> listProducts = [
                SELECT Id, cel_color_gen_name__c
                FROM Product2
                WHERE cel_id_sku__c IN ('A254FG874.40ZS.test')
            ];
            System.assertEquals(listProducts.size(), 1, 'product list size should be 1');
            
            // PAYMENT GATEWAY
            PaymentGateway paymentGateway = [
                SELECT id, ExternalReference, MerchantCredentialId, PaymentGatewayName, PaymentGatewayProviderId, Status
                FROM PaymentGateway WHERE ExternalReference like '%CYBERSOURCE%'
            ][0];
            
            // Payment Group
            PaymentGroup paymentGroup = [SELECT Id, SourceObjectId FROM paymentGroup LIMIT 1];
            
            // insert second CardPaymentMethod
            CardPaymentMethod cardPaymentMethod = CEL_OMS_TestDataFactory.insertCardPaymentMethodTest(a, paymentGateway);
            List<CardPaymentMethod> cpMethods = [Select Id FROM CardPaymentMethod];
            
            List<Payment> paymentList = new List<Payment>();
            Payment payment1 = new Payment(
                Amount = 170,            
                ProcessingMode = 'External',
                Status = 'Processed',			
                PaymentGroupId = paymentGroup.id,
                AccountId = a.Id,
                PaymentMethodId = cpMethods.get(0).Id,
                PaymentGatewayId = paymentGateway.Id,
                CurrencyIsoCode = 'EUR',
                GatewayRefNumber = '6576363270216916204951',
                Type = 'Sale'
            );
            paymentList.add(payment1);
            Payment payment2 = new Payment(
                Amount = 130,            
                ProcessingMode = 'External',
                Status = 'Processed',			
                PaymentGroupId = paymentGroup.id,
                AccountId = a.Id,
                PaymentMethodId = cpMethods.get(1).Id,
                PaymentGatewayId = paymentGateway.Id,
                CurrencyIsoCode = 'EUR',
                GatewayRefNumber = '6576363270216916204951',
                Type = 'Sale'
            );
            paymentList.add(payment2);
            insert(paymentList);
            

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status, cel_is_multi_payment__c FROM OrderSummary WHERE OriginalOrderId = :orderId];
            //On vérifie que le status de l'order summary est bien Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
            System.assertEquals(true, os.cel_is_multi_payment__c, 'Order summary isMultiPayment should true');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
            
            //insert FO
            FulfillmentOrder fo1 = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            fo1.Status = 'Validated';
            update fo1;
            
        	OrderItemSummary orderItemSummary = [SELECT OrderDeliveryGroupSummaryId FROM OrderItemSummary WHERE OrderSummaryId = :orderSum.Id LIMIT 1];
            OrderItem orderItem = [SELECT Id FROM OrderItem WHERE OrderId = :orderSum.OriginalOrderId LIMIT 1];
            FulfillmentOrder fo2 = CEL_OMS_TestDataFactory.insertFulfillmentOrderTest(order, a, orderSum, odm);
        	System.assertNotEquals(fo2.Id, null, 'fulfillmentOrder.Id must not be null');
            
            //FulfillmentOrderLineItems
            List<FulfillmentOrderLineItem> fulfillmentOrderLineItems = CEL_OMS_TestDataFactory.insertFulfillmentOrderLineItemTest(
                fo2,
                listProducts,
                orderItemSummary,
                orderItem
            );
            System.assertEquals(fulfillmentOrderLineItems.size(), 1, 'fulfillmentOrderLineItems list size should be 1.');
            
            // Call PaymentAllocationService
            CEL_PaymentAllocationService.createPaymentAllocation(orderSum.Id);
            
            FulfillmentOrder foToReject = CEL_DM003_FulfillmentOrder.getById(fo1.Id);
            foToReject.cel_Y2_status__c = 'Closed';
            foToReject.cel_fulfillment_order_external_id__c = foToReject.cel_fulfillment_order_external_id__c + '_R1';
            update foToReject;
            
            FulfillmentOrder fo3 = [SELECT Id FROM FulfillmentOrder order By CreatedDate desc LIMIT 1];
            
            //END
            Test.stopTest();
            
            List<FulfillmentOrder> FOs = CEL_DM003_FulfillmentOrder.getByOrderId(orderId);
            
            List<cel_payment_alloc__c> paymentAllocations = [SELECT Id, Name, CurrencyIsoCode, cel_fulfillment_order__c, cel_allocated_amount__c, cel_order_payment_summary__c, cel_status__c, cel_type__c FROM cel_payment_alloc__c order by CreatedDate];
            
            List<OrderPaymentSummary> orderPaymentSummaries = CEL_DM014_OrderPaymentSummary.getByOrderSumOrderedByBalanceAmount(orderSum.Id);
            
            System.assertEquals('Active', paymentAllocations[0].cel_status__c, 'PaymentAllocation status should be Active');
            System.assertEquals('Inactive', paymentAllocations[1].cel_status__c, 'PaymentAllocation status should be Inactive');
            System.assertEquals('Inactive', paymentAllocations[2].cel_status__c, 'PaymentAllocation status should be Inactive');
            System.assertEquals(100, orderPaymentSummaries[0].cel_allocated_amount__c, 'allocatedAmount should be 100');
            System.assertEquals(0, orderPaymentSummaries[1].cel_allocated_amount__c, 'allocatedAmount should be 0');
        }
    }
}