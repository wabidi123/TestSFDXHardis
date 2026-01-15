@isTest
public class CEL_EM003_CybAutorizReversal_Test {
	@TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
    }
    @isTest
    static void buildCybSourceAuthReversalRequest_Test() {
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
                    BillingAddress,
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

            // OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id LIMIT 1];
            //Check OrderSummary status is Validated
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
            
        	// OrderPaymentSummary
            OrderPaymentSummary ops = [
                SELECT Id, AuthorizationAmount, AuthorizationReversalAmount 
                FROM OrderPaymentSummary 
                WHERE OrderSummaryId = :os.Id 
                LIMIT 1
            ];
            
            // PaymentAuthorization
            PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ ops.Id }).get(0);
            
            // Call buildCybSourceAutorizReversalRequest
            CEL_WRP003_CyberSourceAuthReversalReq reverseOAuthRequestWR = CEL_EM003_CybAutorizReversal.buildCybSourceAutorizReversalRequest(
                paymentAutoriz
            );
            
            Test.stopTest();
            
            System.assertEquals(CEL_OMS_Constants.reason_total_cancelation, reverseOAuthRequestWR.reversalInformation.reason, 'reason should be "Order Total Cancellation"');
        }
    }
}