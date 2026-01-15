@isTEst
public class CEL_CampaignTrigger_TEST {
    @isTest
    static void theTest() {
        List<Recordtype> listRec = [
            SELECT id, name
            FROM recordtype
            WHERE developerName = 'ParentAction' OR developerName = 'ChildAction'
            ORDER BY developerName
        ];
        Campaign c1_parent = new Campaign(
            recordtypeid = listRec.get(1).id,
            name = 'TEst',
            type = 'Clienteling',
            cel_Category__c = 'COLLECTION LAUNCH',
            cel_SubCatergory__c = '',
            startDate = System.Today(),
            enddate = System.Today() + 15,
            cel_Region__c = 'US'
        );
        insert c1_parent;

        Campaign c1_enfant = new Campaign(
            recordtypeid = listRec.get(0).id,
            name = 'TEst',
            type = 'Clienteling',
            cel_Category__c = 'COLLECTION LAUNCH',
            cel_SubCatergory__c = '',
            startDate = System.Today(),
            enddate = System.Today() + 15,
            cel_Region__c = 'US',
            parentId = c1_parent.id
        );
        insert c1_enfant;

        Campaign c_event = new Campaign(
            recordtypeid = listRec.get(1).id,
            name = 'TEst',
            cel_Category__c = 'Cocktail',
            cel_SubCatergory__c = '',
            startDate = System.Today(),
            enddate = System.Today() + 15,
            cel_Region__c = 'US',
            type = 'Event',
            cel_event_script__c = 'This is script',
            cel_conversion_start_date__c = System.Today(),
            cel_conversion_end_date__c = System.Today().addDays(2),
            cel_event_location__c = 'Fr'
        );
        insert c_event;

        account acc = new account(name = 'accTest');
        insert acc;

        contact c = new contact(firstname = 'Test', lastName = 'Test2', salutation = 'res');
        insert c;

        cel_Campaign_Member_Status__c cms1 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = c1_enfant.id,
            cel_contact__c = c.id,
            cel_SLG__c = 10,
            cel_RTW__c = 20,
            cel_Shoes__c = 20,
            cel_Bags__c = 10,
            cel_ACC__c = 20,
            CurrencyIsoCode = 'USD'
        );
        cel_Campaign_Member_Status__c cms2 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = c1_enfant.id,
            cel_contact__c = c.id,
            CurrencyIsoCode = 'USD'
        );
        cel_Campaign_Member_Status__c cms3 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = c1_enfant.id,
            cel_contact__c = c.id,
            CurrencyIsoCode = 'USD'
        );

        List<cel_Campaign_Member_Status__c> listCMS = new List<cel_Campaign_Member_Status__c>{ cms1, cms2, cms3 };

        insert listCMS;
        String theName = c1_parent.name;

        Test.startTest();
        c1_parent.name = 'TheTest';
        c1_parent.cel_Region__c = 'EMEA';
        update c1_parent;

        c1_enfant.name = 'TheEnfantTest';
        c1_enfant.cel_Region__c = 'EMEA';
        update c1_enfant;
        //The delete test
        delete c1_parent;

        Campaign[] savedcmss = [SELECT Id, Name FROM Campaign WHERE Name = :theName ALL ROWS];
        try {
            undelete savedcmss;
        } catch (DmlException e) {
        System.assertNotEquals(null, e.getMessage(), 'Error message should not be null');
        }
        Test.stopTest();
        Campaign campaignEvent = [SELECT status FROM Campaign WHERE type = 'Event' LIMIT 1] ;
        System.assertEquals('Draft', campaignEvent.status, 'Le statut de la campaign event doit etre Draft');
        Campaign campaignNotEvent = [SELECT status FROM Campaign WHERE type != 'Event' LIMIT 1] ;
        System.assertNotEquals('Draft', campaignNotEvent.status, 'Le statut de la campaign ne doit pas etre Draft');

    }

    @isTest
    static void testDeleteTasks() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Date t = date.today();
            Account a = new Account(
                FirstName = 'Test',
                LastName = 'Account',
                cel_Last_Contact_Date__c = Date.newInstance(2019, 5, 10),
                PersonHomePhone = '0033567',
                PersonDoNotCall = true
            );
            insert a;
            Campaign c = new Campaign(name = 'Testcampaign', cel_Task_Due_Date__c = t.addDays(5), cel_Task_End_Date__c = t.addDays(7));
            insert c;
            cel_Campaign_Member_Status__c cp = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = c.id);
            insert cp;
            cp = [SELECT Id, cel_Member_Name__c, cel_Member_Name__r.OwnerId, cel_Campaign__c FROM cel_Campaign_Member_Status__c WHERE Id = :cp.Id];
            insert (CEL_TaskMgr.createTaskFromCampaign(cp, c, 'test campaign', 'CAM'));

            List<Task> tasks = [SELECT Id FROM Task WHERE cel_CAM_ID__c = :cp.Id];
            System.assertEquals(1, tasks.size(), 'Only one campaign task should be created !!!');

            Test.startTest();
                delete c;
            Test.stopTest();
            List<Task> tasksDeleted = [SELECT Id FROM Task WHERE cel_CAM_ID__c = :cp.Id];
            System.assertEquals(0, tasksDeleted.size(), 'Task should be deleted !!!');
        }
    }
}