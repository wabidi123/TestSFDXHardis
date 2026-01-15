@isTest
public class CEL_UserTriggerHandler_Test {
    @TestSetup
    static void CreateTestData() {
        Territory2Model tm = new Territory2Model(name = 'TestModel', DeveloperName = 'Test');
        insert tm;

        List<Territory2Type> ls = Test.loadData(Territory2Type.sObjectType, 'territory_test_data');
        Territory2Type tp = ls.get(0);

        List<Territory2> trs = new List<Territory2>();
        Territory2 t1 = new Territory2(
            Name = 'Test1',
            Description = 'Test - FR001',
            Territory2ModelId = tm.id,
            DeveloperName = 'Test1',
            Territory2Typeid = tp.id
        );
        trs.add(t1);

        Territory2 t2 = new Territory2(
            Name = 'Test2',
            Description = 'Test - FR002',
            Territory2ModelId = tm.id,
            DeveloperName = 'Test2',
            Territory2Typeid = tp.id
        );
        trs.add(t2);
        insert trs;
    }
 

    @isTest
    static void getUserTriggerHandler_Test_email() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        User u1 = new User(
            alias = 'test10',
            email = 'test124@celine.fr',
            cel_UserCube_ID__c = 'test3',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR001',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            isactive = false,
            cel_user_employee_status__c = 'LTC',
            cel_Out_Date__c = date.today()
        );
        insert u1;

        u1.cel_Out_Date__c = null;

        update u1;
    }

    @isTest
    static void Test_TerretoriesCreation() {
        list<user> Users = new List<user>();
        Profile depstoremanager = [SELECT id, name FROM profile WHERE name = 'Department Store Manager' LIMIT 1];
        Profile IT = [SELECT id, name FROM profile WHERE name = 'IT' LIMIT 1];
        User u = new User(
            alias = 'withtr',
            email = 'testtr@celine.fr',
            cel_UserCube_ID__c = 'testtr',
            emailencodingkey = 'UTF-8',
            lastname = 'Test Territory',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            profileid = depstoremanager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR001',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        User u1 = new User(
            alias = 'testNOtr',
            email = 'testtr@celine.fr',
            cel_UserCube_ID__c = 'testnotr',
            emailencodingkey = 'UTF-8',
            lastname = 'Test without Territory',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            profileid = IT.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR002',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        Users.add(u);
        Users.add(u1);
        insert Users;
        list<UserTerritory2Association> userupdated = [
            SELECT id, userid, Territory2.name
            FROM UserTerritory2Association
            WHERE userid = :u.id
            LIMIT 1
        ];
        user updateduser = [SELECT id, name, (SELECT id, userid, Territory2.name FROM userTerritory2associations) FROM user WHERE id = :u1.id];
        System.AssertEquals(userupdated.size(), 1, 'we should have territory created to this user');
        System.AssertEquals(updateduser.UserTerritory2Associations.size(), 0, 'No territory should be created');
    }
    @isTest
    static void disActivateUserTest() {
        Profile CSC = [SELECT id, name FROM profile WHERE name = 'CSC' LIMIT 1];
        Test.startTest();
        User u1 = new User(
            email = 'testisactive@celine.fr',
            alias = 'alias1',
            cel_UserCube_ID__c = 'testCube',
            emailencodingkey = 'UTF-8',
            lastname = 'TestLN',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            profileid = CSC.Id,
            cel_Code_CGID_of_store__c = 'FR002',
            timezonesidkey = 'Europe/Paris',
            IsActive = true,
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_user_employee_status__c = 'ATE'
        );
        insert u1;
        Test.stopTest();
        u1.IsActive = false;
        update u1;
        User u = [SELECT Id, cel_user_employee_status__c, cel_Out_Date__c, isActive FROM User WHERE lastname = 'TestLN' LIMIT 1];
        System.assertEquals('ICE', u.cel_user_employee_status__c, 'The user status should be equal to ICE !!! ');
        System.assertEquals(date.today(), u.cel_Out_Date__c, 'The date out should be equal to today !!! ');
    }
    @isTest
    static void populateMainSAContactTest(){
        List<User> users = new List<User>();
        Profile salesAssociate = [SELECT id, name FROM profile WHERE name ='sales Associate' LIMIT 1];
		Profile csc = [SELECT id, name FROM profile WHERE name = 'CSC' LIMIT 1];
        Contact ct = new contact(Firstname = 'Testing', Lastname = 'test', cel_ext_sale_associate_code__c = 'main.SA');
        insert ct;
		Contact ct2 = new contact(Firstname = 'Testing2', Lastname = 'test2', cel_ext_sale_associate_code__c = 'main.SA2');
        insert ct2;
        Test.startTest();
        User u1 = new User(
            email = 'testisactive@celine.fr',
            alias = 'alias1',
            cel_UserCube_ID__c = 'testCube',
            emailencodingkey = 'UTF-8',
            lastname = 'TestLN',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            profileid = salesAssociate.Id,
            cel_Code_CGID_of_store__c = 'FR002',
            timezonesidkey = 'Europe/Paris',
            IsActive = true,
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_user_employee_status__c = 'ATE',
            cel_CEGID_Retail_User_Code__c = 'main.SA'
        );
        users.add(u1);
		User u2 = new User(
            email = 'testisactiveCSC@celine.fr',
            alias = 'alias122',
            cel_UserCube_ID__c = 'CubeCSC',
            emailencodingkey = 'UTF-8',
            lastname = 'TestLN2',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            profileid = csc.Id,
            cel_Code_CGID_of_store__c = 'FR002',
            timezonesidkey = 'Europe/Paris',
            IsActive = true,
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_user_employee_status__c = 'ATE',
            cel_CEGID_Retail_User_Code__c = 'main.SA2'
        );
        users.add(u2);
		User u3 = new User(
            email = 'testisactive3@celine.fr',
            alias = 'alias3',
            cel_UserCube_ID__c = 'testCube3',
            emailencodingkey = 'UTF-8',
            lastname = 'TestLN3',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            profileid = salesAssociate.Id,
            cel_Code_CGID_of_store__c = 'FR002',
            timezonesidkey = 'Europe/Paris',
            IsActive = true,
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_user_employee_status__c = 'ATE',
            cel_CEGID_Retail_User_Code__c = 'main.SA3'
        );
        users.add(u3);
		insert users ;
        Test.stopTest();
        User testUser = [SELECT Id, cel_CEGID_Retail_User_Code__c, cel_Main_SA_Contact__c FROM USER WHERE cel_CEGID_Retail_User_Code__c = 'main.SA'];
		User testUser2 = [SELECT Id, cel_CEGID_Retail_User_Code__c, cel_Main_SA_Contact__c FROM USER WHERE cel_CEGID_Retail_User_Code__c = 'main.SA2'];
		User testUser3 = [SELECT Id, cel_CEGID_Retail_User_Code__c, cel_Main_SA_Contact__c FROM USER WHERE cel_CEGID_Retail_User_Code__c = 'main.SA3'];
        System.assertEquals(ct.Id, testUser.cel_Main_SA_Contact__c, 'The user main SA contact should be equal to contact id !!! ');
		System.assertEquals(null, testUser2.cel_Main_SA_Contact__c, 'The user main SA contact should be null because is a CSC user !!! ');
		System.assertEquals(null, testUser3.cel_Main_SA_Contact__c, 'The user main SA contact should be null !!! ');
    }
}