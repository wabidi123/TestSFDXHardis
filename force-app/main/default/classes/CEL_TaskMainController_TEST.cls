@isTest
public class CEL_TaskMainController_TEST {
    @testSetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
            insert aContact;
            List<cel_Profile_concerned_by_global_task__mdt> profilesConcernedMetadataRecords = [
                SELECT Id, label, cel_Profile_Id_concerned_global_task__c
                FROM cel_Profile_concerned_by_global_task__mdt
            ];
            Profile profileConcerned = [SELECT id, name FROM profile WHERE name = :profilesConcernedMetadataRecords.get(0).label LIMIT 1];
            User u = new User(
                alias = 'test123',
                email = 'test1234@celine.fr',
                cel_UserCube_ID__c = 'test2',
                emailencodingkey = 'UTF-8',
                profileid = profileConcerned.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'test0',
                cel_CEGID_Retail_User_Code__c = 'USER.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact.id
            );
            insert u;
        }
    }
    @isTest
    static void testSaveTasksByStore() {
        Test.startTest();
        Cel_DataFactoryForTests.createCustomSettings();
        Date testDate = Date.today().addDays(3);
        List<Account> accts = Cel_DataFactoryForTests.createAccounts(1);
        Account a = accts.get(0);
        List<Account> storesList = new List<Account>();
        for (Integer i = 0; i < 2; i++) {
            Account st = new Account(
                Name = 'Store' + i,
                RecordTypeID = CEL_Constants.storeRecordType,
                cel_store_status__c = 'Open',
                cel_store_code_Y2__c = 'test' + i
            );
            storesList.add(st);
        }
        insert storesList;
        String storeListId = '';
        for (Account store : storesList) {
            storeListId = storeListId + ';' + store.Id;
        }
        Task taskToCreate = new Task(ActivityDate = testDate, Subject = 'TestSubject', Description = 'test Template');
        Map<String, String> createResult = CEL_TaskMainController.saveTasksByStore(taskToCreate, storeListId);
        Map<String, String> createResult_null = CEL_TaskMainController.saveTasksByStore(null, storeListId);
        Test.stopTest();
        System.assertNotEquals(null, createResult);
    }

    @isTest
    static void testGeUserAccess() {
        Profile p;
        List<Profile> profileList = [SELECT id FROM profile WHERE NAME LIKE '%sys%'];
        if (profileList.size() > 0)
            p = profileList.get(0);
        else
            throw new System.Nullpointerexception();
        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test1',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            profileid = p.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'CEL01',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        insert u;
        System.runAs(u) {
            System.assertEquals(true, CEL_TaskMainController.getUserAccess());
        }

    }

    @isTest
    static void testGetAvailableList() {
        System.assertNotEquals(null, CEL_TaskMainController.getAvailableList());
    }
}