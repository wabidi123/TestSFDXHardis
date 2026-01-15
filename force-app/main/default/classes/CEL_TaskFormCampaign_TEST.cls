@isTest
public class CEL_TaskFormCampaign_TEST {
    @isTest
    static void testSaveTasksByCampaign() {
        Test.startTest();
        Date t = date.today();
        Account a = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            cel_Last_Contact_Date__c = Date.newInstance(2019, 5, 10),
            PersonHomePhone = '0033567',
            PersonDoNotCall = true
        );
        insert a;
        List<Campaign> Campaigns = new List<Campaign>();
        List<cel_Campaign_Member_Status__c> Campaignsmembers = new List<cel_Campaign_Member_Status__c>();
        Campaign c = new Campaign(name = 'Testcampaign', cel_Task_Due_Date__c = t.addDays(5), cel_Task_End_Date__c = t.addDays(7));
        Campaign g = new Campaign(name = 'Test', cel_Task_Due_Date__c = t.addDays(5), cel_Task_End_Date__c = t.addDays(7));
        Campaign g1 = new Campaign(name = 'Test1', cel_Task_Due_Date__c = t.addDays(5), cel_Task_End_Date__c = t.addDays(7));
        Campaign g2 = new Campaign(name = 'Test1', cel_Task_Due_Date__c = t.addDays(5), cel_Task_End_Date__c = t.addDays(7));
        Campaigns.add(c);
        Campaigns.add(g);
        Campaigns.add(g1);
        Campaigns.add(g2);
        insert Campaigns;

        cel_Campaign_Member_Status__c cp = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = g.id);
        cel_Campaign_Member_Status__c cp1 = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = g1.id);
        cel_Campaign_Member_Status__c cp2 = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = c.id);
        Campaignsmembers.add(cp);
        Campaignsmembers.add(cp1);
        Campaignsmembers.add(cp2);
        insert Campaignsmembers;

        String taskToCreateDescription = 'test Template';
        String taskCAMToCreateDescription = 'CAM Template';
        CEL_TaskFromCampaign.saveTasksByCampaign(taskCAMToCreateDescription, c.id, null, null, null, 'ASSIGNATION CAM');
        CEL_TaskFromCampaign.saveTasksByCampaign(taskToCreateDescription, g.id, null, null, null, 'ASSIGNATION CAM');
        CEL_TaskFromCampaign.saveTasksByCampaign(taskToCreateDescription, g1.id, null, null, null, 'ASSIGNATION CAM');
        CEL_TaskFromCampaign.saveTasksByCampaign(taskToCreateDescription, g2.id, null, null, null, 'ASSIGNATION CAM');
        Test.stopTest();

        task taskCAM = [
            SELECT ID, cel_Customer_Task_Type__c, cel_duration__c, cel_priority__c
            FROM TASK
            WHERE Subject = 'Testcampaign'
            LIMIT 1
        ];

        System.assertEquals('CAM', taskCAM.cel_Customer_Task_Type__c, 'Task Type should be CAM');
        System.assertEquals(20, taskCAM.cel_duration__c, 'Duration should be 20');
        System.assertEquals(6, taskCAM.cel_priority__c, 'Priority should be 6');
        List<Campaign> updatedCampaigns = [SELECT id, cel_assignation_rule__c FROM Campaign];
        for (Campaign aCamp : updatedCampaigns) {
            System.assertEquals('ASSIGNATION CAM', aCamp.cel_assignation_rule__c, 'Assignation rule must be ASSIGNATION CAM!');
        }
    }
    @isTest
    static void taskOwnerAssignation() {
        id ownerTaskID = [SELECT id FROM Group WHERE type = 'Queue' AND developerName = 'cel_cam_task_assignation' LIMIT 1].id;
        Profile salesAssociate = [SELECT id, name FROM profile WHERE name = 'Sales Associate' LIMIT 1];
        Account aStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_store_status__c = 'Open',
            name = 'a test store',
            cel_store_code_Y2__c = 'FR004'
        );
        insert aStore;
        List<Task> openTasks = new List<Task>();
        List<Task> doneTasks = new List<Task>();
        List<Task> tasks = new List<Task>();
        List<Campaign> Campaigns = new List<Campaign>();
        Test.startTest();
        User salesAssociate1 = new User(
            alias = 'SA1',
            email = 'salesAssociate1@celine.fr',
            cel_UserCube_ID__c = 'SA01',
            emailencodingkey = 'UTF-8',
            lastname = 'SA1',
            languagelocalekey = 'fr',
            cel_CEGID_Retail_User_Code__c = 'SA01',
            localesidkey = 'fr_FR_EURO',
            profileid = salesAssociate.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR004',
            cel_CEGID_Main_Store_Name__c = 'FR004',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            IsActive = true
        );
        insert salesAssociate1;
        User salesAssociate2 = new User(
            alias = 'SA2',
            email = 'salesAssociate2@celine.fr',
            cel_UserCube_ID__c = 'SA02',
            emailencodingkey = 'UTF-8',
            lastname = 'SA2',
            languagelocalekey = 'fr',
            cel_CEGID_Retail_User_Code__c = 'SA02',
            localesidkey = 'fr_FR_EURO',
            profileid = salesAssociate.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR004',
            cel_CEGID_Main_Store_Name__c = 'FR004',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            IsActive = true
        );
        insert salesAssociate2;
        Task doneTask1 = new Task(
            Subject = 'Done Task 1',
            cel_Activity_Status__c = 'DONE',
            Status = 'CLOSED',
            cel_customer_task_type__c = 'WE',
            cel_task_completion_date__c = Date.today().addDays(-2),
            OwnerId = salesAssociate1.Id
        );
        Task doneTask2 = new Task(
            Subject = 'Done Task 2',
            cel_Activity_Status__c = 'DONE',
            Status = 'CLOSED',
            cel_customer_task_type__c = 'WE',
            cel_task_completion_date__c = Date.today().addDays(-2),
            OwnerId = salesAssociate2.Id
        );
        doneTasks.add(doneTask1);
        doneTasks.add(doneTask2);
        insert doneTasks;
        Task openTask1 = new Task(
            Subject = 'Open Task 1',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            OwnerId = salesAssociate1.Id,
            cel_owner_store__c = 'FR004'
        );
        OpenTasks.add(openTask1);
        Task openTask2 = new Task(
            Subject = 'Open Task 2',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            OwnerId = salesAssociate1.Id,
            cel_owner_store__c = 'FR004'
        );
        OpenTasks.add(openTask2);
        Task openTask3 = new Task(
            Subject = 'Open Task 3',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            OwnerId = salesAssociate2.Id,
            cel_owner_store__c = 'FR004'
        );
        OpenTasks.add(openTask3);
        insert OpenTasks;
        Date t = date.today();
        Account a = new Account(
            FirstName = 'Assignation',
            LastName = 'Account',
            cel_Last_Contact_Date__c = Date.newInstance(2019, 5, 10),
            PersonHomePhone = '0033567',
            PersonDoNotCall = true,
            cel_customer_nearest_store__c = aStore.id
        );
        insert a;
        List<cel_Campaign_Member_Status__c> Campaignsmembers = new List<cel_Campaign_Member_Status__c>();
        Campaign c = new Campaign(name = 'ForTestcampaign', cel_Task_Due_Date__c = t.addDays(5), cel_Task_End_Date__c = t.addDays(7));
        Campaign g = new Campaign(name = 'ForTest', cel_Task_Due_Date__c = t.addDays(5));
        Campaign g1 = new Campaign(name = 'ForTest1');
        Campaign g2 = new Campaign(name = 'ForTest1');
        Campaigns.add(c);
        Campaigns.add(g);
        Campaigns.add(g1);
        Campaigns.add(g2);
        insert Campaigns;

        cel_Campaign_Member_Status__c cp = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = g.id);
        cel_Campaign_Member_Status__c cp1 = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = g1.id);
        cel_Campaign_Member_Status__c cp2 = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = c.id);
        Campaignsmembers.add(cp);
        Campaignsmembers.add(cp1);
        Campaignsmembers.add(cp2);
        insert Campaignsmembers;

        String taskToCreateDescription = 'test Template';
        String taskCAMToCreateDescription = 'CAM Template';
        CEL_TaskFromCampaign.saveTasksByCampaign(taskCAMToCreateDescription, c.id, null, null, 3, 'OTHER');
        CEL_TaskFromCampaign.saveTasksByCampaign(taskToCreateDescription, g.id, null, null, null, 'OTHER');
        CEL_TaskFromCampaign.saveTasksByCampaign(taskToCreateDescription, g1.id, null, null, null, 'OTHER');
        CEL_TaskFromCampaign.saveTasksByCampaign(taskToCreateDescription, g2.id, null, null, null, 'OTHER');
        Test.stopTest();

        task taskCAM = [
            SELECT ID, cel_Customer_Task_Type__c, Owner.Name, cel_duration__c, cel_priority__c, OwnerId
            FROM TASK
            WHERE Subject = 'ForTestcampaign'
            LIMIT 1
        ];

        System.assertEquals('CAM', taskCAM.cel_Customer_Task_Type__c, 'Task Type should be CAM');
        System.assertEquals(salesAssociate2.id, taskCAM.OwnerId, 'Task CAM must be assigned to sales associate 2');
        List<Task> taskOpenForSalesAssociate2AfterAssignation = [
            SELECT id, subject
            FROM TASK
            WHERE cel_Activity_Status__c = 'TODO' AND OwnerId = :SalesAssociate2.id
        ];
        System.AssertEquals(3, taskOpenForSalesAssociate2AfterAssignation.size(), 'Sales associate 2 must have 2 tasks open after assignation!!!!');
        System.assertEquals(20, taskCAM.cel_duration__c, 'Duration should be 20');
        System.assertEquals(6, taskCAM.cel_priority__c, 'Priority should be 6');
        List<Campaign> updatedCampaigns = [SELECT id, cel_assignation_rule__c FROM Campaign];
        for (Campaign aCamp : updatedCampaigns) {
            System.assertEquals('OTHER', aCamp.cel_assignation_rule__c, 'Assignation rule must be OTHER');
        }
    }
}