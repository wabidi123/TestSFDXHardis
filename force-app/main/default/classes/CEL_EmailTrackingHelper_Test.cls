@isTest
public class CEL_EmailTrackingHelper_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<cel_email_tracking__c> listEmailTracking = new List<cel_email_tracking__c>();
            List<cel_document__c> documents = new List<cel_document__c>();
            Case aCase = new Case(recordtypeid = CEL_Constants.caseCCareID);
            insert aCase;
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
                cel_status__c = 'Error',
                cel_external_id__c = 'ETR001',
                cel_retry__c = true,
                RecordTypeId = CEL_Constants.OmsEmailTrackingRecordTypeId
            );
            listEmailTracking.add(emailTrack1);
            cel_email_tracking__c emailTrack2 = new cel_email_tracking__c(
                cel_template__c = '010_PBL',
                cel_status__c = 'Error',
                cel_external_id__c = 'ETR002',
                cel_retry__c = true,
                RecordTypeId = CEL_Constants.OmsEmailTrackingRecordTypeId
            );
            listEmailTracking.add(emailTrack2);
        	insert listEmailTracking;
            cel_document__c doc1 = new cel_document__c(
                cel_status__c = 'GENERATED',
                cel_parent_email_tracking__c = emailTrack1.Id,
                cel_external_id__c = 'DOC001',
                cel_document_type__c = 'OD'
       		);
        	documents.add(doc1);
            cel_document__c doc2 = new cel_document__c(
                cel_status__c = 'GENERATED',
                cel_parent_email_tracking__c = emailTrack2.Id,
                cel_external_id__c = 'DOC002',
                cel_document_type__c = 'OD'
            );
        	documents.add(doc2);
            cel_document__c doc3 = new cel_document__c(
                cel_status__c = 'GENERATED',
                cel_parent_email_tracking__c = emailTrack2.Id,
                cel_external_id__c = 'DOC003',
                cel_document_type__c = 'OD'
            );
        	documents.add(doc3);
            insert documents ;
        }
    }

    @isTest
    static void retryEmailTrackingTest(){
        String newExternalId ;
        List<cel_email_tracking__c> emailsToClone = [
            SELECT
                Id,
                cel_external_id__c,
                cel_template__c,
                cel_status__c,
                cel_account__c,
                RecordTypeId,
                cel_contact__c,
                cel_order_summary__c,
                cel_order_delivery_group_summary__c,
                cel_fulfillment_order__c,
                cel_store__c
            FROM
                cel_email_tracking__c
            WHERE
                cel_external_id__c IN ('ETR001','ETR002')
        ];
        CEL_EmailTrackingHelper.retrySendingEmailTrack(emailstoclone, null);
        List<cel_email_tracking__c> emailsCloned = [
            SELECT
                id,
                cel_origin_email_tracking__c,
                cel_external_id__c,
                RecordTypeId,
                cel_status__c,
                (SELECT Id, cel_parent_email_tracking__c, cel_external_id__c FROM Documents__r)
            FROM
                cel_email_tracking__c
            WHERE
                cel_origin_email_tracking__c != null
        ];
        System.AssertEquals(2, emailsCloned.size(), 'Two emails tracking must be cloned !');
        cel_email_tracking__c emailTrackSource1 = [
            SELECT
                Id,
                cel_external_id__c,
                (SELECT Id, cel_external_id__c FROM Documents__r)
            FROM
                cel_email_tracking__c
            WHERE
                cel_external_id__c ='ETR001'
        ] ;
        cel_email_tracking__c emailTrackSource2 = [
            SELECT
                Id,
                cel_external_id__c,
                (SELECT Id, cel_external_id__c FROM Documents__r)
            FROM
                cel_email_tracking__c
            WHERE
                cel_external_id__c ='ETR002'] ;
        for (cel_email_tracking__c anEmailTrack : emailsCloned) {
            if (anEmailTrack.cel_origin_email_tracking__c == emailTrackSource1.Id) {
                newExternalId = String.join(new List<String>{emailTrackSource1.cel_external_id__c, 'Retry'}, '_');
                System.AssertEquals(newExternalId, anEmailTrack.cel_external_id__c, 'We shouled append _Retry to the external ID !');
                System.AssertEquals(emailTrackSource1.Documents__r.size(), anEmailTrack.Documents__r.size(), 'All documents must be cloned !');
                System.AssertEquals(anEmailTrack.Id, anEmailTrack.Documents__r.get(0).cel_parent_email_tracking__c, 'The cloned document must be attached to the cloned email tracking !'); 
                System.AssertEquals('DOC001_Retry', anEmailTrack.Documents__r.get(0).cel_external_id__c, 'We shouled append _Retry to the external ID !');
            } else if (anEmailTrack.cel_origin_email_tracking__c == emailTrackSource2.Id) {
                newExternalId = String.join(new List<String>{emailTrackSource2.cel_external_id__c, 'Retry'}, '_');
                System.AssertEquals(newExternalId, anEmailTrack.cel_external_id__c, 'We shouled append _Retry to the external ID !');
                System.AssertEquals(emailTrackSource2.Documents__r.size(), anEmailTrack.Documents__r.size(), 'All documents must be cloned !');
                System.AssertEquals(anEmailTrack.Id, anEmailTrack.Documents__r.get(0).cel_parent_email_tracking__c, 'The cloned document must be attached to the cloned email tracking !');
            }
            System.AssertEquals(CEL_Constants.OmsEmailTrackingRecordTypeId, anEmailTrack.RecordTypeId, 'The record type of the cloned email tracking must be OMS !');
            System.AssertEquals('READY TO SEND', anEmailTrack.cel_status__c, 'Cloned email tracking status must be READY TO SEND !');
        }
    }
    @isTest
    static void vrByPassTest() {
        test.startTest();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User userWithBypass = new User(
            alias = 'usWBypas',
            email = 'userWithBypass@celine.fr',
            cel_UserCube_ID__c = 'WBypass',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            cel_Retail_User_Spoken_Language__c = 'JPN',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'bPAss',
            cel_CEGID_Retail_User_Code__c = 'USER1.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        User userWithoutBypass = new User(
            alias = 'uWBypas',
            email = 'userWithoutBypass@celine.fr',
            cel_UserCube_ID__c = 'WtBypass',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            cel_Retail_User_Spoken_Language__c = 'JPN',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'NbPAss',
            cel_CEGID_Retail_User_Code__c = 'USER2.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert userWithBypass;
            insert userWithoutBypass;
            PermissionSet psbypass = new PermissionSet(Label = 'BypassVR', Name = 'BypassVR');
            insert psbypass;
            SetupEntityAccess sea = new SetupEntityAccess(
                ParentId = psbypass.Id,
                SetupEntityId = [SELECT Id FROM CustomPermission WHERE DeveloperName = 'ByPassValidationRule'].get(0).Id
            );
            insert sea;
            PermissionSetAssignment psa = new PermissionSetAssignment(AssigneeId = userWithBypass.Id, PermissionSetId = psbypass.Id);
            insert psa;
            PermissionSet psnobypass = new PermissionSet(Label = 'NoBypassVR', Name = 'NoBypassVR');
            insert psnobypass;
            PermissionSetAssignment psa2 = new PermissionSetAssignment(AssigneeId = userWithoutBypass.Id, PermissionSetId = psnobypass.Id);
            insert psa2;
        }
        System.runAs(userWithBypass) {
            cel_email_tracking__c emailTrack = new cel_email_tracking__c(
                cel_template__c = '010_PBL',
                cel_status__c = 'READY TO SEND',
                cel_external_id__c = 'ETR003',
                cel_retry__c = true,
                RecordTypeId = CEL_Constants.OmsEmailTrackingRecordTypeId
            );
            insert emailTrack ;
        }
        System.runAs(userWithoutBypass) {
          cel_email_tracking__c emailTrackNO = new cel_email_tracking__c(
                cel_template__c = '010_PBL',
                cel_status__c = 'READY TO SEND',
                cel_external_id__c = 'ETR004',
                RecordTypeId = CEL_Constants.OmsEmailTrackingRecordTypeId
            );
            insert emailTrackNo;
            try {
                emailTrackNO.cel_retry__c = true ;
                update emailTrackNo;
            } catch (DmlException e) {
                System.assertEquals('FIELD_CUSTOM_VALIDATION_EXCEPTION', e.getDmlStatusCode(0));
            }
        }
        test.stopTest();
        List<cel_email_tracking__c> emailTrackBypass = [SELECT Id FROM cel_email_tracking__c WHERE cel_external_id__c = 'ETR003'];
        List<cel_email_tracking__c> emailTrackNoBypass = [SELECT Id FROM cel_email_tracking__c WHERE cel_external_id__c = 'ETR004' and cel_retry__c = true];
        System.assertEquals(emailTrackBypass.size(), 1, 'One email tracking must be created');
        System.assertEquals(emailTrackNoBypass.size(), 0, 'No email tracking must be created');
    }
}