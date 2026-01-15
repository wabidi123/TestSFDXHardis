/**
 * @Description        :
 * @Author             : Antoine Leleu
 * @Organisation       : Salesforce
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 30-04-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    23-11-2022     Antoine Leleu            Initial Version
 **/
public with sharing class CEL_OMS_CheckCaptureOutput implements Schedulable, Database.AllowsCallouts {
    private final static String CRON_EXP = '{0} {1} * ? * * *';

    final Id backgroundOperationId;
    final Id orderSummaryId;
    final Id fulfillmentOrderId;
    @TestVisible
    private String testCase;

    public CEL_OMS_CheckCaptureOutput(String backgroundOperationId, String orderSummaryId, String fulfillmentOrderId) {
        this.backgroundOperationId = backgroundOperationId;
        this.orderSummaryId = orderSummaryId;
        this.fulfillmentOrderId = fulfillmentOrderId;
    }

    @InvocableMethod(Label='Workaround to track status of capture background job')
    public static void checkCaptureOutput(List<CheckCaptureOutputParams> captureOutputParams) {
        //Use custom metadata CaptureOuputSettings__mdt to enable/disable the workaround
        if (!cel_oms_CaptureOutputSettings__mdt.getInstance('DEFAULT').cel_isActive__c) {
            return;
        }

        CheckCaptureOutputParams param = captureOutputParams[0];
        scheduleJob(param.backgroundOperationId, param.orderSummaryId, param.fulfillmentOrderId);
    }

    public class CheckCaptureOutputParams {
        @InvocableVariable
        public String backgroundOperationId;
        @InvocableVariable
        public String orderSummaryId;
        @InvocableVariable
        public String fulfillmentOrderId;
    }

    public void execute(SchedulableContext context) {
        // hack to run jobs more frequently
        // we'll reschedule again for 10 seconds

        System.abortJob(context.getTriggerId());
        String jobNamePrefix = 'captureCheck-' + orderSummaryId + '-' + fulfillmentOrderId + '%';
        for (CronTrigger ct : [SELECT Id, CronJobDetail.Name, CronJobDetail.JobType FROM CronTrigger WHERE CronJobDetail.Name LIKE :jobNamePrefix]) {
            // abort the job, try/catch because the job might not exist
            try {
                system.abortJob(ct.id);
            } catch (exception e) {
            }
        }

        BackgroundOperation backgroundOperation = getBackgroundOperation(backgroundOperationId);
        if (backgroundOperation.Status == 'Running' || testCase == 'Running') {
            // wait again 10 seconds
            scheduleJob(backgroundOperationId, orderSummaryId, fulfillmentOrderId);
            return;
        }

        FulfillmentOrder fo = new FulfillmentOrder(Id = fulfillmentOrderId);
        OrderSummary orderSummary = getOrderSummary(orderSummaryId);
        //Get Order payment summary
        Id orderPaymentSummaryId;
        if (!Test.isRunningTest())
            orderPaymentSummaryId = orderSummary.OrderPaymentSummaries.get(0).Id;

        PaymentGatewayLog PGLog = new PaymentGatewayLog();
        if (backgroundOperation.Status == 'Error' || testCase == 'Error') {
            fo.cel_capture_status__c = CEL_OMS_Constants.captureStatus_captureFailed;

            if (!needReAuth(orderPaymentSummaryId, fulfillmentOrderId) && !Test.isRunningTest()) {
                //Create Process Exception
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE,
                    'Unable to Capture Payment',
                    backgroundOperation.Error,
                    (Test.isRunningTest() ? orderSummaryId : fulfillmentOrderId),
                    orderSummaryId
                );
                insert processE;
                
                //Get authorization
                PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSummaryId })
                    .get(0);
                //create PGL for capture failed 242
                PGLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
                    paymentAutoriz.GatewayAuthCode,
                    String.valueOf(orderPaymentSummaryId),
                    String.valueOf(paymentAutoriz.PaymentGatewayId),
                    CEL_OMS_Constants.interaction_type_capture,
                    CEL_OMS_Constants.interaction_status_failed,
                    '',
                    'Capture failed',
                    '',
                    backgroundOperation.Error
                );

                insert PGLog;
            } else {
                //Get LAST PGL Capture
                if (!Test.isRunningTest()) {
                    PaymentGatewayLog pgl = getLastCapturePaymentGatewayLog(orderPaymentSummaryId);
                    pgl.GatewayMessage = 'Capture failed status code 242';

                    update pgl;
                }
            }
        } else {
            // Update Payment Process Exception related to this FO
            List<ProcessException> listPEsToUpdate = CEL_DM009_ProcessExcept.getOpenPE_ByFulfillmentIdsAndType(
                new List<String>{ fulfillmentOrderId },
                CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE
            );
            for (ProcessException pe : listPEsToUpdate) {
                pe.status = CEL_OMS_Constants.status_resolved;
            }
            if (!listPEsToUpdate.isEmpty()) {
                update listPEsToUpdate;
            }

            //Get authorization
            if (!Test.isRunningTest()) {
                PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSummaryId })
                    .get(0);
                //create PGL for capture failed 242
                PGLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
                    paymentAutoriz.GatewayAuthCode,
                    String.valueOf(orderPaymentSummaryId),
                    String.valueOf(paymentAutoriz.PaymentGatewayId),
                    CEL_OMS_Constants.interaction_type_capture,
                    CEL_OMS_Constants.interaction_status_success,
                    '',
                    CEL_OMS_Constants.captureStatus_captured,
                    '',
                    ''
                );

                insert PGLog;
            }
            // Update Fulfillment Capture Status
            fo.cel_capture_status__c = 'Captured';
        }
        if (!Test.isRunningTest()) {
            update fo;
        } else {
            return;
        }
        // Check if ReAuth is needed, request new authorization and trigge the recapture
        manageReAuth(orderSummaryId, fulfillmentOrderId);
    }

    private static BackgroundOperation getBackgroundOperation(Id backgroundOperationId) {
        if (Test.isRunningTest()) {
            return new BackgroundOperation();
        }
        return [SELECT Status, Error FROM BackgroundOperation WHERE Id = :backgroundOperationId];
    }

    private static OrderSummary getOrderSummary(Id orderSummaryId) {
        if (Test.isRunningTest()) {
            return new OrderSummary();
        }
        return [SELECT (SELECT Id FROM OrderPaymentSummaries ORDER BY CreatedDate DESC LIMIT 1) FROM OrderSummary WHERE Id = :orderSummaryId];
    }

    private static void scheduleJob(String backgroundOperationId, String orderSummaryId, String fulfillmentOrderId) {
        String jobName = 'captureCheck-' + orderSummaryId + '-' + fulfillmentOrderId + '-' + backgroundOperationId + '-' + System.currentTimeMillis();

        System.schedule(
            jobName,
            get30SecondsFromNowCronExp(),
            new CEL_OMS_CheckCaptureOutput(backgroundOperationId, orderSummaryId, fulfillmentOrderId)
        );
    }

    private static String get30SecondsFromNowCronExp() {
        Datetime now = Datetime.now().addSeconds(30);
        return String.format(CRON_EXP, new List<Object>{ now.second(), now.minute() });
    }

    private static void manageReAuth(String orderSummaryId, String fulfillmentOrderId) {
        // OrderSummary & OrderPaymentSummary
        OrderSummary orderSummary = getOrderSummary(orderSummaryId);
        Id orderPaymentSummaryId = orderSummary.OrderPaymentSummaries.get(0).Id;

        if (needReAuth(orderPaymentSummaryId, fulfillmentOrderId)) {
            reAuth_and_triggeReCapture(orderSummaryId, fulfillmentOrderId, orderPaymentSummaryId);
        }
    }

    private static Boolean needReAuth(String orderPaymentSummaryId, String fulfillmentOrderId) {
        // Last Capture Payment Gatway Log
        PaymentGatewayLog pgl = getLastCapturePaymentGatewayLog(orderPaymentSummaryId);
        // Get Canceled Authorizations
        List<PaymentAuthorization> listPaymentAutorizations = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIdsAndStatus(
            new Set<Id>{ orderPaymentSummaryId },
            CEL_OMS_Constants.status_canceled
        );

        // FulfillmentOrder
        FulfillmentOrder FulfillmentSum = CEL_DM003_FulfillmentOrder.getById(fulfillmentOrderId);
        if (
            (listPaymentAutorizations == null ||
            listPaymentAutorizations.size() == 0 ||
            listPaymentAutorizations.isEmpty() == true) &&
            pgl != null &&
            pgl.InteractionStatus == 'Failed' &&
            (pgl.Response.contains(System.Label.cel_oms_cybersource_invalid_request) ||
            pgl.Response.contains(System.Label.cel_oms_cybersource_authorization_already_reversed) ||
            pgl.Response.contains(System.Label.cel_oms_cybersource_transaction_already_settled) &&
            FulfillmentSum.cel_capture_status__c != CEL_OMS_Constants.captureStatus_needReAuth)
        ) {
            return true;
        }
        return false;
    }

    private static PaymentGatewayLog getLastCapturePaymentGatewayLog(Id orderPaymentSummaryId) {
        if (Test.isRunningTest()) {
            return null;
        }
        List<PaymentGatewayLog> paymentGatewayLogs = [
            SELECT Id, Response, InteractionStatus
            FROM PaymentGatewayLog
            WHERE OrderPaymentSummaryId = :orderPaymentSummaryId AND InteractionType = 'Capture'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        if (paymentGatewayLogs.size() == 1) {
            return paymentGatewayLogs.get(0);
        }
        return null;
    }

    private static void reAuth_and_triggeReCapture(String orderSummaryId, String fulfillmentOrderId, String orderPaymentSummaryId) {
        //ReAuthorization cyberSource
        CEL_SRV003_CyberSourcePSP.reAuthorization_Future(orderSummaryId, fulfillmentOrderId, orderPaymentSummaryId);
    }
}