@isTest
public class CEL_BatchAssigneUserPermissionSet_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> stores = new List <Account>();
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            Profile salesAssociate = [SELECT id, name FROM profile WHERE name = 'sales Associate' LIMIT 1];
            Profile depStoreManager = [SELECT id, name FROM profile WHERE name = 'department store manager' LIMIT 1];

            List<User> listeUsers = new List<User>();
            User userSA = new User(
                alias = 'userSA',
                email = 'userSATest@celine.fr',
                cel_UserCube_ID__c = 'test9',
                cel_Out_Date__c = date.today().addDays(1),
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                localesidkey = 'fr_FR_EURO',
                profileid = salesAssociate.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'FR001',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_user_employee_status__c = 'ATE'
            );

            User userSM = new User(
                alias = 'userSM',
                email = 'userSMTest@celine.fr',
                cel_UserCube_ID__c = 'test10',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'FR001',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Meta_Store_Manager__c = true,
                cel_Meta_Associated_Stores__c = 'FR001;FR002',
                cel_user_employee_status__c = 'ATE',
                cel_CEGID_Secondary_Stores_Name__c='FR001;IE001'
            );

            User userDSM = new User(
                alias = 'userDSM',
                email = 'userDSMTest@celine.fr',
                cel_UserCube_ID__c = 'test11',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                localesidkey = 'fr_FR_EURO',
                profileid = depStoreManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'FR001',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Meta_Store_Manager__c = true,
                cel_Meta_Associated_Stores__c = 'FR001;FR002',
                cel_user_employee_status__c = 'ATE'
            );

            listeUsers.add(userSA);
            listeUsers.add(userSM);
            listeUsers.add(userDSM);

            insert listeUsers;

            Account store1 = new Account(
                name = 'StoreAccount1',
                recordtypeid = CEL_Constants.storeRtID,
                cel_store_code_Y2__c='IE001',
                cel_store_status__c ='Closed'

            );
            Account store2 = new Account(
                name = 'StoreAccount2',
                recordtypeid = CEL_Constants.storeRtID,
                cel_store_code_Y2__c='FR001',
                cel_store_status__c ='Closed'

            );

            stores.add(store1);
            stores.add(store2);
            insert stores;
        }
    }
    @isTest
    static void testInsertUsersAssignUserPSET() {
        Test.startTest();
        Map<Id, User> listeUsers = new Map<Id, User>(
            [SELECT Id FROM User WHERE Email IN ('userSATest@celine.fr', 'userSMTest@celine.fr', 'userDSMTest@celine.fr')]
        );

        List<PermissionSetAssignment> listePsetAss = [
            SELECT Id
            FROM PermissionSetAssignment
            WHERE Assignee.Id IN :listeUsers.keySet() AND PermissionSetId IN (SELECT Id FROM PermissionSet WHERE IsOwnedByProfile = FALSE)
        ];
        delete listePsetAss;

        List<User> lsBefore = [
            SELECT Id
            FROM User
            WHERE
                Id IN :listeUsers.keySet()
                AND IsActive = TRUE
                AND Id NOT IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSet.IsOwnedByProfile = FALSE)
        ];
        System.assertEquals(3, lsBefore.size(), 'Size of liste before batch execution Should 3 !!!');
        List<User> UsersBeforeAssign = [
            SELECT Id
            FROM User
            WHERE
                Id IN :listeUsers.keySet()
                AND IsActive = TRUE
                AND Id  IN (SELECT AssigneeId FROM PermissionSetAssignment where PermissionSetGroupId !=null )
        ];

        System.AssertEquals(UsersBeforeAssign.size(),0,'this users are not assigned to Any Pset Group');

        CEL_BatchAssigneUserPermissionSet batch = new CEL_BatchAssigneUserPermissionSet(listeUsers.keySet());
        database.executeBatch(batch);
        Test.stopTest();
        List<User> lsAfter = [
            SELECT Id
            FROM User
            WHERE
                Id IN :listeUsers.keySet()
                AND IsActive = TRUE
                AND Id NOT IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSet.IsOwnedByProfile = FALSE)
        ];

        User u1 = [SELECT  id , cel_CEGID_Secondary_Stores_Name__c FROM User WHERE cel_UserCube_ID__c = 'test10'];
        System.AssertEquals(null ,u1.cel_CEGID_Secondary_Stores_Name__c,'this stores are closed');
        System.assertEquals(0, lsAfter.size(), 'Size of liste After batch execution Should be 0 !!!');
        List<User> UserAfterAssign = [
            SELECT Id
            FROM User
            WHERE
                Id IN :listeUsers.keySet()
                AND IsActive = TRUE
                AND Id IN (SELECT AssigneeId FROM PermissionSetAssignment where PermissionSetGroupId !=null)
        ];
        System.AssertEquals(UserAfterAssign.size(),3,'this users are assigned to Pset Group');
       
        PermissionSetAssignment  psetSA = [
            SELECT id, PermissionSetGroup.MasterLabel
            FROM PermissionSetAssignment
            WHERE Assigneeid IN (SELECT Id FROM User WHERE Email = 'userSATest@celine.fr')
            AND  PermissionSet.IsCustom= TRUE AND  PermissionSetGroupId !=null];
        
         PermissionSetAssignment  psetSM = [
            SELECT id, PermissionSetGroup.MasterLabel
            FROM PermissionSetAssignment
            WHERE Assigneeid IN (SELECT Id FROM User WHERE Email = 'userSMTest@celine.fr')
            AND  PermissionSet.IsCustom= TRUE AND  PermissionSetGroupId !=null];
        
         PermissionSetAssignment psetDSM = [
            SELECT id, PermissionSetGroup.MasterLabel
            FROM PermissionSetAssignment
            WHERE Assigneeid IN (SELECT Id FROM User WHERE Email = 'userDSMTest@celine.fr')
            AND  PermissionSet.IsCustom= TRUE AND  PermissionSetGroupId !=null];
    
        System.AssertEquals(psetSA.PermissionSetGroup.MasterLabel,'Sales Associate GRP');
        System.AssertEquals(psetSM.PermissionSetGroup.MasterLabel,'Store Manager GRP');
        System.AssertEquals(psetDSM.PermissionSetGroup.MasterLabel,'Department Store Manager GRP');

    }
}