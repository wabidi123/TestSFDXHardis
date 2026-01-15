@IsTest
public class CEL_DUE_TaggingTriggerHandler_Test {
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
        List<due__Diduenjoy_Answer__c> answers = new List<due__Diduenjoy_Answer__c>();
        List<due__Diduenjoy_Feedback__c> feedbacks = new List<due__Diduenjoy_Feedback__c>();
        List<Task> tasks = new List<Task>();
        List<due__Tag__c> tags = new List<due__Tag__c>();
        List<due__Tagging__c> taggings = new List<due__Tagging__c>();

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
            due__Case__c = aCase.Id,
            due__Custom_0__c = String.valueOf(aCase.Id),
            due__CreatedAt__c = Date.today(),
            due__Permalink__c = 'https://www.exampleforBGASQ.com',
            due__Profile__c = 'Admin',
            due__Solved__c = true
        );
        feedbacks.add(aFeedback) ;
        due__Diduenjoy_Feedback__c aFeedback2 = new due__Diduenjoy_Feedback__c(
            due__Account__c = anAccount.id,
            due__Case__c = aCase.Id,
            due__Custom_0__c = String.valueOf(aCase.Id),
            due__CreatedAt__c = Date.today(),
            due__Permalink__c = 'https://www.exampleforBadGradeRootCause.com',
            due__Profile__c = 'Admin',
            due__Solved__c = true
        );
        feedbacks.add(aFeedback2) ;
        insert feedbacks;
        due__Diduenjoy_Answer__c anAnswer1 = new due__Diduenjoy_Answer__c(
            due__Translated_Question__c = System.Label.cel_due_nps_question,
            due__Step__c = 0,
            due__Question_Type__c ='rating',
            due__Score__c = 5,
            due__Diduenjoy_Feedback__c = aFeedback.Id,
            due__Position__c = 0,
            due__Question__c = System.Label.cel_due_nps_question
        );
        answers.add(anAnswer1);
        due__Diduenjoy_Answer__c anAnswer2 = new due__Diduenjoy_Answer__c(
            due__Translated_Question__c = System.Label.cel_due_nps_question,
            due__Step__c = 0,
            due__Question_Type__c ='rating',
            due__Score__c = 5,
            due__Diduenjoy_Feedback__c = aFeedback2.Id,
            due__Position__c = 0,
            due__Question__c = System.Label.cel_due_nps_question
        );
        answers.add(anAnswer2);
        insert answers ;
        Task aTask = new Task(
            cel_Activity_Status__c = 'DONE',
            whatid = anAccount.id,
            cel_diduenjoy_feedback__c = aFeedback.Id,
            cel_customer_task_type__c	='VOC-BG-DUE-RET'
        );
        tasks.add(aTask);
        Task aTask2 = new Task(
            cel_Activity_Status__c = 'DONE',
            whatid = anAccount.id,
            cel_diduenjoy_feedback__c = aFeedback2.Id,
            RecordTypeId= CEL_Constants.TaskClientelingID,
            cel_customer_task_type__c	='VOC-BG-DUE-RET'
        );
        tasks.add(aTask2);
        insert tasks;
        due__Tag__c aTag = new due__Tag__c(
            due__InternalId__c ='00DUETAG',
            due__Kind__c ='action_taken',
            Name ='Call'
        );
		tags.add(aTag);
        due__Tag__c aTag2 = new due__Tag__c(
            due__InternalId__c ='00DUETAG5',
            due__Kind__c ='root_cause',
            Name ='Waiting time'
        );
		tags.add(aTag2);
        insert tags;
        due__Tagging__c aTagging = new due__Tagging__c(
            due__Diduenjoy_Feedback__c = aFeedback.Id,
            due__Feeling__c = 'negative',
            due__Kind__c ='action_taken',
            Name ='Call',
            due__Tag__c =aTag.Id
        );
        taggings.add(aTagging);
        due__Tagging__c aTagging2 = new due__Tagging__c(
            due__Diduenjoy_Feedback__c = aFeedback2.Id,
            due__Feeling__c = 'negative',
            due__Kind__c ='root_cause',
            Name ='Waiting time',
            due__Tag__c =aTag.Id
        );
        taggings.add(aTagging2);
        insert taggings;
        }
    }
    @IsTest
    static void testClodebadGradeTask(){
        Test.startTest();
        List<Task> tasksDone =[Select Id From TASK WHERE cel_Activity_Status__c = 'DONE'];
        due__Diduenjoy_Feedback__c aFeedback = [Select Id FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGASQ.com'] ;
        Task atask = [SELECT ID,cel_Activity_Status__c,cel_action_taken__c from TASK WHERE cel_diduenjoy_feedback__c =: aFeedback.Id AND cel_Activity_Status__c = 'DONE' ] ;
        due__Tagging__c aTagging = [Select id, Name FROM due__Tagging__c WHERE due__Diduenjoy_Feedback__c =: aFeedback.Id];
        due__Diduenjoy_Feedback__c aFeedback2 = [Select Id FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBadGradeRootCause.com'] ;
        Task atask2 = [SELECT ID,cel_Activity_Status__c,cel_root_cause__c from TASK WHERE cel_diduenjoy_feedback__c =: aFeedback2.Id AND cel_root_cause__c !=''] ;
        due__Tagging__c aTagging2 = [Select id, Name FROM due__Tagging__c WHERE due__Diduenjoy_Feedback__c =: aFeedback2.Id];
        Test.stopTest();
        System.assertEquals(2,  tasksDone.size(), '2 tasks DONE must be inserted !!!!');
        System.assertEquals('DONE',  atask.cel_Activity_Status__c, 'Task Activity status must be DONE !!!!');
        System.assertEquals(aTagging.Name,  atask.cel_action_taken__c, ' !!!!');
        System.assertEquals('DONE',  atask2.cel_Activity_Status__c, 'Task Activity status must be DONE !!!!');
        System.assertEquals(aTagging2.Name,  atask2.cel_root_cause__c, 'Task Activity status must be DONE !!!!');
    }
}