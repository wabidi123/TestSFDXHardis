@IsTest
public class CEL_DUE_PatchFeedback_Helper_Test {
    static Map<String, cel_due_survey__mdt> surveysID = CEL_CustomMetadataMgr.getDueMetaFromTemplate();
    @testSetup
    static void setup() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User user1 = new User(
            alias = 'test1',
            email = 'test1@celine.fr',
            cel_UserCube_ID__c = 'testAns1',
            cel_Entry_Date__c = date.Today(),
            emailencodingkey = 'UTF-8',
            profileid = storeManager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Code_CGID_of_store__c = 'FR001'
        );
        insert user1;
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'cel_due_user_update_task' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(
            AssigneeId = user1.Id,
            PermissionSetId = byPassPset.Id
        );
        insert permissionSetAssignment;
        System.runAs(user1) {
            Account aStore = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_addr_1_country__c = 'FRA',
                name = 'storetest',
                cel_store_distribution_channel__c ='RETAIL',
                cel_c_care_email_active__c =true,
                cel_store_code_Y2__c = 'FR001'
            );
            insert aStore;
            Account anAccount = new Account(
                RecordTypeID = CEL_Constants.peronAccountRtID,
                FirstName = 'Client',
                LastName = 'Answer',
                cel_ext_account_id__c = 'DIG0001XBCS',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_customer_local_type__c = 'True',
                cel_segmentation__c = 'VIC',
                cel_main_store__c = aStore.Id,
                cel_last_after_sales_voc_bad_grade_date__c = date.Today().addDays(-7),
                cel_last_retail_voc_bad_grade_date__c = date.Today().addDays(-7),
                OwnerId = user1.id,
                cel_customer_main_store__c = 'FR001'
            );
            insert anAccount;
            Case aCase = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_claim_source__c = aStore.Id,
                AccountId = anAccount.Id,
                Origin = 'CLI'
            );
            insert aCase;
            due__Diduenjoy_Feedback__c aFeedback = new due__Diduenjoy_Feedback__c(
                due__Account__c = anAccount.id,
                due__Custom_0__c = String.valueOf(aCase.Id),
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.exampleforBGASQ.com',
                due__Profile__c = 'Admin',
                due__Solved__c = true,
                due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_AFTER_SALES).cel_due_survey_id__c
            );
            insert aFeedback ;
            due__Diduenjoy_Answer__c anAnswer1 = new due__Diduenjoy_Answer__c(
                due__Translated_Question__c = System.Label.cel_due_nps_question,
                due__Step__c = 0,
                due__Question_Type__c ='rating',
                due__Score__c = 5,
                due__Diduenjoy_Feedback__c = aFeedback.Id,
                due__Position__c = 0,
                due__Question__c = System.Label.cel_due_nps_question
            );
            insert anAnswer1;
            due__Tag__c aTag = new due__Tag__c(
                due__InternalId__c ='00DUETAG',
                due__Kind__c ='action_taken',
                Name ='Call'
            );
            insert aTag;
            due__Tagging__c aTagging = new due__Tagging__c(
                due__Diduenjoy_Feedback__c = aFeedback.Id,
                due__Feeling__c = 'negative',
                due__Kind__c ='action_taken',
                Name ='Call',
                due__Tag__c =aTag.Id
            );
            insert aTagging;
        }
    }
    @IsTest
    static void testDUECallout(){
        Test.startTest();
        CEL_DUE_Feedback_Mock httpMock = new CEL_DUE_Feedback_Mock();
        Test.setMock(HttpCalloutMock.class, httpMock);
        due__Diduenjoy_Feedback__c aFeedback = [Select Id,due__InternalId__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGASQ.com'] ;
        List<Task> testTasks = [SELECT ID,cel_Activity_Status__c,cel_root_cause__c,cel_customer_task_type__c,cel_action_taken__c,cel_diduenjoy_feedback__c from TASK WHERE cel_diduenjoy_feedback__c =: aFeedback.Id] ;
        CEL_DUE_PatchFeedback_Helper.getFeedbacksFromTasks(JSON.serialize(testTasks));
        Test.stopTest();
        List<HTTPRequest> requests = httpMock.requests;
        Map<Id,due__Diduenjoy_Feedback__c> feedbacks =new Map<Id, due__Diduenjoy_Feedback__c>([Select Id,due__InternalId__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGASQ.com'] );
        HttpResponse response = CEL_DUE_PatchFeedback_Helper.callDueExternalAPI(feedbacks,testTasks);
        System.assertNotEquals(null, response, 'response should not be null !!!');
        System.assertEquals(1, requests.size(), 'We should have 1 request !!!');
        System.assertEquals(200, response.getStatusCode(), 'Status must be 200 !!!');

    }
}