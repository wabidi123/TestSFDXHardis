@isTest
public class CEL_OMS_CheckCaptureOutput_TEST {
    @isTest
    static void TestCheckCaptureOutput() {
        String CRON_EXP = '{0} {1} * ? * * *';
        Datetime now = Datetime.now();
        String schedule = String.format(CRON_EXP, new List<Object>{ now.second(), now.minute() });

        BackgroundOperation backgroundOperation = new backgroundOperation();

        CEL_OMS_CheckCaptureOutput.CheckCaptureOutputParams param = new CEL_OMS_CheckCaptureOutput.CheckCaptureOutputParams();

        List<CEL_OMS_CheckCaptureOutput.CheckCaptureOutputParams> captureOutputParams = new List<CEL_OMS_CheckCaptureOutput.CheckCaptureOutputParams>{
            param
        };
        CEL_OMS_CheckCaptureOutput.checkCaptureOutput(captureOutputParams);

        CEL_OMS_CheckCaptureOutput checkCaptureOutput = new CEL_OMS_CheckCaptureOutput(backgroundOperation.Id, null, null);

        checkCaptureOutput.testCase = 'Running';
        System.schedule('jobTestRunning', schedule, checkCaptureOutput);

        checkCaptureOutput.testCase = 'Error';
        System.schedule('jobTestError', schedule, checkCaptureOutput);
    }
}