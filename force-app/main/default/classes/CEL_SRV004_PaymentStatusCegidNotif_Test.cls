/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 17-05-2024
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   24-05-2024   Ismail Mallek   Initial Version
 **/
@IsTest
public with sharing class CEL_SRV004_PaymentStatusCegidNotif_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }

    @IsTest
    private static void testBatch_export_paiement() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            Test.setMock(HttpCalloutMock.class, createMock());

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

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            //BATCH LAUNCH
            Database.executeBatch(new CEL_OMS_BAT002_AutomaticPaiementExport());

            //END
            Test.stopTest();
            //CEGID Response OK
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_EXPORT_OK'];
            // CEL_WRP002_TalendResponse responseWrpOK = CEL_WRP002_TalendResponse.parse(sr.Body.toString());
            List<FulfillmentOrder> FOList = [
                SELECT
                    Id,
                    Status,
                    FulfillmentOrderNumber,
                    cel_y2_number__c,
                    cel_y2_stump__c,
                    cel_y2_type__c,
                    cel_y2_number_deposit__c,
                    cel_y2_stump_deposit__c,
                    cel_capture_status_exported__c,
                    cel_retry_counter_Paiement_export__c
                FROM FulfillmentOrder
                WHERE OrderId = :order.Id
            ];
            System.assertEquals(1, FOList.size(), 'Size of fulfillmentOrder list should be 1');
            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            //Verifier que le status de Paiement du FO est EXPORTED
            System.assert(FOList.get(0).cel_capture_status_exported__c, 'Fulfillment Payment status is not Exported');
            //Verifier que le nombre de retry est bien inférieur au max
            System.assert(CEL_OMS_Constants.export_retry_limit > FOList.get(0).cel_retry_counter_Paiement_export__c, 'Number of retry too high');
        }
    }

    @IsTest
    private static void testBatch_export_paiement_too_many_retry() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';

            // API MOCK
            Test.setMock(HttpCalloutMock.class, createMock());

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

            //Starting Export CEGID
            ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(new List<String>{ orderSum.Id }));

            fo.cel_retry_counter_Paiement_export__c = 3;
            update fo;
            //BATCH LAUNCH
            Database.executeBatch(new CEL_OMS_BAT002_AutomaticPaiementExport());

            //END
            Test.stopTest();
            // CEL_WRP002_TalendResponse responseWrpOK = CEL_WRP002_TalendResponse.parse(sr.Body.toString());
            List<FulfillmentOrder> FOList = [
                SELECT
                    Id,
                    Status,
                    FulfillmentOrderNumber,
                    cel_y2_number__c,
                    cel_y2_stump__c,
                    cel_y2_type__c,
                    cel_y2_number_deposit__c,
                    cel_y2_stump_deposit__c,
                    cel_capture_status_exported__c,
                    cel_retry_counter_Paiement_export__c
                FROM FulfillmentOrder
                WHERE OrderId = :order.Id
            ];

            System.assertNotEquals(null, FOList, 'No Fulfillment order associed with this os');
            //Verifier que le status de Paiement du FO n'est pas EXPORTED
            System.assertEquals(false, FOList.get(0).cel_capture_status_exported__c, 'Fulfillment Payment status should not be Exported');
            //Verifier que le nombre de retry est bien au max
            System.assertEquals(3, FOList.get(0).cel_retry_counter_Paiement_export__c, 'Number of retry too high');
        }
    }

    public static MultiStaticResourceCalloutMock createMock() {
        // API MOCK
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource('callout:CEL_Algo/algo/api/v2/allocations/calculate-homedelivery', 'CEL_CALLOUT_ALGO_ALLOCATION_OK');
        multimock.setStaticResource('callout:Cel_Talend/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/order/oms/update', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/order/oms/update', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        multimock.setHeader('Content-Type', 'application/json');
        return multimock;
    }
}