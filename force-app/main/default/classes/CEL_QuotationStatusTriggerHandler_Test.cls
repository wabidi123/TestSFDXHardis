@isTest
public class CEL_QuotationStatusTriggerHandler_Test {
    @isTest
    public static void setup() {
        Test.startTest();
        Profile storeManager = [SELECT Id, Name FROM Profile WHERE Name = 'store Manager' LIMIT 1];
        User u = new User(
            Alias = 'test',
            Email = 'testtask@celine.fr',
            cel_UserCube_ID__c = 'testtask',
            EmailEncodingKey = 'UTF-8',
            LastName = 'testclosedtask',
            LanguageLocaleKey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST',
            LocaleSidKey = 'fr_FR_EURO',
            ProfileId = storeManager.Id,
            Country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            TimeZoneSidKey = 'Europe/Paris',
            Username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            cel_c_care_retail_stores__c = 'PTW01',
            cel_C_CARE_role__c = 'ASQM'
        );
        insert u;

        Account aStore = new Account(Name = 'Test Store', cel_store_code_Y2__c = 'PTW01');
        insert aStore;

        Case approuved1 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'RPR',
            Description = 'approuved'
        );
        Case approuved2 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'CNE',
            cel_ccare_local_destruction__c = true,
            Description = 'approuved'
        );
        Case approuved3 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'CNE',
            cel_ccare_local_destruction__c = false,
            Description = 'approuved',
            OwnerId = u.Id
        );
        Case approuved4 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'SPS',
            cel_ccare_spare_part_origin__c = 'GBL',
            Description = 'approuved',
            OwnerId = u.Id
        );
        Case approuved5 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'SPS',
            cel_ccare_spare_part_origin__c = 'LCL',
            Description = 'approuved',
            OwnerId = u.Id,
            cel_ccare_claim_source__c = aStore.Id
        );
        Case refused1 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'RPR',
            Origin = 'STK',
            Description = 'refused'
        );
        Case refused2 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'RPR',
            cel_ccare_refusal_reason__c = 'PIN',
            Description = 'refused',
            OwnerId = u.Id
        );
        Case refused3 = new Case(
            RecordTypeId = CEL_Constants.caseCCareID,
            cel_ccare_request_type__c = 'RPR',
            Origin = 'CLI',
            Description = 'refused'
        );

        List<Case> cases = new List<Case>{
            approuved1,
            approuved2,
            approuved3,
            approuved4,
            approuved5,
            refused1,
            refused2,
            refused3
        };
        insert cases;

        cel_ccare_quotation_status_client__c qs = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = approuved1.Id
        );
        cel_ccare_quotation_status_client__c qs1 = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = approuved2.Id
        );
        cel_ccare_quotation_status_client__c qs2 = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = approuved3.Id
        );
        cel_ccare_quotation_status_client__c qs3 = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = approuved4.Id
        );
        cel_ccare_quotation_status_client__c qs4 = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = approuved5.Id
        );
        cel_ccare_quotation_status_client__c qsR = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = refused1.Id
        );
        cel_ccare_quotation_status_client__c qsR2 = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = refused2.Id
        );
        cel_ccare_quotation_status_client__c qsR3 = new cel_ccare_quotation_status_client__c(
            cel_quotation_client_status__c = 'PAL',
            cel_claim_ID__c = refused3.Id
        );

        List<cel_ccare_quotation_status_client__c> quotations = new List<cel_ccare_quotation_status_client__c>{
            qs,
            qs1,
            qs2,
            qs3,
            qs4,
            qsR,
            qsR2,
            qsR3
        };
        insert quotations;

        qs.cel_quotation_client_status__c = 'ARD';
        qs1.cel_quotation_client_status__c = 'ARD';
        qs2.cel_quotation_client_status__c = 'ARD';
        qs3.cel_quotation_client_status__c = 'ARD';
        qs4.cel_quotation_client_status__c = 'ARD';
        qsR.cel_quotation_client_status__c = 'RFD';
        qsR2.cel_quotation_client_status__c = 'RFD';
        qsR3.cel_quotation_client_status__c = 'RFD';
        update quotations;

        cases = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_request_type__c,
                cel_ccare_local_destruction__c,
                cel_ccare_spare_part_origin__c,
                OwnerId,
                Origin,
                cel_ccare_refusal_reason__c,
                Description,
                (SELECT Id, cel_Activity_Status__c, cel_claim_status__c FROM Tasks ORDER BY LastModifiedDate ASC)
            FROM Case
            LIMIT 100
        ];

        Map<String, Map<String, Task>> caseTaskMap = new Map<String, Map<String, Task>>();
        Id caseOwnerId = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'ASQ_SP_BAGS'].Id;

        for (Case claim : cases) {
            Map<String, Task> claimTasks = new Map<String, Task>();
            for (Task task : claim.Tasks) {
                claimTasks.put(task.cel_claim_status__c, task);
            }
            caseTaskMap.put(claim.cel_ccare_claim_status__c, claimTasks);
        }

        for (Case claim : cases) {
            if (claim.Description.equals('refused')) {
                if (claim.Origin == 'STK') {
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC');
                } else if (claim.cel_ccare_refusal_reason__c == 'PIN') {
                    Task oldTask = caseTaskMap.get(claim.cel_ccare_claim_status__c).get('CLDTC');
                    Task newTask = caseTaskMap.get(claim.cel_ccare_claim_status__c).get('CLDTR');
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLDTR');
                    System.assertEquals(claim.Tasks.size(), 2, '2 Tasks should be created');
                    System.assertEquals('DONE', oldTask.cel_Activity_Status__c, 'old Task should be closed');
                    System.assertEquals('TODO', newTask.cel_Activity_Status__c, 'New Task should be open');
                } else if (claim.Origin == 'CLI') {
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCD');
                }
            } else {
                if (claim.cel_ccare_request_type__c.equals('RPR')) {
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLSRC');
                } else if (claim.cel_ccare_request_type__c.equals('CNE')) {
                    if (claim.cel_ccare_local_destruction__c) {
                        System.assertEquals(claim.cel_ccare_claim_status__c, 'CNFAA');
                    } else {
                        Task oldTask = caseTaskMap.get(claim.cel_ccare_claim_status__c).get('CLDTC');
                        Task newTask = caseTaskMap.get(claim.cel_ccare_claim_status__c).get('CLTBA');
                        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTBA');
                        System.assertEquals(claim.Tasks.size(), 2, '2 Tasks should be created');
                        System.assertEquals('DONE', oldTask.cel_Activity_Status__c, 'old Task should be closed');
                        System.assertEquals('TODO', newTask.cel_Activity_Status__c, 'New Task should be open');
                    }
                }
            }
        }

        Case caseSPUA = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_request_type__c,
                cel_ccare_local_destruction__c,
                cel_ccare_spare_part_origin__c,
                OwnerId,
                Origin,
                cel_ccare_refusal_reason__c,
                Description
            FROM Case
            WHERE cel_ccare_spare_part_origin__c = 'GBL'
        ];
        System.assertEquals(caseSPUA.cel_ccare_claim_status__c, 'SPUA', 'Claim status must be SPUA after quotation approved!!');
        System.assertEquals(caseOwnerId, caseSPUA.OwnerId, 'Claim must by ownered by a queue!!');

        Case caseCLSPS = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_request_type__c,
                cel_ccare_local_destruction__c,
                cel_ccare_spare_part_origin__c,
                OwnerId,
                Origin,
                cel_ccare_refusal_reason__c,
                Description,
                (SELECT Id, cel_Activity_Status__c, cel_claim_status__c FROM Tasks ORDER BY LastModifiedDate ASC)
            FROM Case
            WHERE cel_ccare_spare_part_origin__c = 'LCL'
        ];
        System.assertEquals(caseCLSPS.cel_ccare_claim_status__c, 'CLSPS', 'Claim status must be CLSPS after quotation approved!!');
        System.assertEquals(u.Id, caseCLSPS.OwnerId, 'Claim must by ownered by the store manager!!');

        Test.stopTest();
    }
}