@isTest
public class CEL_AfterSaleEmailRequestHelper_TEST {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        owner.cel_CEGID_Retail_User_Code__c = 'CEGID01';
        update owner;
        System.runAs(owner) {
            Test.startTest();
            List<User> users = new List<User>();
            List<Case> cases = new List<Case>();
            List<Contact> contacts = new List<Contact>();
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            User u1 = new User(
                alias = 'test1',
                email = 'testmail1@celine.fr',
                cel_UserCube_ID__c = 'CUBE02',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'ENG',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                cel_CEGID_Retail_User_Code__c = 'CEGID02',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                CurrencyIsoCode = 'MOP'
            );
            User u2 = new User(
                alias = 'test3',
                email = 'testmail3@celine.fr',
                cel_UserCube_ID__c = 'CUBE03',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'ENG',
                cel_CEGID_Retail_User_Code__c = 'CEGID03',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                CurrencyIsoCode = 'MOP'
            );
            users.add(u1);
            users.add(u2);
            insert users;
            Account aStore = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'store test', cel_store_status__c = 'Open', cel_c_care_email_active__c=true , cel_addr_1_country__c = 'FRA' , cel_nationality__c ='FRA');
            insert aStore;
            Contact aContact = new Contact(FirstName = 'ContactA', LastName = 'Fortest', cel_ext_sale_associate_code__c = 'CEGID01');
            Contact bContact = new Contact(FirstName = 'ContactB', LastName = 'Fortest', cel_UserCube_ID__c = 'CUBE02');
            contacts.add(aContact);
            contacts.add(bContact);
            insert contacts;
            Case caseA = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_pricing_proposal_P1_local__c = 1,
                cel_advisor_name__c = 'case to test template A',
                cel_ccare_claim_source__c = aStore.id,
                cel_communication_language__c='EN'
            );
            System.runAs(u1) {
                Case caseE = new Case(
                    recordtypeid = CEL_Constants.caseCCareID,
                    cel_ccare_pricing_proposal_P1_local__c = 0,
                    cel_advisor_name__c = 'case to test template E'
                );
                insert caseE;
            }
            System.runAs(u2) {
                Case caseC = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_advisor_name__c = 'case to test template C');
                insert caseC;
            }
            Case aCase = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_pricing_proposal_P1_local__c = 1,
                cel_advisor_name__c = 'case to test template A ERROR'
            );
            Case casestk = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_pricing_proposal_P1_local__c = 1, Origin = 'STK');
            Case acaseother = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_pricing_proposal_P1_local__c = 0,
                Origin = 'CLI',
                cel_advisor_name__c = 'D_TEMPLATE_QUOTATION_VALIDATION'
            );
            Case aCasecsc = new Case(recordtypeid = CEL_Constants.caseCSCId, cel_ccare_pricing_proposal_P1_local__c = 1);
            Case caseswithaccount = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_pricing_proposal_P1_local__c = 1, cel_advisor_name__c = 'case to test template D', AccountId = aStore.id);

            cases.add(caseA);
            cases.add(aCase);
            cases.add(casestk);
            cases.add(acaseother);
            cases.add(aCasecsc);
            cases.add(caseswithaccount);
            insert cases;
            Test.stopTest();
        }
    }

    @isTest
    static void testInsert() {
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_OK'));
        Test.startTest();
        Case caseA = [SELECT Id, cel_ccare_claim_source__c,cel_communication_language__c FROM Case WHERE cel_advisor_name__c = 'case to test template A' LIMIT 1];
        Case caseE = [SELECT Id FROM Case WHERE cel_advisor_name__c = 'case to test template E' LIMIT 1];
        Case caseC = [SELECT Id FROM Case WHERE cel_advisor_name__c = 'case to test template C' LIMIT 1];
        Case caseD = [SELECT Id FROM Case WHERE cel_advisor_name__c = 'D_TEMPLATE_QUOTATION_VALIDATION' LIMIT 1];
        Case caseAccount = [SELECT Id , AccountId , Account.cel_prefered_communication_language__c FROM Case WHERE cel_advisor_name__c = 'case to test template D' LIMIT 1];
        Account anAccount=[select id,cel_c_care_email_active__c from Account  where name = 'store test' LIMIT 1];
        List<cel_email_tracking__c> emailTracks = [
            SELECT Id, cel_error_description__c, cel_case_id__c, cel_external_id__c, cel_template__c, cel_status__c, cel_retry_number__c
            FROM cel_email_tracking__c
        ];
        System.assertequals(6, emailTracks.size(), '5 email tracking should be created only for origin other than Stock !!!');
        CEL_AfterSaleEmailRequestHelper.updateEmailTrackStatus(emailTracks);
        Test.stopTest();

        cel_email_tracking__c emailTrackA = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseA.Id
        ];
        cel_email_tracking__c emailTrackE = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseE.Id
        ];
        cel_email_tracking__c emailTrackC = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseC.Id
        ];
        cel_email_tracking__c emailTrackD = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseAccount.Id
        ];
        System.assertequals('IN PROGRESS', emailTrackA.cel_status__c, 'Status for email tracking A should be IN PROGRESS !!!');
        System.assertequals('IN PROGRESS', emailTrackE.cel_status__c, 'Status for email tracking E should be IN PROGRESS !!!');
        System.assertequals('IN PROGRESS', emailTrackC.cel_status__c, 'Status for email tracking C should be IN PROGRESS !!!');
        System.assertequals('A_TEMPLATE_ESTIMATED_PRICE', emailTrackA.cel_template__c, 'template name for email tracking A should be equal !!!');
        System.assertequals('E_TEMPLATE_COMPLIMENTARY', emailTrackE.cel_template__c, 'template name for email tracking E should be equal !!!');
        System.assertequals('C_TEMPLATE_ON_QUOTATION', emailTrackC.cel_template__c, 'template name for email tracking C should be equal !!!');

        System.assertequals(
            String.join(new List<String>{ (String) caseA.Id, 'A_TEMPLATE_ESTIMATED_PRICE' }, '_'),
            emailTrackA.cel_external_id__c,
            'External Id should be equal to caseAId_TEMPLATE_A !!!'
        );
        System.assertequals(
            String.join(new List<String>{ (String) caseE.Id, 'E_TEMPLATE_COMPLIMENTARY' }, '_'),
            emailTrackE.cel_external_id__c,
            'External Id should be equal to caseEId_TEMPLATE_E !!!'
        );
        System.assertequals(
            String.join(new List<String>{ (String) caseC.Id, 'C_TEMPLATE_ON_QUOTATION' }, '_'),
            emailTrackC.cel_external_id__c,
            'External Id should be equal to caseCId_TEMPLATE_C !!!'
        );

        CEL_AfterSaleEmailRequestHelper.createEmailTracking(
            new Map<Id, String>{
                caseA.id => 'A_TEMPLATE_ESTIMATED_PRICE',
                caseE.id => 'E_TEMPLATE_COMPLIMENTARY',
                caseC.id => 'C_TEMPLATE_ON_QUOTATION',
                caseD.id => 'D_TEMPLATE_QUOTATION_VALIDATION',
                caseAccount.id => 'A_TEMPLATE_ESTIMATED_PRICE'
            }
        );
        list<cel_email_tracking__c> emailTrackdouble = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c, cel_store__c, cel_contact__c,cel_is_client_cc__c,cel_communication_language__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseA.Id
        ];
        list<cel_email_tracking__c> emailsTrack = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c, cel_store__c, cel_contact__c,cel_communication_language__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseE.Id
        ];
        list<cel_email_tracking__c> emailswithoutcontact = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c, cel_store__c, cel_contact__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseC.Id
        ];
        list<cel_email_tracking__c> emailswithAccount= [
            SELECT Id,cel_account__c,cel_communication_language__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseAccount.Id
        ];
        
        System.assertequals(1, emailTrackdouble.size(), 'only 1 email should be created!');
        System.assertequals(anAccount.cel_c_care_email_active__c,emailTrackdouble.get(0).cel_is_client_cc__c, 'Both fields should be equals');
        System.assertequals(null,emailTrackdouble.get(0).cel_communication_language__c, 'communication language should be empty');
        System.assertequals(null,emailsTrack.get(0).cel_communication_language__c, 'communication language should be empty');
        System.assertequals(caseAccount.AccountId,emailswithAccount.get(0).cel_account__c, 'Account should not be empty');
        System.assertequals(caseAccount.Account.cel_prefered_communication_language__c,emailswithAccount.get(0).cel_communication_language__c, 'Contact should be empty');

    }

    @isTest
    static void testSecondAssessmentCreation() {
        Test.startTest();
        Case caseA = [SELECT Id FROM Case WHERE cel_advisor_name__c = 'case to test template A' LIMIT 1];
        caseA.cel_ccare_second_ASQ_Passage__c = true;
        update caseA;

        CEL_AfterSaleEmailRequestHelper.createEmailTracking(new Map<Id, String>{ caseA.id => 'A_TEMPLATE_ESTIMATED_PRICE' });
        list<cel_email_tracking__c> emailTrackASS = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :caseA.Id
            ORDER BY createddate DESC
        ];
        Test.stopTest();

        System.assertequals(
            String.join(new List<String>{ (String) caseA.Id, 'A_TEMPLATE_ESTIMATED_PRICE', 'SECOND_ASSESSMENT' }, '_'),
            emailTrackASS.get(0).cel_external_id__c,
            'External Id should be equal to caseAId_TEMPLATE_A second assessment!!!'
        );
    }

    @isTest
    static void testKOResponse() {
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_KO', 400));
        Test.startTest();
        Case aCase = [SELECT Id FROM Case WHERE cel_advisor_name__c = 'case to test template A ERROR' LIMIT 1];

        List<cel_email_tracking__c> emailTracks = [
            SELECT Id, cel_error_description__c, cel_case_id__c, cel_external_id__c, cel_template__c, cel_status__c, cel_retry_number__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :aCase.Id
        ];
        System.assertequals(1, emailTracks.size(), '1 email tracking should be created !!!');

        CEL_AfterSaleEmailRequestHelper.updateEmailTrackStatus(emailTracks);

        emailTracks = [
            SELECT Id, cel_error_description__c, cel_case_id__c, cel_external_id__c, cel_template__c, cel_status__c, cel_retry_number__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :aCase.Id
        ];
        System.assertequals(1, emailTracks.size(), '1 email tracking should be created !!!');
        System.assertequals('ERROR', emailTracks.get(0).cel_status__c, 'cel_email_tracking__c.cel_status__c should be equals ERROR');
        // Test retry : 1st increment retry from first callout on ERROR
        System.assertequals(1, emailTracks.get(0).cel_retry_number__c, 'Retry number should be equal to 1 !!!');

        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_OK'));
        Database.executeBatch(new CEL_Batch_RetryEmailTrackingCallout());
        Test.stopTest();

        cel_email_tracking__c emailTrack = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c, cel_retry_number__c
            FROM cel_email_tracking__c
            WHERE cel_case_id__c = :aCase.Id
        ];
        System.assertequals('IN PROGRESS', emailTrack.cel_status__c, 'cel_email_tracking__c.cel_status__c should be equals IN PROGRESS');
    }

    @isTest
    static void testAfterASQCalculation() {
        Test.startTest();
        List<Case> cases = new List<Case>();
        List<cel_ccare_quotation_status_client__c> clientQuotations = new List<cel_ccare_quotation_status_client__c>();
        Case aCaseAsq = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            origin = 'CLI',
            cel_ccare_quotation_claim__c = true,
            cel_advisor_name__c = 'case to test template F'
        );
        Case bCaseAsq = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            origin = 'CLI',
            cel_ccare_quotation_claim__c = true,
            cel_advisor_name__c = 'case to test template B',
            cel_ccare_request_type__c = 'RPR'
        );
        cases.add(aCaseAsq);
        cases.add(bCaseAsq);
        insert cases;
        cel_ccare_quotation_status_client__c aClientQuotation = new cel_ccare_quotation_status_client__c(
            cel_claim_ID__c = aCaseAsq.id,
            cel_quotation_client_status__c = 'PAL'
        );
        cel_ccare_quotation_status_client__c bClientQuotation = new cel_ccare_quotation_status_client__c(
            cel_claim_ID__c = bCaseAsq.id,
            cel_quotation_client_status__c = 'PAL'
        );
        clientQuotations.add(aClientQuotation);
        clientQuotations.add(bClientQuotation);
        insert clientQuotations;
        aClientQuotation.cel_quotation_client_status__c = 'RFD';
        update aClientQuotation;
        bClientQuotation.cel_quotation_client_status__c = 'ARD';
        update bClientQuotation;
        List<cel_email_tracking__c> emailTracks = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_is_after_asq__c
            FROM cel_email_tracking__c where cel_case_id__r.cel_ccare_quotation_claim__c =true
        ];

        cel_email_tracking__c emailTrackF = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_is_after_asq__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'F_TEMPLATE_REFUSED_QUOTATION'
        ];
        cel_email_tracking__c emailTrackB = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_is_after_asq__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'B_TEMPLATE_PRICE_CONFIRMATION'
        ];
        Test.stopTest();
        System.assertequals(4, emailTracks.size(), '4 email tracking should be created For Template B & F!!!');
        System.assertequals(true, emailTrackF.cel_is_after_asq__c, 'After asq should be set to true');
        System.assertequals(true, emailTrackB.cel_is_after_asq__c, 'After asq should be set to true');
    }
}