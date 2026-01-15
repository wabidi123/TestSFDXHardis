@isTest
public class CEL_BatchCloseReassignmentTest {
    @TestSetup
    static void CreateTestData() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Account customer1 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'VIC',
                cel_total_sales_12_months__c = 1200,
                cel_customer_local_type__c = 'True',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_customer_main_store__c = 'FR008'
            );
            insert customer1;
            Account customer2 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123ECT',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_segmentation__c = 'VVIC',
                cel_total_sales_12_months__c = 5200,
                cel_customer_local_type__c = 'True',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_customer_main_store__c = 'FR008'
            );
            insert customer2;
            cel_reassigned_SA__c rm = new cel_reassigned_SA__c();
            rm.cel_customer__c = customer1.Id ;
            rm.cel_main_sa_recommended__c = 'MAIN.SA.1' ;
            insert rm ;
            rm.cel_main_sa_final__c = null ;
            update rm ;
            Test.setCreatedDate(rm.Id, Date.today().addDays(-10));
            cel_reassigned_SA__c rm2 = new cel_reassigned_SA__c();
            rm2.cel_customer__c = customer2.Id ;
            rm2.cel_main_sa_recommended__c = 'J.TEST' ;
            rm2.cel_reassignation_date__c = null;
            insert rm2 ;
            rm2.cel_main_sa_final__c = null ;
            update rm2 ;
            Test.setCreatedDate(rm2.Id, Date.today().addDays(-2));
        }
    }
    @isTest
    static void testBatch(){
        Test.startTest();
        DataBase.executeBatch(new CEL_BatchCloseReassignmentRecommendation());
        Test.stopTest();
        cel_reassigned_SA__c rmUpdated = [SELECT id, cel_main_sa_final__c, cel_reassignation_date__c, cel_main_sa_recommended__c FROM cel_reassigned_SA__c WHERE cel_main_sa_recommended__c = 'MAIN.SA.1'] ;
        cel_reassigned_SA__c rmNotUpdated = [SELECT id, cel_main_sa_final__c, cel_reassignation_date__c, cel_main_sa_recommended__c FROM cel_reassigned_SA__c WHERE cel_main_sa_recommended__c = 'J.TEST'] ;
        System.assertEquals(rmUpdated.cel_main_sa_recommended__c, rmUpdated.cel_main_sa_final__c, 'Recommendation must be the same !');
        System.assertEquals(Date.Today(), rmUpdated.cel_reassignation_date__c, 'Reassignation date must be the same !');
        System.assertEquals(null, rmNotUpdated.cel_main_sa_final__c, 'Recommendation must be null!');
        System.assertEquals(null, rmNotUpdated.cel_reassignation_date__c, 'Reassignation date must be null because it still open !');
    }
}