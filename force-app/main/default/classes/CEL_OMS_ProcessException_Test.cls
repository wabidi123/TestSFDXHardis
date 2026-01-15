@IsTest
public class CEL_OMS_ProcessException_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }
    @IsTest
    private static void testResolutionTime() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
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

            ProcessException pe = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.GLOBAL_ALLOCATION_PE_TYPE,
                'Apex Exception : Unexpected character (\'<\' (code 60)): expected a valid value (number, String, array, object, \'true\', \'false\' or \'null\') at input location [1,2]',
                'Class.CEL_EM001_Algo.manageAlgoErrorMessages: line 1222, column 1',
                os.Id,
                os.Id
            );
            insert pe;

            // resolve exception
            pe.Status = 'Resolved';
            update pe;

            //END
            Test.stopTest();

            ProcessException peUpdated = [SELECT Id, cel_resolution_time__c, cel_pe_age__c, Status FROM ProcessException WHERE Id = :pe.Id LIMIT 1];

            //Verifier que la valeur de resolution time égale au valeur de PE age
            System.assertEquals('Resolved', peUpdated.Status, 'should be Resolved');
            System.assertEquals(peUpdated.cel_pe_age__c, peUpdated.cel_resolution_time__c, 'Age and resolution time should be equals in this moment');
        }
    }
    @IsTest
    private static void TestDisablePEForCSCANDMultiFo() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // Context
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

            ProcessException pe = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.MULTI_SHIPMENT_CC_PE_TYPE,
                orderSum.Id,
                orderSum.Id
            );
            //END
            Test.stopTest();

            List<ProcessException> peList = [SELECT Id, cel_resolution_time__c, cel_pe_age__c, Status FROM ProcessException WHERE Id = :pe.Id];
            System.assertEquals(0, peList.size(), 'PE should not be created');
        }
    }
}