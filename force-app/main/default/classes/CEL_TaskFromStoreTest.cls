@isTest
public class CEL_TaskFromStoreTest {
    @isTest
    static void testSaveTasksByStore() {
        Cel_DataFactoryForTests.createCustomSettings();
        Date testDate = Date.today().addDays(3);
        List<Account> accts = Cel_DataFactoryForTests.createAccounts(1);
        Account a = accts.get(0);
        Contact aContact = new Contact(FirstName = 'Fname2', LastName = 'Lname2');
        insert aContact;
        Profile salesAssociate = [SELECT id, name FROM profile WHERE name = 'Sales Associate' LIMIT 1];
        User u = new User(
            alias = 'tesStore',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            profileid = salesAssociate.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'A12',
            cel_CEGID_Retail_User_Code__c = 'USER.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = aContact.id
        );
        insert u;
        List<Account> listeAccounts = new List<Account>();
        Id storeRtID = CEL_Constants.storeRtID;
        Account store = new Account(name = 'Store', recordtypeid = storeRtID, cel_addr_1_country__c = 'AUS', cel_store_code_Y2__c = 'A12');
        listeAccounts.add(store);
        Account store2 = new Account(name = 'Store2', recordtypeid = storeRtID, cel_addr_1_country__c = 'AUS', cel_store_code_Y2__c = 'A13');
        listeAccounts.add(store2);
        insert listeAccounts;
        Task taskToCreate = new Task(ActivityDate = testDate, Subject = 'TestSubject', Description = 'test Template');
        Map<String, String> createResult = CEL_TaskFromStore.saveTasksByStore(taskToCreate, store.Id);
        Map<String, String> createResultToNull = CEL_TaskFromStore.saveTasksByStore(taskToCreate, store2.Id);

        String aLabel = System.Label.cel_task_create_success;
        String aLabelTwo = System.Label.cel_task_create_no_users_msg;
        System.assertNotEquals('true', new List<String>(createResult.keySet())[0], 'Result should be true !!!');
        System.assertNotEquals('false', new List<String>(createResultToNull.keySet())[0], 'Result should be false !!!');
        System.assertNotEquals(aLabel, createResult.get('true'), 'Task should be created successfully !!!');
        System.assertNotEquals(aLabelTwo, createResult.get('false'), 'No user found for that store !!!');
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
            System.assertEquals(true, CEL_TaskFromStore.getUserAccess());
        }

    }
}