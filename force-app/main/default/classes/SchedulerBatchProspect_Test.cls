@istest
public class SchedulerBatchProspect_Test {

    public static String CRON_EXP = '0 0 3 ? * * *';
    
    static testmethod void testScheduledJob() {
       Test.startTest();
        String jobId = System.schedule('ScheduledApexTest',CRON_EXP, new SchedulerBatchProspect() );
       Test.stopTest();
    }
}