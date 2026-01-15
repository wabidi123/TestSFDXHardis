@istest
public class CEL_AsyncUpdateUserTest {
 @isTest
    Public static void getAsyncDesactiveUsers () {

        List<User> users = new List <User>();
        Profile storeManager = [select id, name from profile where name = 'store Manager' limit 1] ;
        Profile salesAssociate = [select id, name from profile where name = 'sales Associate' limit 1] ;

        User ud = new User(alias = 'testu', email='test123u@celine.fr', cel_UserCube_ID__c = 'test9', cel_Out_Date__c = date.today().addDays(1),
                          emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='fr',
                          localesidkey='fr_FR_EURO', profileid = salesAssociate.Id, country='France',cel_Code_CGID_of_store__c='FR001',
                          timezonesidkey='Europe/Paris', username=Cel_DataFactoryForTests.getTestUniqueUserName() , cel_user_employee_status__c = 'ATE'
                         );
        insert ud;

        User u = new User(alias = 'test123u', email='test1234u@celine.fr', cel_UserCube_ID__c = 'test10',
                          emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='fr',
                          localesidkey='fr_FR_EURO', profileid = storeManager.Id, country='France',cel_Code_CGID_of_store__c='FR001',
                          timezonesidkey='Europe/Paris', username=Cel_DataFactoryForTests.getTestUniqueUserName() , cel_Meta_Store_Manager__c = true ,
                          cel_Meta_Associated_Stores__c = 'FR001;FR002' , cel_user_employee_status__c = 'ATE'
                         );
        insert u;
        users.add(u);
        users.add(ud);

        user ActiveU=[ select id ,isactive from user where cel_UserCube_ID__c = 'test9'];
        System.assertEquals(ActiveU.isactive,true);  
        Test.startTest();
            CEL_AsyncUpdateUser job = new CEL_AsyncUpdateUser(users);
            system.enqueueJob(job);
        Test.stopTest();
        user inactiveU=[ select id ,isactive from user where cel_UserCube_ID__c = 'test9'];
        System.assertEquals(inactiveU.isactive,false);

    }
}