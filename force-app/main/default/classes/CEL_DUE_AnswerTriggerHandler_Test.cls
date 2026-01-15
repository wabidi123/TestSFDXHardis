@isTest
public class CEL_DUE_AnswerTriggerHandler_Test {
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
            cel_Code_CGID_of_store__c = 'FR001',
            cel_CEGID_Retail_User_Code__c ='TEST.D'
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
        List<Account> accounts = new List<Account>();
        List<cel_Transaction__c> transactions = new List<cel_Transaction__c>();
        Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1', cel_UserCube_ID__c ='testAns1');
        insert acontact;      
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
        accounts.add(anAccount);
        Account anAccount2 = new Account(
            RecordTypeID = CEL_Constants.peronAccountRtID,
            FirstName = 'Date',
            LastName = 'Greater than feedback date',
            cel_ext_account_id__c = 'DIG0001XBCMM',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            cel_is_eco_guest__c = false,
            cel_customer_local_type__c = 'True',
            cel_segmentation__c = 'VIC',
            cel_main_store__c = aStore.Id,
            cel_last_after_sales_voc_bad_grade_date__c = date.Today().addDays(7),
            cel_last_retail_voc_bad_grade_date__c = date.Today().addDays(7),
            OwnerId = user1.id,
            cel_customer_main_store__c = 'FR001'
        );
        accounts.add(anAccount2);
        insert accounts;
        cel_Transaction__c aTransaction = new cel_Transaction__c(
        cel_AccountId__c = anAccount.id,
        cel_transaction_real_date__c = datetime.now(),
        cel_store__c = aStore.id
        );
        transactions.add(aTransaction);
        cel_Transaction__c aTransaction2 = new cel_Transaction__c(
        cel_AccountId__c = anAccount2.id,
        cel_transaction_real_date__c = datetime.now(),
        cel_store__c = aStore.id
        );
        transactions.add(aTransaction2);
        insert transactions;
        Contact ct = new contact (Firstname = 'Test' , Lastname = 'test', cel_ext_sale_associate_code__c = 'TEST.D');
        insert ct;
        product2 p = new product2 (name = 'test' , cel_type_name__c ='test' , cel_macro_activity__c = 'Perfume');
        insert p;
        cel_Transaction_Line__c tl1 = new cel_Transaction_Line__c(
            Name = 'Test3',
            cel_transaction__c = aTransaction.id,
            cel_net_value_local_tax_inc_eur__c = 9,
            cel_sale_associate__c = ct.id,
            cel_Product2Id__c = p.id
        );
        insert tl1;
        cel_Transaction_Line__c tl2 = new cel_Transaction_Line__c(
            Name = 'Test3',
            cel_transaction__c = aTransaction2.id,
            cel_net_value_local_tax_inc_eur__c = 9,
            cel_sale_associate__c = ct.id,
            cel_Product2Id__c = p.id
        );
        insert tl2;
        Case aCase = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_source__c = aStore.Id,
            AccountId = anAccount.Id,
            Origin = 'CLI',
            OwnerId = user1.Id      
        );
        insert aCase;
        due__Diduenjoy_Feedback__c aFeedback = new due__Diduenjoy_Feedback__c(
            due__Account__c = anAccount.id,
            due__Custom_0__c = String.valueOf(aCase.Id),
            due__CreatedAt__c = Date.today(),
            due__Permalink__c = 'https://www.exampleforBGASQ.com',
            due__Profile__c = 'Admin',
            due__Custom_2__c ='TEST.D',
            due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_AFTER_SALES).cel_due_survey_id__c
        );
        feedbacks.add(aFeedback);
        due__Diduenjoy_Feedback__c aFeedback2 = new due__Diduenjoy_Feedback__c(
            due__Account__c = anAccount.id,
            due__Custom_0__c = String.valueOf(aCase.Id),
            due__CreatedAt__c = Date.today(),
            due__Permalink__c = 'https://www.exampleforGGASQ.com',
            due__Profile__c = 'Admin',
            due__Custom_2__c ='TEST.D',
            due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_AFTER_SALES).cel_due_survey_id__c
        );
        feedbacks.add(aFeedback2);
        due__Diduenjoy_Feedback__c aFeedback3 = new due__Diduenjoy_Feedback__c(
        due__Account__c = anAccount.Id,
        due__Custom_1__c = String.valueOf(aTransaction.Id),
        due__CreatedAt__c = Date.today(),
        due__Permalink__c = 'https://www.exampleforGGRetail.com',
        due__Profile__c = 'Admin',
        due__Custom_2__c ='TEST.D',
        due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_RETAIL).cel_due_survey_id__c
        );
        feedbacks.add(aFeedback3);
        due__Diduenjoy_Feedback__c aFeedback4 = new due__Diduenjoy_Feedback__c(
        due__Account__c = anAccount.Id,
        due__Custom_1__c = String.valueOf(aTransaction.Id),
        due__CreatedAt__c = Date.today(),
        due__Permalink__c = 'https://www.exampleforBGRetail.com',
        due__Profile__c = 'Admin',
        due__Custom_2__c ='TEST.D',
        due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_RETAIL).cel_due_survey_id__c
        );
        feedbacks.add(aFeedback4);
        due__Diduenjoy_Feedback__c aFeedback5 = new due__Diduenjoy_Feedback__c(
        due__Account__c = anAccount2.Id,
        due__Custom_1__c = String.valueOf(aTransaction.Id),
        due__CreatedAt__c = Date.today(),
        due__Permalink__c = 'https://www.exampleDateGreaterthanLastBadGradedate.com',
        due__Profile__c = 'Admin',
        due__Custom_2__c ='TEST.D',
        due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_RETAIL).cel_due_survey_id__c
        );
        feedbacks.add(aFeedback5);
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
            due__Translated_Question__c =System.Label.cel_due_nps_question,
            due__Step__c = 1,
            due__Question_Type__c ='rating',
            due__Score__c = 8,
            due__Diduenjoy_Feedback__c = aFeedback.Id,
            due__Position__c = 1,
            due__Question__c = System.Label.cel_due_nps_question
        );
        answers.add(anAnswer2);
       	due__Diduenjoy_Answer__c anAnswer3 = new due__Diduenjoy_Answer__c(
            due__Translated_Question__c =System.Label.cel_due_nps_question,
            due__Step__c = 0,
            due__Question_Type__c ='rating',
            due__Score__c = 10,
            due__Diduenjoy_Feedback__c = aFeedback2.Id,
            due__Position__c = 0,
            due__Question__c = System.Label.cel_due_nps_question
        );
        answers.add(anAnswer3);
        due__Diduenjoy_Answer__c anAnswer4 = new due__Diduenjoy_Answer__c(
            due__Translated_Question__c =System.Label.cel_due_nps_question,
            due__Step__c = 0,
            due__Question_Type__c ='rating',
            due__Score__c = 10,
            due__Diduenjoy_Feedback__c = aFeedback3.Id,
            due__Position__c = 0,
            due__Question__c = System.Label.cel_due_nps_question
        );
        answers.add(anAnswer4);
        due__Diduenjoy_Answer__c anAnswer5 = new due__Diduenjoy_Answer__c(
            due__Translated_Question__c =System.Label.cel_due_nps_question,
            due__Step__c = 0,
            due__Question_Type__c ='rating',
            due__Score__c = 4,
            due__Diduenjoy_Feedback__c = aFeedback4.Id,
            due__Position__c = 0,
            due__Question__c = System.Label.cel_due_nps_question
        );
        answers.add(anAnswer5);
        due__Diduenjoy_Answer__c anAnswer6 = new due__Diduenjoy_Answer__c(
            due__Translated_Question__c = System.Label.cel_due_nps_question,
            due__Step__c = 0,
            due__Question_Type__c ='rating',
            due__Score__c = 5,
            due__Diduenjoy_Feedback__c = aFeedback5.Id,
            due__Position__c = 0,
            due__Question__c = System.Label.cel_due_nps_question
        );
        answers.add(anAnswer6);
        insert answers ;
      }
    }
    @isTest
    static void testAnswerScoreAndFeedbackNPS(){
        Test.startTest();
        List<due__Diduenjoy_Feedback__c> feedbacks = [SELECT Id FROM due__Diduenjoy_Feedback__c];
        List<due__Diduenjoy_Feedback__c> afterSalesfeedbacks = [SELECT Id FROM due__Diduenjoy_Feedback__c WHERE RecordTypeId =:CEL_Constants.dueAfterSalesRecordTypeId];
        List<due__Diduenjoy_Feedback__c> retailfeedbacks = [SELECT Id FROM due__Diduenjoy_Feedback__c WHERE RecordTypeId =:CEL_Constants.dueRetailRecordTypeId];
        due__Diduenjoy_Feedback__c aBdFeedback1 = [SELECT cel_NPS_score__c, cel_bad_grade__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGASQ.com' LIMIT 1];
        due__Diduenjoy_Feedback__c aBdFeedback2 = [SELECT cel_NPS_score__c, cel_bad_grade__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGRetail.com' LIMIT 1];
        due__Diduenjoy_Answer__c anAnswer1 = [SELECT due__Score__c FROM due__Diduenjoy_Answer__c  WHERE due__Step__c = 0 AND due__Diduenjoy_Feedback__c =: aBdFeedback1.id ];
        due__Diduenjoy_Answer__c anAnswer2 = [SELECT due__Score__c FROM due__Diduenjoy_Answer__c  WHERE due__Step__c = 0 AND due__Diduenjoy_Feedback__c =: aBdFeedback2.id ];
        Test.stopTest();
        System.assertEquals(5, feedbacks.size(), '4 feedbacks must be inserted!!');
        System.assertEquals(2, afterSalesfeedbacks.size(), '2 feedbacks with DUE After sales RecordTypeID must be inserted!!');
        System.assertEquals(3, retailfeedbacks.size(), '2 feedbacks with DUE Retail RecordTypeID must be inserted!!');
        System.assertEquals(anAnswer1.due__Score__c, aBdFeedback1.cel_NPS_score__c, 'Both answer score and NPS score must be equal for AF feedback!!');
        System.assertEquals(anAnswer2.due__Score__c, aBdFeedback2.cel_NPS_score__c, 'Both answer score and NPS score must be equal for Retail feedback!!');
    }
    @isTest
    static void testBadGradeCheckbox(){
        Test.startTest();
        List<due__Diduenjoy_Feedback__c> badGradefeedbacks = [SELECT Id,RecordTypeId,cel_bad_grade__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c IN ('https://www.exampleforBGASQ.com','https://www.exampleforBGRetail.com')];
		List<due__Diduenjoy_Feedback__c> goodGradefeedbacks = [SELECT Id,RecordTypeId,cel_bad_grade__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c IN ('https://www.exampleforGGASQ.com','https://www.exampleforGGRetail.com')];
        Test.stopTest();
        System.assertEquals(2, badGradefeedbacks.size(), '2 bad grade feedbacks must be inserted !!');
        System.assertEquals(2, goodGradefeedbacks.size(), '2 good grade feedbacks must be inserted !!');
        for(due__Diduenjoy_Feedback__c aFeedback : badGradefeedbacks){
            if(aFeedback.RecordTypeId == CEL_Constants.dueAfterSalesRecordTypeId){
                System.assertEquals(true, aFeedback.cel_bad_grade__c, 'Bad grade checkbox must be checked for DUE after sales feedback !!');
            } else{
                System.assertEquals(true, aFeedback.cel_bad_grade__c, 'Bad grade checkbox must be checked for DUE Retail sales feedback !!');
            }
        }
        for(due__Diduenjoy_Feedback__c aFeedback : goodGradefeedbacks){
            if(aFeedback.RecordTypeId == CEL_Constants.dueAfterSalesRecordTypeId){
                System.assertEquals(false, aFeedback.cel_bad_grade__c, 'Bad grade checkbox must be unchecked for DUE after sales feedback !!');
            } else{
                System.assertEquals(false, aFeedback.cel_bad_grade__c, 'Bad grade checkbox must be unchecked for DUE Retail sales feedback !!');
            }
        }
    }
    @isTest
    static void testAccountLastBadGradeDate(){
        Test.startTest();
        Account anAccount = [SELECT id, cel_last_after_sales_voc_bad_grade_date__c,cel_last_retail_voc_bad_grade_date__c,cel_ext_account_id__c FROM Account WHERE cel_ext_account_id__c ='DIG0001XBCS' ];
        Account failedAcc = [SELECT id, cel_last_after_sales_voc_bad_grade_date__c,cel_last_retail_voc_bad_grade_date__c,cel_ext_account_id__c FROM Account WHERE cel_ext_account_id__c ='DIG0001XBCMM' ];
        Test.stopTest();
        System.assertEquals(Date.today(), anAccount.cel_last_after_sales_voc_bad_grade_date__c, 'Last after sales VOC bad grade date must be updated !!');
        System.assertEquals(Date.today(), anAccount.cel_last_retail_voc_bad_grade_date__c, 'Last retail VOC bad grade date must be updated !!');
        System.assertEquals(Date.today().addDays(7), failedAcc.cel_last_after_sales_voc_bad_grade_date__c, 'Last after sales VOC bad grade should not updated !!');
    }
    @isTest
    static void testDUETaskVOCBadGradeASQCreation(){
        Test.startTest();
        due__Diduenjoy_Feedback__c aFeedback = [SELECT id, cel_NPS_score__c, cel_bad_grade__c,due__Account__r.cel_customer_main_store__c,due__Case__r.CreatedById FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGASQ.com' LIMIT 1];
        Task firstTask = [SELECT cel_Customer_Task_Type__c,cel_diduenjoy_feedback__c,OwnerId,WhoId FROM TASK WHERE cel_diduenjoy_feedback__c =: aFeedback.id LIMIT 1];
		Case c = [SELECT Id, AccountId,CreatedById FROM CASE WHERE Origin = 'CLI' ];
        User myUser = [SELECT Id,cel_Entry_Date__c FROM User WHERE cel_UserCube_ID__c = 'testAns1'] ;
        Set<Id> usersID = new Set<Id>();
        usersID.add(myUser.Id);
        Map<String, Contact> mapContacts = CEL_UserMgr.getMapContact(usersID);
        Test.stopTest();
        System.assertEquals(CEL_ReassignedSATriggerHandler.getSM(aFeedback.due__Account__r.cel_customer_main_store__c).Id, firstTask.OwnerId, 'The task owner ID and the SM ID must be equal !!');
        System.assertEquals(CEL_UserMgr.getContactFromUser(mapContacts, aFeedback.due__Case__r.CreatedById).Id, firstTask.WhoId, 'The task Who ID and the SA ID must be equal !!');
    }
    @isTest
    static void testDUETaskVOCGoodGradeASQCreation(){
        Test.startTest();
        due__Diduenjoy_Feedback__c aFeedback = [SELECT id, RecordTypeId, cel_NPS_score__c, due__Permalink__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforGGASQ.com' LIMIT 1];
        Task firstTask = [SELECT cel_Customer_Task_Type__c,cel_diduenjoy_feedback__c FROM TASK WHERE cel_diduenjoy_feedback__c =: aFeedback.id LIMIT 1];
        Test.stopTest();
        System.assertEquals('VOC-GG-DUE-ASQ', firstTask.cel_Customer_Task_Type__c, 'VOC Good Grade DUE Task must be created !!');
    }
    @isTest
    static void testDUETaskVOCGoodGradeRetailCreation(){
        Test.startTest();
        due__Diduenjoy_Feedback__c aFeedback = [SELECT id, RecordTypeId, cel_NPS_score__c, due__Permalink__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforGGRetail.com' LIMIT 1];
        Task firstTask = [SELECT cel_Customer_Task_Type__c,cel_diduenjoy_feedback__c FROM TASK WHERE cel_diduenjoy_feedback__c =: aFeedback.id LIMIT 1];
        Test.stopTest();
        System.assertEquals('VOC-GG-DUE-RET', firstTask.cel_Customer_Task_Type__c, 'VOC Good Grade DUE Task retail must be created !!');
    }
    @isTest
    static void testDUETaskVOCBadGradeRetailCreation(){
        Test.startTest();
        due__Diduenjoy_Feedback__c aFeedback = [SELECT id, RecordTypeId, cel_NPS_score__c, due__Permalink__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGRetail.com' LIMIT 1];
        Task firstTask = [SELECT cel_Customer_Task_Type__c,cel_diduenjoy_feedback__c FROM TASK WHERE cel_diduenjoy_feedback__c =: aFeedback.id LIMIT 1];
        Test.stopTest();
        System.assertEquals('VOC-BG-DUE-RET', firstTask.cel_Customer_Task_Type__c, 'VOC Bad Grade DUE Task retail must be created !!');
    }
}