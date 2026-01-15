@isTest
private class CEL_BatchCloseEventAppointTest {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Event evt = new Event(
                StartDateTime = Date.today().addDays(-6),
                EndDateTime = Date.today().addDays(-4),
                cel_Activity_Status__c = 'TODO',
                cel_appointment_turnover__c = 305,
                Subject = 'turnover'
            );

            insert evt;
        }
    }

    @isTest
    static void testBatch() {
        Test.startTest();
        Database.executeBatch(new CEL_BatchCloseEventAppoint());
        Test.stopTest();
        Event eventupdate = [SELECT id, cel_Activity_Status__c FROM event WHERE Subject = 'turnover' LIMIT 1];
        System.assertEquals('DONE', eventupdate.cel_Activity_Status__c, 'status must be DONE');
    }
}