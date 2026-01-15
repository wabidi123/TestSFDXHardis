/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 22-10-2024
 * @last modified by  : Quentin Debauaudringhien
 **/
@isTest
public class CEL_OMS_BAT006_FO_Create_EmailTrack_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }
    @IsTest
    private static void testCreateEmailTrakingMorefifteenDays() {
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
            fo.cel_Y2_status__c = 'Prepared';
            update fo;
            cel_fulfillment_order_history__c fo_history = new cel_fulfillment_order_history__c(
                cel_fulfillment_order_id__c = fo.id,
                cel_new_value__c = 'Prepared',
                cel_old_value__c = 'Exported',
                cel_datatype__c = 'Status'
            );
            insert fo_history;
            List<cel_fulfillment_order_history__c> fo_history_tab = [
                SELECT Id, CreatedDate
                FROM cel_fulfillment_order_history__c
                WHERE cel_fulfillment_order_id__c = :fo.id
            ];
            for (cel_fulfillment_order_history__c histo : fo_history_tab) {
                Test.setCreatedDate(histo.Id, System.now().addDays(-11));
                update histo;
            }

            Test.startTest();
            //  Start the batch job
            Database.executeBatch(new CEL_OMS_BAT006_FO_Create_EmailTracking());

            // //END
            Test.stopTest();
            FulfillmentOrder fulfillmentOrder = CEL_DM003_FulfillmentOrder.getById(fo.Id);
            List<cel_email_tracking__c> emailTrakingList = [
                SELECT Id, cel_external_id__c
                FROM cel_email_tracking__c
              WHERE cel_template__c = '051_FULFILLMENT_STILL_READY_FOR_PICKUP' or cel_template__c = '051_FULFILLMENT_STILL_FOR_PICKUP_HARM'
            ];
            //Verifier que la valeur de resolution time égale au valeur de PE age
            System.assertEquals(1, emailTrakingList.size(), 'emailTrakingList size should be 1');
        }
    }

     @IsTest
    private static void testDisableEmail() {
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
            os.cel_email_disable__c = true;
            update os;

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            // Update fo
            fo.Status = 'Ready for Pickup';
            fo.cel_Y2_status__c = 'Prepared';
            update fo;
            cel_fulfillment_order_history__c fo_history = new cel_fulfillment_order_history__c(
                cel_fulfillment_order_id__c = fo.id,
                cel_new_value__c = 'Prepared',
                cel_old_value__c = 'Exported',
                cel_datatype__c = 'Status'
            );
            insert fo_history;
            List<cel_fulfillment_order_history__c> fo_history_tab = [
                SELECT Id, CreatedDate
                FROM cel_fulfillment_order_history__c
                WHERE cel_fulfillment_order_id__c = :fo.id
            ];
            for (cel_fulfillment_order_history__c histo : fo_history_tab) {
                Test.setCreatedDate(histo.Id, System.now().addDays(-11));
                update histo;
            }

            Test.startTest();
            //  Start the batch job
            Database.executeBatch(new CEL_OMS_BAT006_FO_Create_EmailTracking());

            // //END
            Test.stopTest();
            FulfillmentOrder fulfillmentOrder = CEL_DM003_FulfillmentOrder.getById(fo.Id);
            List<cel_email_tracking__c> emailTrakingList = [
                SELECT Id, cel_external_id__c
                FROM cel_email_tracking__c
              WHERE cel_template__c = '051_FULFILLMENT_STILL_READY_FOR_PICKUP' or cel_template__c = '051_FULFILLMENT_STILL_FOR_PICKUP_HARM'
            ];
            //Verifier que la valeur de resolution time égale au valeur de PE age
            System.assertEquals(0, emailTrakingList.size(), 'emailTrakingList size should be 0');
        }
    }
}