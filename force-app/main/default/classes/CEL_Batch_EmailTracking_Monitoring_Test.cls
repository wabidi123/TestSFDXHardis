@istest
public class CEL_Batch_EmailTracking_Monitoring_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        List<cel_email_tracking__c> emailsTracking = new List<cel_email_tracking__c>();
        System.runAs(owner) {
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
            User aUser = new User(
                alias = 'testuser',
                email = 'test@celine.fr',
                cel_UserCube_ID__c = 'TrackMonit',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                cel_CEGID_Retail_User_Code__c = 'USER.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName()
            );
            insert aUser;

                Account sourceStore = new Account(
                    recordtypeid = CEL_Constants.storeRecordType,
                    name = 'sourceTest',
                    cel_store_code_Y2__c = 'MR03',
                    cel_addr_1_country__c = 'FRA'
                );
                insert sourceStore;
                Account aAccount = new Account(recordtypeid = CEL_Constants.peronAccountRtID, Firstname = 'acc', Lastname = 'Test');
                insert aAccount;
                Case aCase = new Case(
                    recordtypeid = CEL_Constants.caseCCareID,
                    AccountId = aAccount.id,
                    cel_ccare_claim_source__c = sourceStore.id,
                    OwnerId = aUser.id,
                    cel_ccare_client_email__c = 'test@email.com'
                );
                insert aCase;
                cel_email_tracking__c emailTrack = new cel_email_tracking__c(
                    cel_case_id__c = aCase.Id,
                    cel_template__c = 'A_TEMPLATE_ESTIMATED_PRICE',
                    cel_status__c = 'Error',
                    cel_error_description__c = 'Read timed out',
                    RecordTypeId = CEL_Constants.EmailAfterSalesID

                );
                emailsTracking.add(emailTrack);

            	cel_email_tracking__c emailTrackOMS = new cel_email_tracking__c(
                    cel_template__c = '030_ORDER_CONFIRMATION',
                    cel_status__c = 'Error',
                    cel_error_description__c = 'Order confirmation error',
                    cel_external_id__c = '030_OMS',
                    RecordTypeId = CEL_Constants.OmsEmailTrackingRecordTypeId 

                );
                emailsTracking.add(emailTrackOMS);

            	cel_email_tracking__c emailTrackDUE = new cel_email_tracking__c(
                    cel_case_id__c = aCase.Id,
                    cel_template__c = 'TEMPLATE_DUE_AFTER_SALES',
                    cel_status__c = 'Error',
                    cel_error_description__c = 'DUE after sales email tracking error',
                    cel_external_id__c = 'DUE_AFTER_SALES_001',
                    RecordTypeId = CEL_Constants.EmailTrackingDUERecordType 
                );
                emailsTracking.add(emailTrackDUE);
            	insert emailsTracking ;
        }
    }

    @isTest
    static void testMonitoringEmail() {
        Test.startTest();
        CEL_Batch_EmailTracking_Monitoring monit = new CEL_Batch_EmailTracking_Monitoring(Date.today());
        monit.execute(null);
        Integer emailInvocations = Limits.getEmailInvocations();
        System.assertEquals(3, emailInvocations, '3 emails should have been sent');
        Test.stopTest();
    }
}