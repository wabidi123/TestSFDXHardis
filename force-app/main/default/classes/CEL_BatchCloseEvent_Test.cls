@istest
public class CEL_BatchCloseEvent_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Event> events = new List<Event>{
                new Event(
                    StartDateTime = Date.today().addDays(-4),
                    EndDateTime = Date.today().addDays(-2),
                    cel_Activity_Status__c = 'TODO',
                    Subject = 'email'
                ),
                new Event(
                    StartDateTime = Date.today().addDays(-6),
                    EndDateTime = Date.today().addDays(-4),
                    cel_Activity_Status__c = 'LATE',
                    Subject = 'test'
                )
            };
            insert events;
        }
    }

    @isTest
    static void testBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_BatchCloseEvent());
        Test.stopTest();
        Event aEvent = [SELECT Subject, cel_Activity_Status__c, cel_Activity_Closure_Reason__c FROM Event WHERE Subject = 'email' LIMIT 1];
        Event aEvent1 = [
            SELECT Subject, cel_Activity_Status__c, cel_end_date__c, cel_Activity_Closure_Reason__c
            FROM Event
            WHERE Subject = 'test'
            LIMIT 1
        ];
        System.assertEquals('LATE', aEvent.cel_Activity_Status__c);
        System.assertEquals('NOTD', aEvent1.cel_Activity_Status__c);
    }
}