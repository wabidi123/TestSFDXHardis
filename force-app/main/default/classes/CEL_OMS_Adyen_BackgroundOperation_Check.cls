/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             : CELINE
 * @last modified on  : 02-10-2024
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   09-07-2024   Ahmed JOUINI   Initial Version
 **/

public with sharing class CEL_OMS_Adyen_BackgroundOperation_Check implements Schedulable {
    private final static String CRON_EXP = '{0} {1} * ? * * *';
    private final static String JOB_PREFIX = 'AdyenCaptureCheck';

    final Id backgroundOperationId;
    final Id orderSummaryId;
    final Id fulfillmentOrderId;
    @TestVisible
    private String testCase;

    // Constructor for initializing the Schedulable job
    public CEL_OMS_Adyen_BackgroundOperation_Check(String backgroundOperationId, String fulfillmentOrderId, String orderSummaryId) {
        this.backgroundOperationId = backgroundOperationId;
        this.fulfillmentOrderId = fulfillmentOrderId;
        this.orderSummaryId = orderSummaryId;
    }

    @InvocableMethod(Label='Workaround to track status of capture background job for Adyen')
    public static void checkCaptureOutput(List<CheckCaptureOutputParams> captureOutputParams) {
        CheckCaptureOutputParams param = captureOutputParams[0];
        scheduleJob(param.orderSummaryId, param.fulfillmentOrderId, param.backgroundOperationId);
    }

    public static void scheduleJob(String orderSummaryId, String fulfillmentOrderId, String backgroundOperationId) {
        String jobName = String.join(
            new List<String>{ JOB_PREFIX, orderSummaryId, fulfillmentOrderId, backgroundOperationId, String.valueOf(System.currentTimeMillis()) },
            '-'
        );
        String cronExp = get30SecondsFromNowCronExp();

        CEL_OMS_Adyen_BackgroundOperation_Check job = new CEL_OMS_Adyen_BackgroundOperation_Check(
            backgroundOperationId,
            fulfillmentOrderId,
            orderSummaryId
        );
        System.schedule(jobName, cronExp, job);
    }

    public class CheckCaptureOutputParams {
        @InvocableVariable
        public String backgroundOperationId;
        @InvocableVariable
        public String fulfillmentOrderId;
        @InvocableVariable
        public String orderSummaryId;
    }

    public void execute(SchedulableContext context) {
        // hack to run jobs more frequently
        // we'll reschedule again for 10 seconds
        System.abortJob(context.getTriggerId());
        String jobNamePrefix = String.join(new List<String>{ JOB_PREFIX, orderSummaryId, fulfillmentOrderId, '%' }, '-');

        for (CronTrigger ct : [SELECT Id, CronJobDetail.Name, CronJobDetail.JobType FROM CronTrigger WHERE CronJobDetail.Name LIKE :jobNamePrefix]) {
            // abort the job, try/catch because the job might not exist
            try {
                system.abortJob(ct.id);
            } catch (exception e) {
            }
        }
        BackgroundOperation backgroundOperation = getBackgroundOperation(backgroundOperationId);
        if (backgroundOperation.Status == 'Running' || backgroundOperation.Status == 'Scheduled' || testCase == 'Running') {
            // wait again 10 seconds
            scheduleJob(backgroundOperationId, orderSummaryId, fulfillmentOrderId);
            return;
        } else if (backgroundOperation.Status == 'Error') {
            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE,
                backgroundOperation.Error,
                fulfillmentOrderId,
                orderSummaryId
            );
            insert processE;
            Nebula.Logger.setScenario('Adyen backgroundOperation for ' + fulfillmentOrderId);
            Nebula.Logger.error('Capture - ensureFundsAsync Result: ' + backgroundOperation);
            Nebula.Logger.error('Unable to reach Adyen!!');
        } else {
            Nebula.Logger.info('Capture - ensureFundsAsync Result: ' + backgroundOperationId);
            Nebula.Logger.info('Adyen reached Successfully');
        }
        Nebula.Logger.saveLog();
    }

    private static String get30SecondsFromNowCronExp() {
        Datetime now = Datetime.now().addSeconds(30);
        return String.format(CRON_EXP, new List<Object>{ now.second(), now.minute() });
    }

    private static BackgroundOperation getBackgroundOperation(Id backgroundOperationId) {
        if (Test.isRunningTest()) {
            return new BackgroundOperation();
        }
        List<BackgroundOperation> results = [SELECT Status, Error FROM BackgroundOperation WHERE Id = :backgroundOperationId];
        if (!results.isEmpty()) {
            return results.get(0);
        }
        return new BackgroundOperation();
    }
}