/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 15-10-2024
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   28-08-2024   Ahmed JOUINI   Initial Version
 **/
@isTest
public with sharing class CEL_OMS_CreateDocument_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }
    @IsTest
    private static void testCreateDocumentWhenCreateEmailTrakingForFoReadyForPickup() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN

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
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            // Update fo
            fo.Status = 'Ready for Pickup';
            fo.cel_Y2_status__c = 'Sent';
            fo.cel_fulfillment_order_external_id__c = 'FRM0000041-01';

            update fo;

            Test.startTest();
            Map<String, Object> Params = new Map<String, Object>();
            Params.put('emailTemplateCode', 'FULFILLMENT_READY_FOR_PICKUP');
            Params.put('orderSummaryRecord', orderSum);
            Params.put('fulfillmentOrderRecord', fo);
            //create instance of Interview
            Flow.Interview.Celine_Subflow_Create_Email_Tracking createEmailTracking = new Flow.Interview.Celine_Subflow_Create_Email_Tracking(Params);

            //  Invoke start method
            createEmailTracking.start();
            Test.stopTest();
            FulfillmentOrder fulfillmentOrder = CEL_DM003_FulfillmentOrder.getById(fo.Id);
            List<cel_email_tracking__c> emailTrakingList = [
                SELECT Id, cel_external_id__c
                FROM cel_email_tracking__c
                WHERE cel_template__c = '050_FULFILLMENT_READY_FOR_PICKUP'
            ];
            List<cel_document__c> documents = [
                SELECT
                    Id,
                    CreatedDate,
                    cel_fulfillment_order__c,
                    cel_attachment_type__c,
                    cel_status__c,
                    cel_document_type__c,
                    cel_parent_email_tracking__c,
                    RecordType.Name
                FROM cel_document__c
            ];
            /****************Test Email Traking************************ */

                System.assertEquals(1, emailTrakingList.size(), 'emailTrakingList size should be 1');
                /****************tTest Document  Created************************ */
                System.assertEquals(
                    '050_FULFILLMENT_READY_FOR_PICKUP_' + fulfillmentOrder.OrderSummaryId + '_' + fo.Id,
                    emailTrakingList[0].cel_external_id__c,
                    'ExternalId should be: 050_FULFILLMENT_READY_FOR_PICKUP_' + fulfillmentOrder.OrderSummaryId + '_' + fo.Id
                );
                System.assertEquals(1, documents.size(), 'a Document should be created');
                System.assertEquals(emailTrakingList[0].Id, documents[0].cel_parent_email_tracking__c, 'a Document must be related to email traking');
                System.assertEquals('REC', documents[0].cel_document_type__c, 'a Document Type must be REC');
                System.assertEquals('CB', documents[0].cel_attachment_type__c, 'a Document Attatchment type must be CB');
            
        }
    }

    @IsTest
    private static void testCreateDocumentWhenCreateEmailTrakingForFoShipped() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN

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
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            // Update fo
            fo.Status = 'Shipped';
            fo.cel_Y2_status__c = 'Sent';
            fo.cel_fulfillment_order_external_id__c = 'FRM0000041-01';
            update fo;

            Test.startTest();
            Map<String, Object> Params = new Map<String, Object>();
            Params.put('emailTemplateCode', 'FULFILLMENT_SHIPPED');
            Params.put('orderSummaryRecord', orderSum);
            Params.put('fulfillmentOrderRecord', fo);

            //create instance of Interview
            Flow.Interview.Celine_Subflow_Create_Email_Tracking createEmailTracking = new Flow.Interview.Celine_Subflow_Create_Email_Tracking(Params);

            //  Invoke start method
            createEmailTracking.start();
            Test.stopTest();
            FulfillmentOrder fulfillmentOrder = CEL_DM003_FulfillmentOrder.getById(fo.Id);
            List<cel_email_tracking__c> emailTrakingList = [
                SELECT Id, cel_external_id__c
                FROM cel_email_tracking__c
                WHERE cel_template__c = '040_FULFILLMENT_SHIPPED'
            ];

            List<cel_document__c> documents = [
                SELECT
                    Id,
                    CreatedDate,
                    cel_fulfillment_order__c,
                    cel_attachment_type__c,
                    cel_status__c,
                    cel_document_type__c,
                    cel_parent_email_tracking__c,
                    RecordType.Name
                FROM cel_document__c
            ];
            /****************test email traking************************ */

            System.assertEquals(1, emailTrakingList.size(), 'emailTrakingList size should be 1');
            /****************test Document  Created************************ */
            System.assertEquals(
                    '040_FULFILLMENT_SHIPPED_' + fulfillmentOrder.OrderSummaryId + '_' + fo.Id,
                    emailTrakingList[0].cel_external_id__c,
                    'ExternalId should be: 040_FULFILLMENT_SHIPPED_' + fulfillmentOrder.OrderSummaryId + '_' + fo.Id
                );
            System.assertEquals(1, documents.size(), 'a Document should be created');
            System.assertEquals(emailTrakingList[0].Id, documents[0].cel_parent_email_tracking__c, 'a Document must be related to email traking');
            System.assertEquals('REC', documents[0].cel_document_type__c, 'a Document Type must be REC');
            System.assertEquals('CB', documents[0].cel_attachment_type__c, 'a Document Attatchment type must be CB');
           
        }
    }
}