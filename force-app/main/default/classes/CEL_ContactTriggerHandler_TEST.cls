@isTest
public class CEL_ContactTriggerHandler_TEST {
    @TestSetup
    static void testSetup() {
        List<User> users = new List<User>();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];

        User u1 = new User(
            alias = 'test1',
            email = 'test1@celine.fr',
            cel_UserCube_ID__c = 'test1',
            emailencodingkey = 'UTF-8',
            profileid = storeManager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USER1.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_local_CRM_manager__c = false
        );

        User u2 = new User(
            alias = 'test2',
            email = 'test2@celine.fr',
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
            cel_CEGID_Retail_User_Code__c = 'USER2.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_local_CRM_manager__c = true
        );
        users.add(u1);
        users.add(u2);
        insert users;

        Contact contact1 = new Contact(FirstName = 'c1Fname', LastName = 'c1Lname', cel_ext_sale_associate_code__c = 'USER1.ID');
        Contact contact2 = new Contact(
            FirstName = 'c2Fname',
            LastName = 'c2Lname',
            cel_ext_sale_associate_code__c = 'USER2.ID',
            cel_local_CRM_manager__c = true
        );
        insert contact2;
        insert contact1;
    }

    @isTest
    static void TestLocalCRMmanager() {
        Test.startTest();
        Contact getc1 = [
            SELECT Id, cel_local_CRM_manager__c, cel_ext_sale_associate_code__c
            FROM Contact
            WHERE cel_ext_sale_associate_code__c = 'USER1.ID'
        ];
        Contact getc2 = [
            SELECT Id, cel_local_CRM_manager__c, cel_ext_sale_associate_code__c
            FROM Contact
            WHERE cel_ext_sale_associate_code__c = 'USER2.ID'
        ];

        getc2.cel_local_CRM_manager__c = false;
        update getc2;

        getc1.cel_local_CRM_manager__c = true;
        update getc1;
        Test.stopTest();

        User getu1 = [SELECT Id, cel_local_CRM_manager__c, cel_CEGID_Retail_User_Code__c FROM User WHERE cel_CEGID_Retail_User_Code__c = 'USER1.ID'];
        System.assertEquals('USER1.ID', getu1.cel_CEGID_Retail_User_Code__c, 'cel_ext_sale_associate_code__c must be USER1.ID');
        System.assertEquals(true, getu1.cel_local_CRM_manager__c, 'user1 must be local');
        User getu2 = [SELECT Id, cel_local_CRM_manager__c, cel_CEGID_Retail_User_Code__c FROM User WHERE cel_CEGID_Retail_User_Code__c = 'USER2.ID'];
        System.assertEquals(false, getu2.cel_local_CRM_manager__c, 'user2 must not be local');

    }
}