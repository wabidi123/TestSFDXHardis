@isTest
public class CEL_Batch_ClaimOwner_Inactive_Test {
    @testSetup
    static void testSetup() {
        List <User> listeUsers = new List <User>();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User anActiveUser = new User(
            alias = 'userAct',
            email = 'testUserActive@celine.fr',
            cel_UserCube_ID__c = 'userActiv',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USER_ACTIVE.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_C_CARE_repair_centres__c = 'RCCA002',
            cel_C_CARE_managed_wholesalers__c = '14112',
            cel_c_care_retail_stores__c ='FRS01',
            cel_C_CARE_role__c = 'ASQM',
            cel_C_CARE_user__c = true
        );
        listeUsers.add(anActiveUser);
        User anInactiveUser = new User(
            alias = 'userInac',
            email = 'testUserInactive@celine.fr',
            cel_UserCube_ID__c = 'userInact',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USER_INACTIVE.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_C_CARE_repair_centres__c = 'RCCA002',
            cel_C_CARE_managed_wholesalers__c = '14112',
            cel_c_care_retail_stores__c ='FRS01',
            cel_C_CARE_role__c = 'ASQM',
            cel_C_CARE_user__c = true
        );
       listeUsers.add(anInactiveUser);
	   insert listeUsers;
        System.runAs(anInactiveUser) {
            Account anAccount = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'account test', cel_store_code_Y2__c='FRS01');
            insert anAccount;
            Case aCaseCLDTC = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_claim_status__c = 'CLDTC',
                cel_ccare_claim_source__c = anAccount.Id,
                OwnerId = anInactiveUser.Id
            );
            insert aCaseCLDTC;
        }
        Product2 aProduct = new Product2 (Name = 'lunettes');
        insert aProduct;
    }
        @isTest
    static void testBatch() {
        //make the user inactiv to test case owner error
        User aUser = [SELECT Id, isActive FROM USER WHERE  alias = 'userInac' AND
            email = 'testUserInactive@celine.fr' LIMIT 1];
        aUser.isActive = false;
        update aUser;
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            DmlException expectedException;
            Test.startTest();
				Database.executeBatch(new CEL_Batch_ClaimOwner_Inactive());
       	    Test.stopTest();
         	Case aCase = [SELECT Id, cel_product__c from CASE WHERE cel_ccare_claim_status__c = 'CLDTC' LIMIT 1];
            Product2 aProduct = [SELECT Id from Product2 LIMIT 1];
            try {
                aCase.cel_product__c=aProduct.id;
            	update aCase;
            } catch (DmlException ex) {
                expectedException = ex;
            } 
             Case aCaseUpdated = [SELECT Id, Owner.Alias from CASE LIMIT 1];
            List <Task> tasks = [SELECT Id FROM Task];
            System.assertEquals(null, expectedException, 'No error should be generated !!!');
            System.assertEquals(aCaseUpdated.Owner.Alias, 'userAct', 'Case owner should change to an active user !!!');
            System.assertEquals(2, tasks.size(), 'New tasks should be generated');
        }
    }
}