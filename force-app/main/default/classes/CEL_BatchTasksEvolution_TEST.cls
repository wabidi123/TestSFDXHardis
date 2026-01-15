@isTest
public class CEL_BatchTasksEvolution_TEST {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Task> tasks = new List<Task>{
                new Task(
                    Status = 'Open',
                    Subject = 'Birthday (Crusher, premium repeater, VIC, VVIC Crusher)',
                    ActivityDate = Date.today().addDays(-2),
                    cel_End_Date__c = Date.today().addDays(-2),
                    cel_Activity_Status__c = 'TODO',
                    cel_Customer_Task_Type__c = 'TCB'
                ),
                new Task(
                    Status = 'Open',
                    Subject = 'Birthday',
                    ActivityDate = Date.today().addDays(-3),
                    cel_End_Date__c = Date.today(),
                    cel_Activity_Status__c = 'TODO'
                ),
                new Task(
                    RecordTypeID = CEL_Constants.TaskCCareID,
                    Status = 'Open',
                    Subject = 'Store Assessment',
                    ActivityDate = Date.today().addDays(-3),
                    cel_End_Date__c = Date.today().addDays(-3),
                    cel_Activity_Status__c = 'TODO',
                    cel_Customer_Task_Type__c = 'CCR'
            ),
                new Task(
                    Subject = 'test late',
                    ActivityDate = Date.today().addDays(-4),
                    cel_Activity_Status__c = 'TODO',
                    Priority ='Normal'
                )
            };
            insert tasks;
        }
    }

    @isTest
    static void testBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_BatchTasksEvolution(), 200);
        CEL_BatchTasksEvolution batch = new CEL_BatchTasksEvolution();
        batch.execute(null);
        Test.stopTest();

        List<Task> tasks = [
            SELECT Id, cel_Activity_Status__c, cel_Activity_Closure_Reason__c, cel_Customer_Task_Type__c
            FROM Task
            WHERE cel_Customer_Task_Type__c != 'CCR' AND cel_Activity_Status__c != 'TODO'
        ];
        Task taskCCR = [SELECT Id, cel_Activity_Status__c, cel_Customer_Task_Type__c FROM Task WHERE cel_Customer_Task_Type__c = 'CCR'];
        Task taskLate = [SELECT Id, cel_Activity_Status__c, cel_Customer_Task_Type__c,Priority FROM Task WHERE cel_Activity_Status__c = 'LATE'AND Priority ='Normal' LIMIT 1];
        System.assertEquals(tasks.size(), 3, 'only tasks other than CCR should be updated');
        System.assertEquals('NOTD', tasks.get(0).cel_Activity_Status__c);
        System.assertEquals('CLSA', tasks.get(0).cel_Activity_Closure_Reason__c);
        System.assertEquals('TODO', taskCCR.cel_Activity_Status__c, 'CCR task should not be updated');
        System.assertEquals('LATE', taskLate.cel_Activity_Status__c,'Task should be late');
    }
}