@isTest
public class CEL_UserMgr_TEST {    
    
    @isTest
    static void testHasFieldEditAccess() {
        System.assertEquals(false,CEL_UserMgr.hasFieldEditAccess('Account', 'ID'));
    }
    
        @isTest
    static void testGetMapContactsUsers() {
       CEL_UserMgr.getMapContactsUsers();
    }
    
    @isTest
    static void testGetMapUsers() {
        CEL_UserMgr.getMapUsers();
    }
    
    @isTest
    static void testGetSystemUsers() {
        CEL_UserMgr.getSystemUsers();
    }

}