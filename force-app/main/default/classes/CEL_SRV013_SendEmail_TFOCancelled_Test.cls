/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 13-03-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   29-05-2024   Ismail Mallek   Initial Version
 * 1.1  CELOMS-1834 : [ALERT EMAILS] Incoming Transfer KO Emails Sent To The Stores (rejected FO by the WHS)

 **/
@isTest
public with sharing class CEL_SRV013_SendEmail_TFOCancelled_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void testSendEmailClientRequestCancellation() {
     String storeRecordType = CEL_Constants.storeRecordType;
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // Context
            List<String> store_external_references = new List<String>{ 'to', 'from' };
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
                    cel_addr_1_country__c,
                    cel_store_preferred_communication_lang__c,
                    Phone
                FROM Account
                LIMIT 1
            ];
                
            List<Account> stores = new List<Account>();
            List<Schema.Location> locations = new List<Schema.Location>();
                //Account Store
                Account store = new Account(
                    cel_store_code_Y2__c = 'FR001',
                    Name = 'HAVANA' + 'to',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testto@test.test'
                );
                stores.add(store);
                //insert Location
                Schema.Location testLocation = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'to',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2to@test.test'
                );
                locations.add(testLocation);
        
                //Account Store
                Account store2 = new Account(
                    cel_store_code_Y2__c = 'FR0012',
                    Name = 'HAVANA' + 'from',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testfrom@test.test'
                );
                stores.add(store2);
                //insert Location
                Schema.Location testLocation2 = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'from',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2from@test.test'
                );
                locations.add(testLocation2);
            

            insert stores;
            insert locations;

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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status,cel_area__c FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //Check OrderSummary status is Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            //insert FulfillmentOrder
            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                FulfilledToCity = 'Paris',
                FulfilledToCountry = 'FR',
                FulfilledToPostalCode = '965214',
                FulfilledToStreet = '712 ST Paris',
                Status = 'Created',
                FulfilledFromLocationId = locations[0].Id,
                DeliveryMethodId = odm.Id
            );
            insert testFO;

            cel_transfer_fulfillment_order__c testTFO = new cel_transfer_fulfillment_order__c(
                cel_order_summary__c = os.Id,
                cel_parent_fulfillment__c = testFO.Id,
                cel_fulfilled_from_location__c = locations[1].Id,
                cel_fulfilled_to_location__c = locations[0].Id,
                cel_status__c = 'Delivered',
                cel_original_order__c = os.OriginalOrderId
            );
            insert testTFO;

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
                    FulfillmentOrderId = testFO.Id,
                    OrderItemId = oi.get(i).Id
                );
                fulOrderItems.add(fulOrderItem);
            }
            insert fulOrderItems;



            FulfillmentOrder fo = [SELECT Id FROM FulfillmentOrder WHERE Id = :testFO.Id LIMIT 1];
            fo.cel_Y2_status__c = 'Closed';
            fo.cel_reason_code__c = 'CLR';
            update fo;

            //END
            Test.stopTest();

            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress,CcAddress, cel_template_name__c FROM EmailMessage WHERE RelatedToId = :testFO.Id];
            Set<String> ccEmailList = CEL_OMS_Utils.getTemplateAssignation('CEL_OMS_TFO_Client_Request_Cancellation', 'CC', os.cel_area__c);

            Set<String> ccAddressSet = new Set<String>();
            for (EmailMessage email : emailMessages) {
                if (email.CcAddress != null) {
                    List<String> ccAddresses = email.CcAddress.split(',');
                    ccAddressSet.addAll(ccAddresses);
                }
            }
            // Verify that the CCemail was the same
            System.assertEquals(ccEmailList, ccAddressSet, 'CC address lists do not match');
            cel_transfer_fulfillment_order__c tfo = CEL_DM007_TransferFulfillmentOrder.getById(testTFO.Id);
            
            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals(
                tfo.cel_fulfilled_to_location__r.cel_email__c +
                '; ' +
                tfo.cel_fulfilled_from_location__r.cel_email__c,
                emailMessages.get(0).ToAddress,
                'Email adresse should be test Email adresse should be equal to TFO emails'
            );
            System.assertEquals('TFO_Client_Request_Cancellation', emailMessages[0].cel_Template_Name__c, 'EmailMessage template name should be TFO_Client_Request_Cancellation');
        }
    }

    @IsTest
    private static void testSendEmailIncomingTransfertKO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // Context
            List<String> store_external_references = new List<String>{ 'to', 'from' };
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
            List<Account> stores = new List<Account>();
            List<Schema.Location> locations = new List<Schema.Location>();
                //Account Store
                Account store = new Account(
                    cel_store_code_Y2__c = 'FR001',
                    Name = 'HAVANA' + 'to',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testto@test.test'
                );
                stores.add(store);
                //insert Location
                Schema.Location testLocation = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'to',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2to@test.test'
                );
                locations.add(testLocation);
        
                //Account Store
                Account store2 = new Account(
                    cel_store_code_Y2__c = 'FR0012',
                    Name = 'HAVANA' + 'from',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testfrom@test.test'
                );
                stores.add(store2);
                //insert Location
                Schema.Location testLocation2 = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'from',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2from@test.test'
                );
                locations.add(testLocation2);
            

            insert stores;
            insert locations;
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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status, cel_area__c FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //Check OrderSummary status is Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            //insert FulfillmentOrder
            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                FulfilledToCity = 'Paris',
                FulfilledToCountry = 'FR',
                FulfilledToPostalCode = '965214',
                FulfilledToStreet = '712 ST Paris',
                Status = 'Created',
                FulfilledFromLocationId = locations[0].Id,
                DeliveryMethodId = odm.Id
            );
            insert testFO;

            cel_transfer_fulfillment_order__c testTFO = new cel_transfer_fulfillment_order__c(
                cel_order_summary__c = os.Id,
                cel_parent_fulfillment__c = testFO.Id,
                cel_fulfilled_from_location__c = locations[1].Id,
                cel_fulfilled_to_location__c = locations[0].Id,
                cel_status__c = 'Delivered',
                cel_original_order__c = os.OriginalOrderId
            );
            insert testTFO;

            //orderItem
            List<OrderItem> oi = [SELECT Id FROM OrderItem];
            FulfillmentOrder fo = [SELECT Id, cel_fulfillment_order_external_id__c FROM FulfillmentOrder WHERE Id = :testFO.Id LIMIT 1];
            fo.status = 'Validated';
            fo.cel_Y2_status__c = 'Closed';
            fo.cel_reason_code__c = 'ITK';
            fo.cel_fulfillment_order_external_id__c = fo.cel_fulfillment_order_external_id__c + '_R1';
            update fo;

            //END
            Test.stopTest();
            FulfillmentOrder foUpdated = [
                SELECT Id, cel_fulfillment_order_external_id__c, Status, cel_reason_code__c
                FROM FulfillmentOrder
                WHERE Id = :testFO.Id
                LIMIT 1
            ];

            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress,CcAddress, cel_template_name__c FROM EmailMessage WHERE RelatedToId = :testFO.Id];
            Set<String> ccEmailList = CEL_OMS_Utils.getTemplateAssignation('CEL_OMS_TFO_Incoming_Transfer_KO_Cancellation', 'CC', os.cel_area__c);

            Set<String> ccAddressSet = new Set<String>();
            for (EmailMessage email : emailMessages) {
                if (email.CcAddress != null) {
                    List<String> ccAddresses = email.CcAddress.split(',');
                    ccAddressSet.addAll(ccAddresses);
                }
            }
            System.assertEquals(ccEmailList, ccAddressSet, 'CC address lists do not match');

            cel_transfer_fulfillment_order__c tfo = CEL_DM007_TransferFulfillmentOrder.getById(testTFO.Id);

            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals(
                tfo.cel_fulfilled_to_location__r.cel_email__c + '; ' + tfo.cel_fulfilled_from_location__r.cel_email__c,
                emailMessages.get(0).ToAddress,
                'Email adresse should be test Email adresse should be equal to TFO emails'
            );
            System.assertEquals('TFO_Client_Request_Cancellation', emailMessages[0].cel_Template_Name__c, 'EmailMessage template name should be TFO_Client_Request_Cancellation');
        }
    }
    @IsTest
    private static void testSendEmailIncomingTransfertKOByWHS() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // Context
            List<String> store_external_references = new List<String>{ 'to', 'from' };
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
            List<Account> stores = new List<Account>();
            List<Schema.Location> locations = new List<Schema.Location>();
                //Account Store
                Account store = new Account(
                    cel_store_code_Y2__c = 'FR001',
                    Name = 'HAVANA' + 'to',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testto@test.test'
                );
                stores.add(store);
                //insert Location
                Schema.Location testLocation = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'to',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2to@test.test'
                );
                locations.add(testLocation);
        
                //Account Store
                Account store2 = new Account(
                    cel_store_code_Y2__c = 'FR0012',
                    Name = 'HAVANA' + 'from',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testfrom@test.test'
                );
                stores.add(store2);
                //insert Location
                Schema.Location testLocation2 = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'from',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2from@test.test'
                );
                locations.add(testLocation2);
            

            insert stores;
            insert locations;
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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status, cel_area__c FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //Check OrderSummary status is Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            //insert FulfillmentOrder
            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                FulfilledToCity = 'Paris',
                FulfilledToCountry = 'FR',
                FulfilledToPostalCode = '965214',
                FulfilledToStreet = '712 ST Paris',
                Status = 'Created',
                FulfilledFromLocationId = locations[0].Id,
                DeliveryMethodId = odm.Id
            );
            insert testFO;

            cel_transfer_fulfillment_order__c testTFO = new cel_transfer_fulfillment_order__c(
                cel_order_summary__c = os.Id,
                cel_parent_fulfillment__c = testFO.Id,
                cel_fulfilled_from_location__c = locations[1].Id,
                cel_fulfilled_to_location__c = locations[0].Id,
                cel_status__c = 'Delivered',
                cel_original_order__c = os.OriginalOrderId
            );
            insert testTFO;

            //orderItem
            List<OrderItem> oi = [SELECT Id FROM OrderItem];
            FulfillmentOrder fo = [SELECT Id, cel_fulfillment_order_external_id__c FROM FulfillmentOrder WHERE Id = :testFO.Id LIMIT 1];
            fo.status = 'Validated';
            fo.cel_Y2_status__c = 'Closed';
            fo.cel_reason_code__c = 'STB';
            update fo;

            //END
            Test.stopTest();
            FulfillmentOrder foUpdated = [
                SELECT Id, cel_fulfillment_order_external_id__c, Status, cel_reason_code__c
                FROM FulfillmentOrder
                WHERE Id = :testFO.Id
                LIMIT 1
            ];

            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress,CcAddress, cel_template_name__c FROM EmailMessage WHERE RelatedToId = :testFO.Id];
            Set<String> ccEmailList = CEL_OMS_Utils.getTemplateAssignation('CEL_OMS_TFO_Incoming_Transfer_BLOCKED_Cancellation', 'CC', os.cel_area__c);

            Set<String> ccAddressSet = new Set<String>();
            for (EmailMessage email : emailMessages) {
                if (email.CcAddress != null) {
                    List<String> ccAddresses = email.CcAddress.split(',');
                    ccAddressSet.addAll(ccAddresses);
                }
            }
            System.assertEquals(ccEmailList, ccAddressSet, 'CC address lists do not match');

            cel_transfer_fulfillment_order__c tfo = CEL_DM007_TransferFulfillmentOrder.getById(testTFO.Id);

            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals(
                tfo.cel_fulfilled_to_location__r.cel_email__c + '; ' + tfo.cel_fulfilled_from_location__r.cel_email__c,
                emailMessages.get(0).ToAddress,
                'Email adresse should be test Email adresse should be equal to TFO emails'
            );
            System.assertEquals('TFO_Client_Request_Cancellation', emailMessages[0].cel_Template_Name__c, 'EmailMessage template name should be TFO_Client_Request_Cancellation');
        }
    }

    @IsTest
    private static void testSendEmailIncomingTransfertNotOk() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // Context
            List<String> store_external_references = new List<String>{ 'to', 'from' };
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
            List<Account> stores = new List<Account>();
            List<Schema.Location> locations = new List<Schema.Location>();
                //Account Store
                Account store = new Account(
                    cel_store_code_Y2__c = 'FR001',
                    Name = 'HAVANA' + 'to',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testto@test.test'
                );
                stores.add(store);
                //insert Location
                Schema.Location testLocation = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'to',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2to@test.test'
                );
                locations.add(testLocation);
        
                //Account Store
                Account store2 = new Account(
                    cel_store_code_Y2__c = 'FR0012',
                    Name = 'HAVANA' + 'from',
                    RecordTypeId = CEL_Constants.storeRtID,
                    cel_store_email__c = 'testfrom@test.test'
                );
                stores.add(store2);
                //insert Location
                Schema.Location testLocation2 = new Schema.Location(
                    Name = 'test Location',
                    cel_store_external_reference__c = 'from',
                    cel_store_status__c = 'OPEN',
                    cel_email__c = 'test2from@test.test'
                );
                locations.add(testLocation2);
            

            insert stores;
            insert locations;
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
            order.cel_country__c= 'FRA';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            //Check OrderSummary status is Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            //insert FulfillmentOrder
            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                FulfilledToCity = 'Paris',
                FulfilledToCountry = 'FR',
                FulfilledToPostalCode = '965214',
                FulfilledToStreet = '712 ST Paris',
                Status = 'Created',
                FulfilledFromLocationId = locations[0].Id,
                DeliveryMethodId = odm.Id
            );
            insert testFO;

            cel_transfer_fulfillment_order__c testTFO = new cel_transfer_fulfillment_order__c(
                cel_order_summary__c = os.Id,
                cel_parent_fulfillment__c = testFO.Id,
                cel_fulfilled_from_location__c = locations[1].Id,
                cel_fulfilled_to_location__c = locations[0].Id,
                cel_status__c = 'Validated',
                cel_original_order__c = os.OriginalOrderId
            );
            insert testTFO;

            //orderItem
            List<OrderItem> oi = [SELECT Id FROM OrderItem];
            FulfillmentOrder fo = [SELECT Id, cel_fulfillment_order_external_id__c FROM FulfillmentOrder WHERE Id = :testFO.Id LIMIT 1];
            fo.status = 'Validated';
            fo.cel_Y2_status__c = 'Closed';
            fo.cel_reason_code__c = 'ITK';
            fo.cel_fulfillment_order_external_id__c = fo.cel_fulfillment_order_external_id__c + '_R1';
            update fo;

            //END
            Test.stopTest();


            // we assert buy EmailMessage
            List<EmailMessage> emailMessages = [SELECT Id, Subject, RelatedToId, ToAddress, cel_template_name__c FROM EmailMessage WHERE RelatedToId = :testFO.Id];

            // Verify that the email was sent successfully
            System.assertEquals(1, emailMessages.size(), 'EmailMessage size should be 1');
            System.assertEquals('TFO_Client_Request_Cancellation', emailMessages[0].cel_Template_Name__c, 'EmailMessage template name should be TFO_Client_Request_Cancellation');
        }
    }
}