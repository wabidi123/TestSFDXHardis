@IsTest
public class CEL_BatchLastOutreachDate_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Account s = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Perfume conversion',
                name = 'Perfume'
            );
            insert s;
            List<Account> accounts = new List<Account>();
            Account acc1 = createAccount('acc1');
            accounts.add(acc1);
            Account acc2 = createAccount('acc2');
            accounts.add(acc2);

            insert accounts;
            List<Task> taches = new List<Task>();
            Task tache1 = new Task(
                whatId = acc1.id,
                cel_task_completion_date__c = Date.today().addDays(-5),
                cel_Activity_Status__c = 'DONE',
                cel_customer_task_type__c = 'OMN',
                cel_order_status__c = 'available-in-store'
            );
            taches.add(tache1);
            Task tache2 = new Task(whatId = acc2.id, cel_task_completion_date__c = Date.today().addDays(-5), cel_Activity_Status__c = 'DONE');
            taches.add(tache2);
            insert taches;
            List<Case> cases = new List<Case>();
            Case cas1 = new Case(AccountId = acc1.id);
            cases.add(cas1);
            Case cas2 = new Case(AccountId = acc2.id, cel_SubType__c = 'Clienteling', RecordtypeId = CEL_Constants.caseCSCId);
            cases.add(cas2);
            insert cases;
            List<Event> events = new List<Event>();
            DateTime now = datetime.now();
            Event e1 = new Event(
                whatId = acc1.id,
                EndDateTime = now.addhours(-48),
                DurationInMinutes = 60,
                ActivityDateTime = now.addhours(-49),
                cel_Activity_Status__c = 'DONE'
            );
            events.add(e1);
            Event e2 = new Event(whatId = acc2.id, EndDateTime = now.addhours(-48), DurationInMinutes = 60, ActivityDateTime = now.addhours(-49));
            events.add(e2);
            insert events;
            List<cel_wishlist__c> wishlists = new List<cel_wishlist__c>();
            cel_wishlist__c wishlist1 = new cel_wishlist__c(cel_customer__c = acc1.Id, cel_shared_date__c = date.Today().addDays(-9));
            wishlists.add(wishlist1);
            cel_wishlist__c wishlist2 = new cel_wishlist__c(
                cel_customer__c = acc2.Id,
                cel_shared_date__c = date.Today().addDays(+4),
                cel_shared__c = true
            );
            wishlists.add(wishlist2);
            insert wishlists;
            acc1.cel_last_outreach_date__c = null;
            update acc1;
            acc2.cel_last_outreach_date__c = null;
            update acc2;
        }
    }

    @isTest
    static void testBatch() {
        Map<String, Date> expectedDates = new Map<String, Date>();
        expectedDates.put('acc1', date.today().addDays(-2));
        expectedDates.put('acc2', date.today().addDays(+4));
        Test.startTest();
        CEL_BatchLastOutreachDate batch = new CEL_BatchLastOutreachDate();
        database.executeBatch(batch);
        Test.stopTest();
        List<Account> accounts = [
            SELECT id, cel_ext_account_id__c, cel_last_outreach_date__c
            FROM Account
            WHERE RecordTypeId = :CEL_Constants.peronAccountRtID
        ];
        for (Account account : accounts) {
            System.assertEquals(
                account.cel_last_outreach_date__c,
                expectedDates.get(account.cel_ext_account_id__c),
                'last outreach date miss match for Account ' + account.cel_ext_account_id__c
            );
        }
    }

    private static Account createAccount(String cel_ext_account_id) {
        return new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            FirstName = 'Test' + cel_ext_account_id,
            LastName = 'TestName',
            cel_ext_account_id__c = cel_ext_account_id
        );
    }
}