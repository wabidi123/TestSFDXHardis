@isTest
public class CEL_DUE_FeedbackTriggerHandler_TEST {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;
    static ID storeRtID = CEL_Constants.storeRtID;
    static ID DUERetailRtID = CEL_Constants.dueRetailRecordTypeId;
    static ID DUEAfterSalesRtID = CEL_Constants.dueAfterSalesRecordTypeId;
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
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = user1.Id, PermissionSetId = byPassPset.Id);
        insert permissionSetAssignment;
        System.runAs(user1) {
            List<due__Diduenjoy_Feedback__c> feedbacks = new List<due__Diduenjoy_Feedback__c>();
            List<Account> accounts = new List<Account>();
            Account aStore = new Account(
                name = 'storeEUR',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                recordtypeid = storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_store_code_Y2__c = 'A25'
            );
            insert aStore;
            Account anAccount = new Account(
                FirstName = 'test',
                LastName = 'eur',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_nationality__c = 'FRA',
                cel_addr_1_country__c = 'FRA',
                cel_main_store__c = aStore.Id,
                OwnerId = user1.id,
                cel_customer_main_store__c = 'FR001'
            );
            accounts.add(anAccount);
            Account anAccount2 = new Account(
                FirstName = 'test',
                LastName = 'ClosingTask',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_customer_local_type__c = 'True',
                cel_main_store__c = aStore.Id,
                cel_customer_main_store__c = 'FR001',
                cel_Last_interaction_Date__c = Date.today().addDays(-2),
                cel_segmentation__c = 'VIC',
                OwnerId = user1.id
            );
            accounts.add(anAccount2);
            insert accounts;
            cel_Transaction__c aTransaction = new cel_Transaction__c(
                cel_AccountId__c = anAccount.id,
                cel_transaction_real_date__c = datetime.now(),
                cel_store__c = aStore.id
            );
            insert aTransaction;
            Case aCase = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_claim_source__c = aStore.Id,
                AccountId = anAccount.Id,
                Origin = 'CLI',
                OwnerId = user1.id
            );
            insert aCase;
            due__Diduenjoy_Feedback__c aDue = new due__Diduenjoy_Feedback__c(
                due__Account__c = anAccount.Id,
                due__Custom_1__c = String.valueOf(aTransaction.Id),
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.example.com',
                due__Profile__c = 'Admin',
                due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_RETAIL).cel_due_survey_id__c
            );
            feedbacks.add(aDue);
            due__Diduenjoy_Feedback__c aDueForCase = new due__Diduenjoy_Feedback__c(
                due__Custom_4__c = anAccount.Id,
                due__Case__c = aCase.Id,
                due__Custom_0__c = String.valueOf(aCase.Id),
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.exampleforCase.com',
                due__Profile__c = 'Admin',
                due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_AFTER_SALES).cel_due_survey_id__c
            );
            feedbacks.add(aDueForCase);
            due__Diduenjoy_Feedback__c aDueToClose = new due__Diduenjoy_Feedback__c(
                due__Account__c = anAccount2.Id,
                due__Custom_0__c = String.valueOf(aCase.Id),
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.exampleToClose.com',
                due__Profile__c = 'Admin',
                due__Solved__c = false,
                due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_AFTER_SALES).cel_due_survey_id__c
            );
            feedbacks.add(aDueToClose);
            insert feedbacks;
            due__Diduenjoy_Answer__c anAnswer = new due__Diduenjoy_Answer__c(
                due__Translated_Question__c = System.Label.cel_due_nps_question,
                due__Step__c = 0,
                due__Question_Type__c = 'rating',
                due__Score__c = 10,
                due__Diduenjoy_Feedback__c = aDueToClose.Id,
                due__Position__c = 0,
                due__Question__c = System.Label.cel_due_nps_question
            );
            insert anAnswer;
        }
    }

    @isTest
    static void testTransactionID() {
        Account anAccount = [SELECT Id FROM Account WHERE FirstName = 'test' AND LastName = 'eur' LIMIT 1];
        due__Diduenjoy_Feedback__c aDue = [
            SELECT Id, cel_transaction_id__c, RecordTypeID, cel_sub_type__c
            FROM due__Diduenjoy_Feedback__c
            WHERE due__Account__c = :anAccount.Id
            LIMIT 1
        ];
        cel_Transaction__c aTransaction = [SELECT Id FROM cel_Transaction__c WHERE cel_AccountId__c = :anAccount.Id LIMIT 1];
        System.assertequals(aTransaction.Id, aDue.cel_transaction_id__c, 'Both ids (transaction and feedback transaction id) should be equals !!!');
        System.assertequals(DUERetailRtID, aDue.RecordTypeID, 'Retail RT should be assigned to Transaction !!!');
        System.assertequals('cel_retail_survey', aDue.cel_sub_type__c, 'Sub type should be retail !!!');

    }
    @isTest
    static void testCaseID() {
        Account anAccount = [SELECT Id FROM Account WHERE FirstName = 'test' AND LastName = 'eur' LIMIT 1];
        due__Diduenjoy_Feedback__c aDueForCase = [
            SELECT Id, due__Case__c, RecordTypeID, cel_sub_type__c,due__Account__c
            FROM due__Diduenjoy_Feedback__c
            WHERE due__Permalink__c = 'https://www.exampleforCase.com'
            LIMIT 1
        ];
        Case aCase = [SELECT Id FROM Case WHERE AccountId = :anAccount.Id LIMIT 1];
        System.assertequals(aCase.Id, aDueForCase.due__Case__c, 'Both ids (case and feedback transaction id) should be equals !!!');
        System.assertequals(DUEAfterSalesRtID, aDueForCase.RecordTypeID, 'After RT should be assigned to case !!!');
        System.assertequals('cel_after_sale_survey', aDueForCase.cel_sub_type__c, 'Sub type should be after sales !!!');
        System.assertequals(anAccount.Id, aDueForCase.due__Account__c, 'Both ids account id and the id of account in feedback  should be equals !!!');


    }
    @isTest
    static void testAfterUpdate() {
        User aUser = [SELECT id FROM User WHERE email = 'test1@celine.fr' AND cel_UserCube_ID__c = 'testAns1' LIMIT 1];
        System.runAs(aUser) {
            Test.startTest();
            due__Diduenjoy_Feedback__c aFeedback = [
                SELECT id, RecordTypeId, cel_NPS_score__c, due__Permalink__c, due__Account__c, CreatedDate
                FROM due__Diduenjoy_Feedback__c
                WHERE due__Permalink__c = 'https://www.exampleToClose.com'
                LIMIT 1
            ];
            aFeedback.due__Solved__c = true;
            update aFeedback;
            Test.stopTest();
            Task taskDone = [
                SELECT cel_Activity_Status__c, cel_diduenjoy_feedback__c
                FROM TASK
                WHERE cel_diduenjoy_feedback__c = :aFeedback.id
                LIMIT 1
            ];
            System.assertEquals('DONE', taskDone.cel_Activity_Status__c, 'Task for good grade must be DONE !!!');
        }
    }
	@isTest
    static void prospectRemotePurchaseSubTypeTest(){
        User aUser = [SELECT id FROM User WHERE email = 'test1@celine.fr' AND cel_UserCube_ID__c = 'testAns1' LIMIT 1];
        System.runAs(aUser) {
            Test.startTest();
            due__Diduenjoy_Feedback__c aDueProspect = new due__Diduenjoy_Feedback__c(
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.exampleToProspect.com',
                due__Profile__c = 'Admin',
                due__Solved__c = false,
                due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_PROSPECT).cel_due_survey_id__c
            );
            insert aDueProspect;
            due__Diduenjoy_Feedback__c aDueRemotePurchase = new due__Diduenjoy_Feedback__c(
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.exampleToRemotePurchase.com',
                due__Profile__c = 'Admin',
                due__Solved__c = false,
                due__SurveyId__c = surveysID.get(CEL_Constants.TEMPLATE_DUE_REMOTE_PURCHASE).cel_due_survey_id__c
            );
            insert aDueRemotePurchase;
            Test.stopTest();
            due__Diduenjoy_Feedback__c prospectDueTest = [SELECT id, RecordTypeId, cel_sub_type__c FROM due__Diduenjoy_Feedback__c where due__Permalink__c = 'https://www.exampleToProspect.com' LIMIT 1];
            due__Diduenjoy_Feedback__c purchaseDueTest = [SELECT id, RecordTypeId, cel_sub_type__c FROM due__Diduenjoy_Feedback__c where due__Permalink__c = 'https://www.exampleToRemotePurchase.com' LIMIT 1];
            //System.assertequals(DUERetailRtID, prospectDueTest.RecordTypeID, 'Retail RT should be assigned to recordtype !!!');
            //System.assertequals(DUERetailRtID, purchaseDueTest.RecordTypeID, 'Retail RT should be assigned to recordtype !!!');
            System.assertequals('cel_prospect_survey', prospectDueTest.cel_sub_type__c, 'Sub type should be after sales !!!');
            System.assertequals('cel_remote_purchase_survey', purchaseDueTest.cel_sub_type__c, 'Sub type should be after sales !!!');
        }
    }
}