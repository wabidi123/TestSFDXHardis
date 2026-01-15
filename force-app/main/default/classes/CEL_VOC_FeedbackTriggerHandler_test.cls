@istest
public class CEL_VOC_FeedbackTriggerHandler_test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            ID caseClaimRtID = CEL_Constants.caseClaimRtID;
            List<Account> accounts = new List<Account>();
            List<Case> cases = new List<Case>();

            Account anAccount1 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123',
                FirstName = 'test111',
                LastName = 'test111',
                cel_segmentation__c = 'FASHC',
                cel_customer_local_type__c = 'True',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false
            );
            accounts.add(anAccount1);
            Account anAccount2 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '124',
                FirstName = 'test222',
                LastName = 'test222',
                cel_segmentation__c = 'FASHC',
                cel_customer_local_type__c = 'True',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false
            );
            accounts.add(anAccount2);
            Account anAccount3 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '125',
                FirstName = 'test333',
                LastName = 'test333',
                cel_segmentation__c = 'FASHC',
                cel_customer_local_type__c = 'True',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false
            );
            accounts.add(anAccount3);

            Account anAccount4 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '126',
                FirstName = 'test444',
                LastName = 'test444',
                cel_segmentation__c = 'FASHC',
                cel_customer_local_type__c = 'True',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false
            );
            accounts.add(anAccount4);
            insert accounts;

            Case aCase1 = new Case(AccountId = anAccount3.Id, RecordTypeID = caseClaimRtID);
            Case aCase2 = new Case(AccountId = anAccount4.Id, RecordTypeID = caseClaimRtID);
            cases.add(aCase1);
            cases.add(aCase2);
            insert cases;

            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            User userTest = new User(
                alias = 'test123',
                email = 'test1234@celine.fr',
                cel_UserCube_ID__c = 'test5',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Meta_Store_Manager__c = true,
                cel_user_employee_status__c = 'ATE',
                cel_CEGID_Retail_User_Code__c = 'USER.ID'
            );

            User userTestCSC = new User(
                alias = 'test1CSC',
                email = 'test1234CSC@celine.fr',
                cel_UserCube_ID__c = 'test7',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                firstname = 'advisorName',
                languagelocalekey = 'fr',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Meta_Store_Manager__c = true,
                cel_user_employee_status__c = 'ATE',
                cel_CEGID_Retail_User_Code__c = 'USERCSC.ID'
            );
            List<User> usrList = new List<User>();
            usrList.add(userTestCSC);
            usrList.add(userTest);
            insert usrList;

            List<cel_VOC_Feedback__c> vocList = new List<cel_VOC_Feedback__c>();
            cel_VOC_Feedback__c vocFeedBack1 = new cel_VOC_Feedback__c();
            vocFeedBack1.cel_answer_date__c = date.today();
            vocFeedBack1.cel_Q1__c = 2;
            vocFeedBack1.cel_Q2_1__c = 4;
            vocFeedBack1.cel_Q2_2__c = 4;
            vocFeedBack1.cel_Q2_3__c = 4;
            vocFeedBack1.cel_Q2_4__c = 4;
            vocFeedBack1.cel_Q2_5__c = 4;
            vocFeedBack1.cel_advisor_name__c = 'advisorName test 1';
            vocFeedBack1.cel_Q2_6__c = 4;
            vocFeedBack1.cel_Q2_7__c = 4;
            vocFeedBack1.cel_Q2_8__c = 4;
            vocFeedBack1.cel_is_local_customer__c = 'Local';
            vocFeedBack1.cel_Q4__c = 'Yes, I agree to be contacted';
            vocFeedBack1.cel_related_customer__c = anAccount1.id;
            vocFeedBack1.RecordTypeId = CEL_Constants.salesVocRecordType;
            vocList.add(vocFeedBack1);

            cel_VOC_Feedback__c vocFeedBack2 = new cel_VOC_Feedback__c();
            vocFeedBack2.cel_answer_date__c = date.today();
            vocFeedBack2.cel_Q1__c = 5;
            vocFeedBack2.cel_Q2_1__c = 4;
            vocFeedBack2.cel_Q2_2__c = 4;
            vocFeedBack2.cel_Q2_3__c = 4;
            vocFeedBack2.cel_advisor_name__c = 'advisorName test 2';
            vocFeedBack2.cel_Q2_4__c = 4;
            vocFeedBack2.cel_Q2_5__c = 4;
            vocFeedBack2.cel_Q2_6__c = 4;
            vocFeedBack2.cel_Q2_7__c = 4;
            vocFeedBack2.cel_Q2_8__c = 4;
            vocFeedBack2.cel_is_local_customer__c = 'Local';
            vocFeedBack2.cel_Q4__c = 'Yes, I agree to be contacted';
            vocFeedBack2.cel_related_customer__c = anAccount2.id;
            vocFeedBack2.cel_sale_associate_login__c = 'USER.ID';
            vocFeedBack2.RecordTypeId = CEL_Constants.salesVocRecordType;
            vocList.add(vocFeedBack2);

            //VOC with customer != null and Q5 < 2 ==> bad grade = true
            cel_VOC_Feedback__c vocFeedBack3 = new cel_VOC_Feedback__c();
            vocFeedBack3.cel_case__c = aCase1.Id;
            vocFeedBack3.cel_advisor_name__c = 'advisorName test 3';
            vocFeedBack3.RecordTypeId = CEL_Constants.cscVocRecordType;
            vocFeedBack3.cel_Q5__c = 1.00;
            vocFeedBack3.cel_customer__c = anAccount3.id;
            vocFeedBack3.cel_answer_date__c = date.today();
            vocFeedBack3.cel_sale_associate_login__c = 'USERCSC.ID';
            vocList.add(vocFeedBack3);

            //VOC with related customer != null and Q5, Q6_2, Q6_3 > 2 ==> bad grade = false
            cel_VOC_Feedback__c vocFeedBack4 = new cel_VOC_Feedback__c();
            vocFeedBack4.cel_case__c = aCase2.Id;
            vocFeedBack4.cel_advisor_name__c = 'advisorName test 4';
            vocFeedBack4.RecordTypeId = CEL_Constants.cscVocRecordType;
            vocFeedBack4.cel_related_customer__c = anAccount4.id;
            vocFeedBack4.cel_Q5__c = 2.50;
            vocFeedBack4.cel_Q6_2__c = 3.00;
            vocFeedBack4.cel_Q6_3__c = 3.00;
            //Added this field to voc (csc) to test new formula
            //Bad Grade still should be false
            vocFeedBack4.cel_Q4__c = 'Yes, I agree to be contacted';
            vocFeedBack4.cel_answer_date__c = date.today();
            vocList.add(vocFeedBack4);

            cel_VOC_Feedback__c vocFeedBackGoodGrade1 = new cel_VOC_Feedback__c();
            vocFeedBackGoodGrade1.cel_answer_date__c = date.today();
            vocFeedBackGoodGrade1.cel_Q1__c = 4;
            vocFeedBackGoodGrade1.cel_Q2_1__c = 4;
            vocFeedBackGoodGrade1.cel_Q2_2__c = 4;
            vocFeedBackGoodGrade1.cel_Q2_3__c = 4;
            vocFeedBackGoodGrade1.cel_Q2_4__c = 4;
            vocFeedBackGoodGrade1.cel_Q2_5__c = 4;
            vocFeedBackGoodGrade1.cel_advisor_name__c = 'advisorName test Good Grade 1';
            vocFeedBackGoodGrade1.cel_Q2_6__c = 4;
            vocFeedBackGoodGrade1.cel_Q2_7__c = 4;
            vocFeedBackGoodGrade1.cel_Q2_8__c = 4;
            vocFeedBackGoodGrade1.cel_is_local_customer__c = 'Local';
            vocFeedBackGoodGrade1.cel_Q4__c = 'Yes, I agree to be contacted';
            vocFeedBackGoodGrade1.cel_related_customer__c = anAccount1.id;
            vocFeedBackGoodGrade1.RecordTypeId = CEL_Constants.salesVocRecordType;
            vocList.add(vocFeedBackGoodGrade1);

            //Should be false
            cel_VOC_Feedback__c vocFeedBackGoodGrade2 = new cel_VOC_Feedback__c();
            vocFeedBackGoodGrade2.cel_answer_date__c = date.today();
            vocFeedBackGoodGrade2.cel_Q1__c = 2;
            vocFeedBackGoodGrade2.cel_Q2_1__c = 4;
            vocFeedBackGoodGrade2.cel_Q2_2__c = 4;
            vocFeedBackGoodGrade2.cel_Q2_3__c = 4;
            vocFeedBackGoodGrade2.cel_Q2_4__c = 4;
            vocFeedBackGoodGrade2.cel_Q2_5__c = 4;
            vocFeedBackGoodGrade2.cel_advisor_name__c = 'advisorName test Good Grade 2';
            vocFeedBackGoodGrade2.cel_Q2_6__c = 4;
            vocFeedBackGoodGrade2.cel_Q2_7__c = 4;
            vocFeedBackGoodGrade2.cel_Q2_8__c = 4;
            vocFeedBackGoodGrade2.cel_is_local_customer__c = 'Local';
            vocFeedBackGoodGrade2.cel_Q4__c = 'Yes, I agree to be contacted';
            vocFeedBackGoodGrade2.cel_related_customer__c = anAccount1.id;
            vocFeedBackGoodGrade2.RecordTypeId = CEL_Constants.salesVocRecordType;
            vocList.add(vocFeedBackGoodGrade2);

            cel_VOC_Feedback__c vocFeedBackGoodGrade3CSC = new cel_VOC_Feedback__c();
            vocFeedBackGoodGrade3CSC.cel_answer_date__c = date.today();
            vocFeedBackGoodGrade3CSC.cel_Q6_6__c = 'ABOVE MY EXPECTATIONS';
            vocFeedBackGoodGrade3CSC.cel_Q2_5__c = 4;
            vocFeedBackGoodGrade3CSC.cel_advisor_name__c = 'advisorName test Good Grade 3 CSC';
            vocFeedBackGoodGrade3CSC.cel_is_local_customer__c = 'Local';
            vocFeedBackGoodGrade3CSC.cel_related_customer__c = anAccount1.id;
            vocFeedBackGoodGrade3CSC.RecordTypeId = CEL_Constants.cscVocRecordType;
            vocFeedBackGoodGrade3CSC.cel_sale_associate_login__c = 'USERCSC.ID';
            vocList.add(vocFeedBackGoodGrade3CSC);

            //Should be false
            cel_VOC_Feedback__c vocFeedBackGoodGrade4CSC = new cel_VOC_Feedback__c();
            vocFeedBackGoodGrade4CSC.cel_answer_date__c = date.today();
            vocFeedBackGoodGrade4CSC.cel_Q6_6__c = 'AS I EXPECTED';
            vocFeedBackGoodGrade4CSC.cel_Q2_5__c = 4;
            vocFeedBackGoodGrade4CSC.cel_advisor_name__c = 'advisorName test Good Grade 4 CSC';
            vocFeedBackGoodGrade4CSC.cel_is_local_customer__c = 'Local';
            vocFeedBackGoodGrade4CSC.cel_related_customer__c = anAccount1.id;
            vocFeedBackGoodGrade4CSC.RecordTypeId = CEL_Constants.cscVocRecordType;
            vocFeedBackGoodGrade4CSC.cel_sale_associate_login__c = 'USERCSC.ID';
            vocList.add(vocFeedBackGoodGrade4CSC);
            insert vocList;
        }
    }

    @isTest
    static void testOnInsert() {
        User aUser = [SELECT Id, Name FROM User WHERE cel_CEGID_Retail_User_Code__c = 'USER.ID' LIMIT 1];

        Account anAccount1 = [
            SELECT id, cel_Last_interaction_Date__c, cel_segmentation__c, cel_last_retail_voc_bad_grade_date__c
            FROM Account
            WHERE firstName = 'test111' AND lastName = 'test111'
            LIMIT 1
        ];
        Account anAccount2 = [
            SELECT id, cel_Last_interaction_Date__c, cel_segmentation__c, cel_last_retail_voc_bad_grade_date__c
            FROM Account
            WHERE firstName = 'test222' AND lastName = 'test222'
            LIMIT 1
        ];
        Account anAccount3 = [
            SELECT id, cel_Last_interaction_Date__c, cel_segmentation__c, cel_last_csc_voc_bad_grade_date__c
            FROM Account
            WHERE firstName = 'test333' AND lastName = 'test333'
            LIMIT 1
        ];
        Account anAccount4 = [
            SELECT id, cel_Last_interaction_Date__c, cel_segmentation__c, cel_last_csc_voc_bad_grade_date__c
            FROM Account
            WHERE firstName = 'test444' AND lastName = 'test444'
            LIMIT 1
        ];
        cel_VOC_Feedback__c vocFeedback1 = [
            SELECT
                id,
                cel_answer_date__c,
                cel_related_customer__c,
                cel_customer__c,
                cel_local_tourist_tracking__c,
                cel_segmentation_tracking__c,
                Owner.Alias,
                cel_bad_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test 1'
            LIMIT 1
        ];

        cel_VOC_Feedback__c vocFeedback2 = [
            SELECT
                id,
                cel_answer_date__c,
                cel_related_customer__c,
                cel_customer__c,
                cel_local_tourist_tracking__c,
                cel_segmentation_tracking__c,
                Owner.Alias,
                cel_bad_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test 2'
            LIMIT 1
        ];

        cel_VOC_Feedback__c vocFeedback3 = [
            SELECT
                id,
                cel_segmentation_tracking__c,
                cel_customer__c,
                cel_related_customer__c,
                OwnerId,
                cel_answer_date__c,
                RecordType.Name,
                cel_bad_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test 3'
            LIMIT 1
        ];

        cel_VOC_Feedback__c vocFeedback4 = [
            SELECT
                id,
                cel_segmentation_tracking__c,
                cel_customer__c,
                cel_related_customer__c,
                OwnerId,
                cel_answer_date__c,
                RecordType.Name,
                cel_bad_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test 4'
            LIMIT 1
        ];

        cel_VOC_Feedback__c vocFeedback5 = [
            SELECT id, cel_good_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test Good Grade 1'
            LIMIT 1
        ];

        cel_VOC_Feedback__c vocFeedback6 = [
            SELECT id, cel_good_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test Good Grade 2'
            LIMIT 1
        ];

        cel_VOC_Feedback__c vocFeedback7 = [
            SELECT id, cel_good_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test Good Grade 3 CSC'
            LIMIT 1
        ];

        cel_VOC_Feedback__c vocFeedback8 = [
            SELECT id, cel_good_grade__c
            FROM cel_VOC_Feedback__c
            WHERE cel_advisor_name__c = 'advisorName test Good Grade 4 CSC'
            LIMIT 1
        ];
        //Test Tracking Fields
        System.assertEquals('Local', vocFeedback1.cel_local_tourist_tracking__c, 'Diffrent Tracking Local/Tourist');
        System.assertEquals('FASHC', vocFeedback1.cel_segmentation_tracking__c, 'Diffrent Tracking Segmentation');
        System.assertNotEquals('test123', vocFeedback1.Owner.Alias, 'Owner shouldn\'t be the test user');
        System.assertEquals('test123', vocFeedback2.Owner.Alias, 'Owner should be the test user');
        //Test CSC trigger logic before Insert
        System.assertEquals(
            anAccount1.cel_segmentation__c,
            vocFeedback1.cel_segmentation_tracking__c,
            'VOC and Account segmentation should be equal !!!'
        );
        System.assertEquals(
            anAccount2.cel_segmentation__c,
            vocFeedback2.cel_segmentation_tracking__c,
            'VOC and Account segmentation should be equal !!!'
        );
        System.assertEquals(
            anAccount3.cel_segmentation__c,
            vocFeedback3.cel_segmentation_tracking__c,
            'VOC and Account segmentation should be equal !!!'
        );
        System.assertEquals(
            anAccount4.cel_segmentation__c,
            vocFeedback4.cel_segmentation_tracking__c,
            'VOC and Account segmentation should be equal !!!'
        );

        System.assertEquals(anAccount1.Id, vocFeedback1.cel_related_customer__c, 'VOC related customer and Account Id should be equal !!!');
        System.assertEquals(anAccount2.Id, vocFeedback2.cel_related_customer__c, 'VOC related customer and Account Id should be equal !!!');
        System.assertEquals(anAccount3.Id, vocFeedback3.cel_customer__c, 'VOC related customer and Account Id should be equal !!!');
        System.assertEquals(aUser.Id, vocFeedback2.OwnerId, 'VOC OwnerId and User Id should be equal !!!');

        //test old formula still works for cel_bad_grade__c for retail
        System.assertEquals(true, vocFeedback1.cel_bad_grade__c, 'bad grade should be true (Retail)!!!');
        //test new formula for cel_bad_grade__c for retail
        System.assertEquals(false, vocFeedback2.cel_bad_grade__c, 'bad grade should be false (Retail)!!!');
        //test new formula for cel_bad_grade__c for csc
        System.assertEquals(true, vocFeedback3.cel_bad_grade__c, 'bad grade should be true (CSC)!!!');
        //test new formula for cel_bad_grade__c for csc
        System.assertEquals(false, vocFeedback4.cel_bad_grade__c, 'bad grade should be false (CSC)!!!');

        //test account bad grade date where bad grade = true and answer date not null (for Retail)
        System.assertEquals(
            vocFeedback1.cel_answer_date__c,
            anAccount1.cel_last_retail_voc_bad_grade_date__c,
            'Both dates should be equals (retail) !!!'
        );
        //test account bad grade date where bad grade = false (for Retail)
        System.assertEquals(null, anAccount2.cel_last_retail_voc_bad_grade_date__c, 'Account good grade date should be null (Retail)!!!');
        //test account bad grade date where bad grade = true and answer date not null (for csc)
        System.assertEquals(vocFeedback3.cel_answer_date__c, anAccount3.cel_last_csc_voc_bad_grade_date__c, 'Both dates should be equals (csc) !!!');
        //test account bad grade date where bad grade = false (for csc)
        System.assertEquals(null, anAccount4.cel_last_csc_voc_bad_grade_date__c, 'Account good grade date should be null (CSC)!!!');

        System.assertEquals(true, vocFeedback5.cel_good_grade__c, 'Good grade should be true (Sales)!!!');
        System.assertEquals(false, vocFeedback6.cel_good_grade__c, 'Good grade should be false (Sales)!!!');
        System.assertEquals(true, vocFeedback7.cel_good_grade__c, 'Good grade should be true (CSC)!!!');
        System.assertEquals(false, vocFeedback8.cel_good_grade__c, 'Good grade should be false (CSC)!!!');
    }
}