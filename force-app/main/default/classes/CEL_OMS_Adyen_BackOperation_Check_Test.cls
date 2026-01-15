/**
 * @description       : 
 * @author            : Ahmed JOUINI
 * @group             : CELINE
 * @last modified on  : 10-07-2024
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   09-07-2024   Ahmed JOUINI   Initial Version
**/
@isTest
public class CEL_OMS_Adyen_BackOperation_Check_Test {
    @isTest
    static void TestCheckCaptureOutput() {
        String CRON_EXP = '{0} {1} * ? * * *';
        Datetime now = Datetime.now();
        String schedule = String.format(CRON_EXP, new List<Object>{ now.second(), now.minute() });

        BackgroundOperation backgroundOperation = new backgroundOperation();

        CEL_OMS_Adyen_BackgroundOperation_Check.CheckCaptureOutputParams param = new CEL_OMS_Adyen_BackgroundOperation_Check.CheckCaptureOutputParams();

        List<CEL_OMS_Adyen_BackgroundOperation_Check.CheckCaptureOutputParams> captureOutputParams = new List<CEL_OMS_Adyen_BackgroundOperation_Check.CheckCaptureOutputParams>{
            param
        };
        CEL_OMS_Adyen_BackgroundOperation_Check.checkCaptureOutput(captureOutputParams);

        CEL_OMS_Adyen_BackgroundOperation_Check checkCaptureOutput = new CEL_OMS_Adyen_BackgroundOperation_Check(backgroundOperation.Id, null, null);

        checkCaptureOutput.testCase = 'Running';
        System.schedule('jobTestRunning', schedule, checkCaptureOutput);

        checkCaptureOutput.testCase = 'Error';
        System.schedule('jobTestError', schedule, checkCaptureOutput);
    }
}