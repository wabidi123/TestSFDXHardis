@IsTest
public class CEL_OMS_DepartmentStorePaymentAdaptTest {
    @IsTest
    static void test_processRequest() {
        try {
            Test.startTest();

            Double amt = 500;
            String authId;

            CommercePayments.CaptureRequest captureRequest = new CommercePayments.CaptureRequest(amt, authId);

            CommercePayments.PaymentGatewayContext context = new CommercePayments.PaymentGatewayContext(
                captureRequest,
                CommercePayments.RequestType.Capture
            );

            CEL_OMS_DepartmentStorePaymentAdapter dpsAdapter = new CEL_OMS_DepartmentStorePaymentAdapter();
            CommercePayments.CaptureResponse captureResponse = (CommercePayments.CaptureResponse) dpsAdapter.processRequest(context);

            Test.stopTest();
            System.Assert(false, 'Should raise exception and not attends this line');
        } catch (Exception exp) {
            System.assertEquals(
                'Department Store Payment Gateway is not supported!!! Request Type: Capture',
                exp.getMessage(),
                'Should raise exception!!'
            );
        }
    }

    @IsTest
    static void test_processNotification() {
        try {
            Test.startTest();

            Double amt = 500;
            String authId = 'testauthId123';
            Map<String, String> mHeaders = new Map<String, String>{ 'Content-Type' => 'application/json' };

            CommercePayments.PaymentGatewayNotificationRequest paymentGatewayNotificationRequest = new CommercePayments.PaymentGatewayNotificationRequest(
                mHeaders,
                'Celine DPS'
            );
            CommercePayments.PaymentGatewayNotificationContext paymentGatewayNotificationContext = new CommercePayments.PaymentGatewayNotificationContext(
                paymentGatewayNotificationRequest
            );

            CEL_OMS_DepartmentStorePaymentAdapter dpsAdapter = new CEL_OMS_DepartmentStorePaymentAdapter();
            CommercePayments.GatewayNotificationResponse gatewayNotificationResponse = dpsAdapter.processNotification(
                paymentGatewayNotificationContext
            );

            Test.stopTest();
            System.Assert(false, 'Should raise exception and not attends this line');
        } catch (Exception exp) {
            System.assertEquals(
                'Department Store Payment Gateway is not supported!!! Notification Request Payload: Celine DPS',
                exp.getMessage(),
                'Should raise exception!!'
            );
        }
    }
}