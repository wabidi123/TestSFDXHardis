@isTest
public class CEL_Batch_Task_From_Campaign_Test {
    @TestSetup
    static void setup() {
        Date t = date.today();
        List<User> testUsers = new List<User>();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User user1 = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            profileid = storeManager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USER.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        testUsers.add(user1);
        User user2 = new User(
            alias = 'test123',
            email = 'test1243@celine.fr',
            cel_UserCube_ID__c = 'test3',
            emailencodingkey = 'UTF-8',
            profileid = storeManager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test3',
            cel_CEGID_Retail_User_Code__c = 'USER2.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        testUsers.add(user2);
        insert testUsers;
        Campaign testCampaign = new Campaign(Name = 'Test Campaign', cel_Task_Due_Date__c = t.addDays(5), cel_Task_End_Date__c = t.addDays(7));
        insert testCampaign;
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 10; i++) {
            Account a = new Account(
                FirstName = 'Test' + i,
                LastName = 'Account' + i,
                cel_ext_account_id__c = 'DIG0001XBB' + i,
                cel_Last_Contact_Date__c = Date.newInstance(2023, 1, 1),
                PersonHomePhone = '0033567',
                PersonDoNotCall = true,
                OwnerId = user1.Id
            );
            testAccounts.add(a);
        }
        Account a2 = new Account(
            FirstName = 'Test with',
            LastName = 'Different User',
            cel_ext_account_id__c = 'DIG0001XBB11',
            cel_Last_Contact_Date__c = Date.newInstance(2023, 1, 1),
            PersonHomePhone = '0033567',
            PersonDoNotCall = true,
            OwnerId = user2.Id
        );
        testAccounts.add(a2);
        insert testAccounts;
        List<cel_Campaign_Member_Status__c> testCampaignMembers = new List<cel_Campaign_Member_Status__c>();
        for (Account a : testAccounts) {
            cel_Campaign_Member_Status__c member = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.Id, cel_Campaign__c = testCampaign.Id);
            testCampaignMembers.add(member);
        }
        insert testCampaignMembers;
    }
    //This test allows to check the creation of tasks from a campaign.
    @isTest
    static void testCreateTaskFromCampain() {
        Test.startTest();
        Campaign testCampaign = [
            SELECT Id, Name, cel_Task_Due_Date__c, cel_Task_End_Date__c, cel_recommended_category_in_task__c, cel_Category__c
            FROM Campaign
            WHERE Name = 'Test Campaign'
            LIMIT 1
        ];
        List<Account> testAccounts = [SELECT Id, cel_ext_account_id__c FROM Account WHERE cel_ext_account_id__c LIKE 'DIG0001XBB%' LIMIT 11];
        User testUser1 = [SELECT Id, email FROM User WHERE email = 'test1234@celine.fr'];
        User testUser2 = [SELECT Id, email FROM User WHERE email = 'test1243@celine.fr'];
        CEL_Batch_Task_From_Campaign batch = new CEL_Batch_Task_From_Campaign('Test Batch', testCampaign, null, null, 5, 'ASSIGNATION CAM');
        Database.executeBatch(batch);
        Test.stopTest();
        List<Task> tasks = [SELECT Id, WhatId, cel_Customer_Task_Type__c, cel_duration__c, cel_priority__c FROM Task WHERE WhatId IN :testAccounts];
        List<Task> tasksByUser1 = [SELECT Id, OwnerId FROM Task WHERE OwnerId = :testUser1.Id];
        List<Task> tasksByUser2 = [SELECT Id, OwnerId FROM Task WHERE OwnerId = :testUser2.Id];
        System.assertEquals(5, tasksByUser1.size(), '5 Tasks should be created for User 1 !');
        System.assertEquals(1, tasksByUser2.size(), '1 Tasks should be created for User 2 !');
        System.assertEquals(6, tasks.size(), '6 Tasks should be created !');
        System.assertEquals('CAM', tasks.get(0).cel_Customer_Task_Type__c, 'Task Type should be CAM');
        System.assertEquals(20, tasks.get(0).cel_duration__c, 'Duration should be 20');
        System.assertEquals(6, tasks.get(0).cel_priority__c, 'Priority should be 6');
    }
}