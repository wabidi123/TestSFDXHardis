@istest
public class CEL_EventTriggerHandler_Test {
    @testSetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Contact aContact = new Contact(lastname = 'TEvent');
            insert aContact;
            //InserAccountwhithTask
            Account a = new Account(
                FirstName = 'Testing',
                LastName = 'Account',
                cel_segmentation__c = 'FASHC',
                cel_customer_local_type__c = 'True',
                cel_customer_main_store__c = 'AE002',
                cel_main_SA__c = aContact.id
            );
            insert a;

            Account a2 = new Account(
                FirstName = 'Testing2',
                LastName = 'Account2',
                cel_segmentation__c = 'FASHC',
                cel_customer_local_type__c = 'True',
                cel_customer_main_store__c = 'AE002',
                cel_main_SA__c = aContact.id
            );
            insert a2;

            List<Event> events = new List<Event>();
            Event e = new Event(
                StartDateTime = Date.today().addDays(-4),
                EndDateTime = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                Subject = 'email',
                whatid = a.id
            );
            events.add(e);
            Event e2 = new Event(
                StartDateTime = Date.today().addDays(-4),
                EndDateTime = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_Event_Store_Location__c = 'CN025',
                Subject = 'email',
                whatid = a2.id
            );
            events.add(e2);
            //InsertEventLastInteractionDate
            Event aEvent = new Event(
                StartDateTime = Date.today().addDays(-4),
                EndDateTime = Date.today().addDays(+5),
                cel_Activity_Status__c = 'DONE',
                whatid = a.id
            );
            events.add(aEvent);
            Event aEvent3 = new Event(
                StartDateTime = Date.today().addDays(-4),
                EndDateTime = Date.today().addDays(+4),
                cel_Activity_Status__c = 'DONE',
                whatid = a.id
            );
            events.add(aEvent3);
            Event aEvent2 = new Event(
                StartDateTime = Date.today().addDays(-4),
                EndDateTime = Date.today().addDays(+5),
                cel_Activity_Status__c = 'DONE',
                whatid = a2.id,
                cel_Event_Store_Location__c = 'CN025'
            );
            events.add(aEvent2);
            insert events;

            List<User> users = new List<User>();
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
            User u1 = new User(
                alias = 'testJPN',
                email = 'testJPN@celine.fr',
                cel_UserCube_ID__c = 'JPN',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'JPN',
                cel_CEGID_Retail_User_Code__c = 'JPN.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact.id,
                cel_Retail_User_Spoken_Language__c = 'JPN'
            );
            users.add(u1);
            User u2 = new User(
                alias = 'testZHO',
                email = 'testZHO@celine.fr',
                cel_UserCube_ID__c = 'ZHO',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'ZHO',
                cel_CEGID_Retail_User_Code__c = 'ZHO.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact.id,
                cel_Retail_User_Spoken_Language__c = 'ZHO'
            );
            users.add(u2);
            User u3 = new User(
                alias = 'testYUE',
                email = 'testYUE@celine.fr',
                cel_UserCube_ID__c = 'YUE',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'YUE',
                cel_CEGID_Retail_User_Code__c = 'YUE.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact.id,
                cel_Retail_User_Spoken_Language__c = 'YUE'
            );
            users.add(u3);
            insert users;
        }
    }

    @isTest
    static void testOnInsert() {
        Event e = [SELECT id, cel_ms_tracking__c, cel_msa_tracking__c, cel_segmentation_tracking__c FROM event WHERE Subject = 'email' LIMIT 1];
        Account b = [
            SELECT id, cel_customer_main_store__c, cel_last_outreach_date__c, cel_Last_interaction_Date__c, FirstName
            FROM account
            WHERE FirstName = 'Testing'
            LIMIT 1
        ];
        Account acc = [
            SELECT id, cel_customer_main_store__c, cel_Last_interaction_Date__c, cel_last_outreach_date__c, FirstName
            FROM account
            WHERE FirstName = 'Testing2'
            LIMIT 1
        ];
        Event aEvent = [SELECT id, EndDateTime FROM event WHERE cel_Activity_Status__c = 'DONE' AND cel_Event_Store_Location__c != 'CN025' LIMIT 1];
        Event aEvent2 = [SELECT id, EndDateTime FROM event WHERE cel_Activity_Status__c = 'DONE' AND cel_Event_Store_Location__c = 'CN025' LIMIT 1];
        System.assertEquals(b.cel_last_outreach_date__c, aEvent.EndDateTime.date(), 'Last outreach date must be equal to EndDate of Event');
        //Test Traking Fields
        System.assertEquals(b.cel_customer_main_store__c, e.cel_ms_tracking__c, 'Diffrent Tracking Main store');
        System.assertNotEquals(null, e.cel_msa_tracking__c, 'Diffrent Tracking SA Main store');
        System.assertEquals('FASHC', e.cel_segmentation_tracking__c, 'Diffrent Tracking Segmentation');
    }

    @isTest
    static void testOnUpdate() {
        Event e = [SELECT id, EndDateTime FROM event WHERE Subject = 'email' AND cel_Event_Store_Location__c != 'CN025' LIMIT 1];
        Event e2 = [SELECT id, EndDateTime FROM event WHERE Subject = 'email' AND cel_Event_Store_Location__c = 'CN025' LIMIT 1];
        Test.startTest();
        e.cel_Activity_Status__c = 'DONE';
        update e;
        e2.cel_Activity_Status__c = 'DONE';
        Datetime newEndDateTime = e2.EndDateTime.addDays(+1);
        e2.EndDateTime = newEndDateTime;
        update e2;
        Test.stopTest();

    }
}