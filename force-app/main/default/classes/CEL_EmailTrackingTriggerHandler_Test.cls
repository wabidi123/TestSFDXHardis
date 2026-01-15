@isTest
public class CEL_EmailTrackingTriggerHandler_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Case aCase = new Case(recordtypeid = CEL_Constants.caseCCareID);
            insert aCase;
            List<cel_email_tracking__c> listEmailTracking = new List<cel_email_tracking__c>();
            cel_email_tracking__c emailTrack = new cel_email_tracking__c(
                cel_case_id__c = aCase.Id,
                cel_template__c = 'A_TEMPLATE_ESTIMATED_PRICE',
                cel_status__c = 'New',
                RecordTypeId = CEL_Constants.EmailAfterSalesID
            );
            listEmailTracking.add(emailTrack);
            cel_email_tracking__c emailTrackwith_ExtId = new cel_email_tracking__c(
                cel_case_id__c = aCase.Id,
                cel_template__c = 'D_TEMPLATE_QUOTATION_VALIDATION',
                cel_status__c = 'Error',
                cel_external_id__c = 'idcase_template',
                RecordTypeId = CEL_Constants.EmailAfterSalesID
            );
            listEmailTracking.add(emailTrackwith_ExtId);
            cel_email_tracking__c emailTrack1 = new cel_email_tracking__c(
                cel_template__c = '010_PBL',
                cel_status__c = 'ERROR',
                cel_external_id__c = 'ETR001',
                cel_retry__c = true,
                RecordTypeId = CEL_Constants.OmsEmailTrackingRecordTypeId
            );
            listEmailTracking.add(emailTrack1);
            cel_email_tracking__c emailTrack2 = new cel_email_tracking__c(
                cel_template__c = '010_PBL',
                cel_status__c = 'ERROR',
                cel_external_id__c = 'ETR002',
                cel_retry__c = true,
                RecordTypeId = CEL_Constants.OmsEmailTrackingRecordTypeId
            );
            listEmailTracking.add(emailTrack2);
        	insert listEmailTracking;
        }
    }

    @isTest
    static void testInsert() {
        cel_email_tracking__c anEmailTrack = [
            SELECT Id, cel_case_id__c, cel_external_id__c, cel_template__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'A_TEMPLATE_ESTIMATED_PRICE'
            LIMIT 1
        ];

        System.assertequals(
            String.join(new List<String>{ (String) anEmailTrack.cel_case_id__c, anEmailTrack.cel_template__c }, '_'),
            anEmailTrack.cel_external_id__c,
            'External ID should be equal to caseID + _ + A_TEMPLATE_ESTIMATED_PRICE !!!'
        );
        cel_email_tracking__c emailTrackwith_ExtId = [SELECT Id, cel_case_id__c,cel_external_id__c, cel_template__c,cel_status__c FROM cel_email_tracking__c WHERE cel_status__c = 'Error' LIMIT 1];
        System.assertequals(emailTrackwith_ExtId.cel_external_id__c,'idcase_template','ExternalId should not be generated once is Filled');
    }
}