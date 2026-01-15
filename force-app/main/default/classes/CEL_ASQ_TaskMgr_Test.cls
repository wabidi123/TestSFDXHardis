@istest
public class CEL_ASQ_TaskMgr_Test {
    @TestVisible
    private static Account sourceCSC = new Account(recordtypeid = CEL_Constants.cscRecordType, name = 'accTest', cel_store_code_Y2__c = 'MR01');
    @TestVisible
    private static Account sourceWH = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'accTest', cel_store_code_Y2__c = 'MR02');
    @TestVisible
    private static Account sourceStore = new Account(recordtypeid = CEL_Constants.storeRecordType, name = 'accTest', cel_store_code_Y2__c = 'MR03');
    @TestVisible
    private static List<Account> sources = new List<Account>();
    @TestVisible
    private static Product2 product = new Product2(Name = 'lunettes');
    @TestVisible
    private static Task myTask = new Task();

    @isTest
    static void createClaim() {
        Test.StartTest();
        insert product;
        Case claimWithProduct = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_product__c = product.id);
        Case claimWithoutProduct = new Case(recordtypeid = CEL_Constants.caseCCareID);
        List<Case> claimsToCreate = new List<Case>();
        ClaimsToCreate.add(claimWithProduct);
        ClaimsToCreate.add(claimWithoutProduct);
        insert claimsToCreate;
        List<Case> claimsCreated = [
            SELECT Id, cel_product__c, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 2
        ];
        for (case claim : claimsCreated) {
            if (claim.cel_product__c != null) {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLAAT', 'Both Status should be equals for ASQ Assessment');
            } else {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLDTC', 'Both Status should be equals for Draft To Be Completed');
            }
            System.assertEquals(claim.tasks.size(), 1, '1 task should be created');
        }
        Test.StopTest();
    }
    @isTest
    static void updateTaskToASQAssessmentTest() {
        Test.StartTest();
        insert product;
        Case claimWithoutProduct = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLDTC');
        insert claimWithoutProduct;
        claimWithoutProduct.cel_product__c = product.id;
        update claimWithoutProduct;
        claimWithoutProduct = [
            SELECT Id, cel_product__c, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            WHERE id = :claimWithoutProduct.id
        ];
        System.assertEquals(claimWithoutProduct.cel_ccare_claim_status__c, 'CLAAT', 'Both Status should be equals for ASQ Assessment');
        System.assertEquals(claimWithoutProduct.tasks.size(), 2, ' 2 cases should be created');
        System.assertEquals('DONE', claimWithoutProduct.tasks.get(0).cel_Activity_Status__c, 'Claim task should be closed !!!');
        Test.StopTest();
    }
    @isTest
    static void asqAssessmentTest() {
        //To revert after all old claims are closed
        cel_ccare_settings__c aClaimDate = new cel_ccare_settings__c(cel_claim_date__c = Date.toDay());
        insert aClaimDate;
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Test.StartTest();
            insert product;
            product2 pro = new product2(cel_activity_code__c = '3', cel_activity_name__c='Shoes',name='test',cel_sub_activity_code__c ='4C');
            insert pro;
            sources.add(sourceStore);
            insert sources;
            Case claim1 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                Origin = 'CLI',
                cel_ccare_request_type__c = 'RPR'
            );
            Case claim2 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                Origin = 'STK',
                cel_ccare_request_type__c = 'RPR',
                cel_ccare_pricing_proposal_P1_local__c = 123
            );

            Case claim3 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = pro.id,
                cel_ccare_spare_part_origin__c = 'GBL',
                cel_ccare_request_type__c = 'SPS',
                cel_ccare_pricing_proposal_P1_local__c = 234
            );
            Case claim4 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_spare_part_origin__c = 'LCL',
                cel_ccare_request_type__c = 'SPS',
                cel_ccare_pricing_proposal_P1_local__c = 234
            );

            Case claim5 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_local_destruction__c = true,
                cel_ccare_request_type__c = 'CNE',
                cel_ccare_pricing_proposal_P1_local__c = 567
            );
            Case claim6 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_local_destruction__c = false,
                cel_ccare_request_type__c = 'CNE',
                cel_ccare_pricing_proposal_P1_local__c = 475
            );

            Case claim9 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'RFD',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'CLI',
                cel_ccare_refusal_reason__c = 'PIN'
            );
            Case claim10 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'RFD',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'CLI',
                cel_ccare_refusal_reason__c = 'OTR'
            );
            Case claim11 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'RFD',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'STK',
                cel_ccare_refusal_reason__c = 'PIN'
            );
            Case claim12 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'RFD',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'STK',
                cel_ccare_refusal_reason__c = 'SSD'
            );
            Case claim13 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'RFD',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'STK',
                cel_ccare_refusal_reason__c = 'OTR'
            );
            Case claim14 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'CNE',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'STK',
                cel_ccare_refusal_reason__c = 'SSD'
            );
            Case claim15 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'CNE',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'STK',
                cel_ccare_local_destruction__c = true
            );
            Case claim16 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'CNE',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'STK',
                cel_ccare_local_destruction__c = false
            );

            Case claim17 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                Origin = 'CLI',
                cel_ccare_request_type__c = 'RPR'
            );

            List<Case> claimsToCreate = new List<Case>();
            claimsToCreate.add(claim1);
            claimsToCreate.add(claim2);
            claimsToCreate.add(claim3);
            claimsToCreate.add(claim4);
            claimsToCreate.add(claim5);
            claimsToCreate.add(claim6);
            claimsToCreate.add(claim9);
            claimsToCreate.add(claim10);
            claimsToCreate.add(claim11);
            claimsToCreate.add(claim12);
            claimsToCreate.add(claim13);
            claimsToCreate.add(claim14);
            claimsToCreate.add(claim15);
            claimsToCreate.add(claim16);
            claimsToCreate.add(claim17);
            insert claimsToCreate;
            Test.StopTest();

            for (Case claim : claimsToCreate) {
                claim.cel_ccare_ASQ_pricing_P2_local__c = 123;
            }
            update claimsToCreate;
            List<Case> claims = [
                SELECT
                    Id,
                    cel_ccare_claim_status__c,
                    cel_ccare_request_type__c,
                    Origin,
                    OwnerID,
                    cel_ccare_claim_source_Type__c,
                    cel_ccare_spare_part_origin__c,
                    cel_ccare_local_destruction__c,
                    cel_ccare_refusal_reason__c,
                    (SELECT cel_repair_service_name__c from Store_Claim_Assessment__r), 
                    (SELECT cel_repair_service_name__c from ASQ_claim_assessment__r 
                    WHERE cel_desactivated__c = false ),
                    (SELECT id, subject, cel_Activity_Status__c FROM tasks)
                FROM Case
                LIMIT 17
            ];
            id ownerCaseID = [Select id from Group WHERE type ='Queue' AND developerName ='ASQ_SP_FINE_JEWELLERY' Limit 1].id;
            for (case claim : claims) {
                if (claim.cel_ccare_request_type__c == 'RPR') {
                    if (claim.Origin == 'CLI' && claim.Store_Claim_Assessment__r ==null && claim.ASQ_claim_assessment__r == null) {
                        System.assertEquals(
                            claim.cel_ccare_claim_status__c,
                            'CLCPD',
                            'Both Status should be equals for Client Pending Quotation Decision'
                        );
                    }else if (claim.Origin == 'STK') {
                        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLSRC', 'Both Status should be equals for To Be Shipped To RC');
                    }
                } else if (claim.cel_ccare_request_type__c == 'SPS') {
                    if (claim.cel_ccare_spare_part_origin__c == 'GBL') {
                        System.assertEquals(claim.cel_ccare_claim_status__c,'SPUA','Both status should be equals for SP Under Analysis');
                        System.assertEquals(ownerCaseID,claim.OwnerID,'Claim Owner must be the target queue!!!!');
                    } else if (claim.cel_ccare_spare_part_origin__c == 'LCL') {
                        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLSPS', 'Both status should be equals for SP To Be Shipped');
                    }
                } else if (claim.cel_ccare_request_type__c == 'CNE') {
                    if(claim.cel_ccare_claim_source_Type__c != null && claim.cel_ccare_claim_source_Type__c.equals('Wholesaler')){
                        if (claim.cel_ccare_local_destruction__c ) {
                            System.assertEquals('CNFAA', claim.cel_ccare_claim_status__c, 'Both status should be equals to CN Final ASQ Assessment');
                        } else {
                            System.assertEquals('CLTBA', claim.cel_ccare_claim_status__c, 'Both status should be equals to To Be Shipped To ASQ');
                        }
                    }else{
                        System.assertEquals('CMTBI', claim.cel_ccare_claim_status__c, 'Both status should be equals to CEGID Movement To Be Issued');
                    }
                } else if (claim.cel_ccare_request_type__c == 'RFD') {
                    if (claim.cel_ccare_claim_source_Type__c == 'Store') {
                        if (claim.Origin.equals('CLI')) {
                            if (claim.cel_ccare_refusal_reason__c.equals('PIN')) {
                                System.assertEquals(
                                    claim.cel_ccare_claim_status__c,
                                    'CLDTR',
                                    'Both status should be equals for Claim To Be Reviewed'
                                );
                            } else {
                                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCD', 'Both status should be equals for Contact Client');
                            }
                        } else if (claim.Origin.equals('STK')) {
                            if (claim.cel_ccare_refusal_reason__c.equals('PIN')) {
                                System.assertEquals(
                                    claim.cel_ccare_claim_status__c,
                                    'CLDTR',
                                    'Both status should be equals for Claim To Be Reviewed'
                                );
                            } else if (claim.cel_ccare_refusal_reason__c.equals('SSD')) {
                                System.assertEquals(
                                    claim.cel_ccare_claim_status__c,
                                    'CMTBI',
                                    'Both status should be equals to CEGID Movement To Be Issued'
                                );
                            } else {
                                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
                            }
                        }
                    }
                }
            }
        }
    }
    @isTest
    static void AsqAssessmentCompareRepairNamesTest() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner){
            insert product;
            Case newClaim1 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id, 
                Origin = 'CLI', 
                cel_ccare_request_type__c = 'RPR'
            );
            Case newClaim2 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id, 
                Origin = 'CLI', 
                cel_ccare_request_type__c = 'RPR'
            );
            Case newClaim3 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id, 
                Origin = 'CLI', 
                cel_ccare_request_type__c = 'RPR'
            );
            Case newClaim4 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id, 
                Origin = 'CLI', 
                cel_ccare_request_type__c = 'RPR'
            );
            List<Case> newClaimsToCreate = new List<Case>();
            newClaimsToCreate.add(newClaim1);  
            newClaimsToCreate.add(newClaim2);
            newClaimsToCreate.add(newClaim3);
            newClaimsToCreate.add(newClaim4);
            insert newClaimsToCreate;
            
            cel_ccare_store_claim_assesment__c storeClaimAssessment1 = new cel_ccare_store_claim_assesment__c(
                cel_claim_ID__c =newClaim1.Id,
                cel_repair_service_name__c ='AIN1');
            insert storeClaimAssessment1; 
            
            cel_ccare_store_claim_assesment__c storeClaimAssessment2 = new cel_ccare_store_claim_assesment__c(
                cel_claim_ID__c =newClaim2.Id,
                cel_repair_service_name__c ='AIN1');
            insert storeClaimAssessment2;
            
            cel_ccare_store_claim_assesment__c storeClaimAssessment3 = new cel_ccare_store_claim_assesment__c(
                cel_claim_ID__c =newClaim3.Id,
                cel_repair_service_name__c ='AIN1');
            insert storeClaimAssessment3; 
            
            Test.StartTest(); 
            cel_ccare_ASQ_claim_assesment__c asqAssessment1 = new cel_ccare_ASQ_claim_assesment__c(cel_claim_ID__c =newClaim1.Id,
                                                                                                   cel_repair_service_name__c ='APE1',cel_desactivated__c = false);
            insert asqAssessment1; 
            cel_ccare_ASQ_claim_assesment__c asqAssessment2 = new cel_ccare_ASQ_claim_assesment__c(cel_claim_ID__c =newClaim2.Id,
                                                                                                   cel_repair_service_name__c ='AIN1',cel_desactivated__c = false);
            insert asqAssessment2; 
            CEL_ASQClaimAssessmentHandler.QuotationStatusFired = true;
            
            
            Test.StopTest();
            
            for (Case claim : newClaimsToCreate) {
                claim.cel_ccare_ASQ_pricing_P2_local__c = 123;
            }
            update newClaimsToCreate;
            
            List<Case> claims = [SELECT 
                                 Id,
                                 cel_ccare_claim_status__c,
                                 cel_ccare_request_type__c,
                                 (SELECT cel_repair_service_name__c from Store_Claim_Assessment__r), 
                                 (SELECT cel_repair_service_name__c from ASQ_claim_assessment__r 
                                  WHERE cel_desactivated__c = false ),
                                 (SELECT id, subject, cel_Activity_Status__c FROM tasks)
                                 FROM Case limit 4  ];
            for (case claim : claims) {
                if (claim.cel_ccare_request_type__c == 'RPR') {
                    System.assertEquals(claim.cel_ccare_claim_status__c,
                                        'CLCPD',
                                        'Both Status should be equals for Client Pending Quotation Decision'
                                       );
                }
            }
            
        }
    }
    
    
    @isTest
    static void UpdateCaseTOContactClientTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLCPD');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'Client Pending Quotation Decision';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLCPD';
        insert myTask;
        cel_ccare_quotation_status_client__c quotationStatus = new cel_ccare_quotation_status_client__c(
            cel_claim_ID__c = claim.id,
            cel_quotation_client_status__c = 'PAL'
        );
        insert quotationStatus;
        update claim;
        quotationStatus.cel_quotation_client_status__c = 'RFD';
        update quotationStatus;
        claim = [
            SELECT Id, cel_ccare_claim_status__c, cel_repair_refused_by_client__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
        ];
        update claim;
        claim = [
            SELECT Id, cel_ccare_claim_status__c, cel_repair_refused_by_client__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
        ];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCD', 'Both status should be equals to Contact Client');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }
    @isTest
    static void updateCaseItemDeliveryTest() {
        Test.StartTest();
        List<Case> caseList = new List<Case>();
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLIDY');
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLIDY');
        caseList.add(claim1);
        caseList.add(claim2);
        insert caseList;

        claim1.cel_ccare_received_date_by_client__c = Date.today();
        claim2.cel_ccare_pick_up_date_by_client__c = Date.today();
        update caseList;

        List<Case> claims = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case LIMIT 2];
        for (Case claim : claims) {
            System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
            System.assertEquals(claim.tasks.size(), 1, '1 task should be created');
        }
        Test.StopTest();
    }
    @isTest
    static void updateCaseTOASQAssesmentTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLDTR', cel_ccare_request_type__c = 'RFD');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'Claim To Be Reviewed';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLDTR';
        insert myTask;
        claim.cel_ccare_update_date__c = Date.today();
        update claim;
        claim = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_second_ASQ_Passage__c,
                cel_ccare_request_type__c,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            WHERE id = :claim.Id
        ];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLAAT', 'Both Status should be equals for ASQ Assessment');
        System.assertEquals(claim.cel_ccare_request_type__c, null, 'Request type should be null');
        System.assertEquals(claim.cel_ccare_second_ASQ_Passage__c, true, 'second ASQ Passage should be true');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }

    @isTest
    static void updateCaseFromRecivedByAsqToCNAssesmentTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLTRA', cel_ccare_request_type__c = 'CNE');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'To Be Received By ASQ';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLTRA';
        insert myTask;
        claim.cel_ccare_CN_item_received_date__c = Date.today();
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CNFAA', 'both status should be equals for CN Final ASQ Assessment');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromCNAssesmentTest() {
        Test.StartTest();
        Case claim1 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CNFAA',
            description = 'DUN',
            cel_ccare_request_type__c = 'CNE'
        );
        Case claim2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CNFAA',
            description = 'STE',
            cel_ccare_request_type__c = 'CNE'
        );
        Case claim3 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CNFAA',
            description = 'STK',
            cel_ccare_request_type__c = 'CNE'
        );
        Case claim4 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CNFAA',
            description = 'OTT',
            cel_ccare_request_type__c = 'CNE'
        );
        Case claim5 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CNFAA',
            description = 'FSS',
            cel_ccare_request_type__c = 'CNE'
        );
        Case claim6 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CNFAA',
            description = 'RCY',
            cel_ccare_request_type__c = 'CNE'
        );

        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);
        claimsToCreate.add(claim4);
        claimsToCreate.add(claim5);
        claimsToCreate.add(claim6);

        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_ccare_final_destination__c = claim.description;
        }
        update claimsToCreate;

        List<Case> claims = [
            SELECT Id, cel_ccare_claim_status__c, cel_ccare_final_destination__c, description, (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 6
        ];
        for (case claim : claims) {
            if (claim.cel_ccare_final_destination__c == 'DUN') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTBR', 'both status should be equals for To Be Recycled	');
                System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
            } else if(claim.cel_ccare_final_destination__c == 'RCY') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTBR', 'Both status for RCY should be equals for To Be Recycled	');
                System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
            } else {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
                System.assertEquals(claim.tasks.size(), 1, '1 task should be created');
            }
        }
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromToBeRecycledToToBeIssuedTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLTBR', cel_ccare_request_type__c = 'CNE');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'To Be Recycled';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLTBR';
        insert myTask;
        claim.cel_ccare_proof_of_recycling__c = 'https://celemstracctccauat.blob.core.windows.net/cca-library/destruction_proof/1629312327_laravel.png';
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTBI', 'both status should be equals for CN To Be Issued');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromToIssuedToClosedTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLTBI', cel_ccare_request_type__c = 'CNE');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'CN To Be Issued';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLTBI';
        insert myTask;
        claim.cel_ccare_CN_Number__c = '123456';
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
        System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromSPUAToPendingAvailabilityTest() {
        Test.StartTest();
        product2 pr = new product2(cel_activity_code__c = '3', cel_activity_name__c='Shoes',name='test',cel_sub_activity_code__c ='26');
        insert pr;
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'SPPA', description = 'SPAE',cel_product__c = pr.id);
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'SPPA', description = 'SPNE');
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);

        insert claimsToCreate;
        claim1.cel_sp_decision__c = 'SHSP';
        claim2.cel_sp_decision__c = 'ASDN';
        update claimsToCreate;
        List<Case> claims = [
            SELECT
                Id,
                cel_ccare_request_type__c,
                ownerId,
                cel_ccare_second_ASQ_Passage__c,
                cel_ccare_claim_status__c,
                cel_sp_decision__c,
                description,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 2
        ];
        id ownerCaseID = [Select id from Group WHERE type ='Queue' AND developerName ='ASQ_SP_BATHING_SUITS' Limit 1].id;
        for (case claim : claims) {
            if (claim.cel_sp_decision__c == 'SHSP') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLSPS', 'Both status should be equals for SP To Be Shipped');
                System.assertEquals(ownerCaseID,claim.ownerId,'Both status should be equals for SP To Be Shipped');
            } else if (claim.cel_sp_decision__c == 'ASDN') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLAAT', 'Both Status should be equals for ASQ Assessment');
                System.assertEquals(claim.cel_ccare_request_type__c, null, 'Request type should be null');
                System.assertEquals(claim.cel_ccare_second_ASQ_Passage__c, true, 'second ASQ Passage should be true ');
            }
            System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
        }
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromToBeReceivedToToBeShippedToStoreTest() {
        Test.StartTest();
        id ownerCaseID = [Select id from Group WHERE type ='Queue' AND developerName ='ASQ_SP_SHOES' Limit 1].id;
        product2 pr = new product2(cel_activity_code__c = '3', cel_activity_name__c='Shoes',name='test',cel_sub_activity_code__c ='31');
        insert pr;
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSPR', description = 'ASQ',cel_ccare_sp_assessment_after_reception__c='APD');
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSPR', description = 'RCR',cel_ccare_sp_assessment_after_reception__c='APD');
        Case claim3 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSPR',cel_product__c = pr.id,
                               cel_ccare_sp_assessment_after_reception__c='RFD',cel_ccare_spare_part_origin__c='GBL');
        Case claim4 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSPR',description = 'RCR',
                               cel_ccare_sp_assessment_after_reception__c='RFD',cel_ccare_spare_part_origin__c='LCL');
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);
        claimsToCreate.add(claim4);

        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_ccare_SP_received_date__c = Date.today();
            claim.cel_ccare_spare_part_destination__c = claim.description;
        }
        update claimsToCreate;

        List<Case> claims = [
            SELECT
                Id,
                OwnerId,
                cel_ccare_claim_status__c,
                cel_ccare_spare_part_destination__c,
                description,
                cel_ccare_spare_part_origin__c,
            	cel_ccare_sp_assessment_after_reception__c,
                cel_product__c,
            	cel_product__r.cel_sub_activity_code__c,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 4
        ];
        for (case claim : claims) {
            if (claim.cel_ccare_spare_part_destination__c == 'ASQ') {
                System.assertEquals(claim.cel_ccare_claim_status__c,'CLSPSS','Both status should be equals for SP To Be Shipped To Store');
            } else if (claim.cel_ccare_spare_part_destination__c == 'RCR' && claim.cel_ccare_sp_assessment_after_reception__c == null) {
                System.assertEquals(claim.cel_ccare_claim_status__c,'CLURR','both status should be equals for Under Repair');
            } else if(claim.cel_ccare_spare_part_origin__c == 'GBL'){
                System.assertEquals(claim.cel_ccare_claim_status__c,'SPUA','both status should be equals for SP Under Analysis	');
                System.assertEquals(claim.OwnerId, ownerCaseID ,'Claim owner must be ASQ_SP_SHOES queue !!');
            } else if(claim.cel_ccare_spare_part_origin__c == 'LCL' && claim.cel_ccare_sp_assessment_after_reception__c == 'RFD'){
                System.assertEquals(claim.cel_ccare_claim_status__c,'CLSPS','both status should be equals for SP To Be Shipped');
            }
            System.assertEquals(claim.tasks.size(),2,'2 tasks should be created');
        }
        Test.StopTest();
    }

    @isTest
    static void updateCaseUnderRepairTOshippedToRCTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSRC');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'To Be Shipped To RC';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLSRC';
        insert myTask;
        claim.cel_ccare_shipment_date_to_RC__c = Date.today();
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLRRC', 'Both status should be equals for To Be Received By RC');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }

    @isTest
    static void updateCaseToRCAssesmentTest() {
        Test.StartTest();
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLRCAT', description = 'RIE');
        Case claim2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLRCAT',
            description = 'SPR',
            cel_ccare_spare_part_origin__c = 'LCL'
        );
        Case claim3 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLRCAT',
            description = 'SPR',
            cel_ccare_spare_part_origin__c = 'GBL'
        );
        Case claim4 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLRCAT', description = 'NRE');
        Case claim5 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLRCAT',
            description = 'SPR',
            cel_ccare_spare_part_origin__c = 'LCL',
            cel_SP_physically_RC__c = true
        );
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);
        claimsToCreate.add(claim4);
        claimsToCreate.add(claim5);

        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_ccare_repair_start_date__c = Date.today();
            claim.cel_ccare_repair_decision__c = claim.description;
        }
        update claimsToCreate;

        List<Case> claims = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_repair_decision__c,
                cel_ccare_spare_part_destination__c,
                description,
                cel_ccare_spare_part_origin__c,
                cel_SP_physically_RC__c,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 2
        ];
        Id caseOwnerId = [SELECT id FROM GROUP WHERE type ='Queue' AND DeveloperName ='ASQ_SP_BAGS'].id;
        for (case claim : claims) {
            if (claim.cel_ccare_repair_decision__c == 'RIE') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLURR', 'Both status should be equals for Under Repair');
            } else if (claim.cel_ccare_repair_decision__c == 'SPR') {
                if (claim.cel_ccare_spare_part_origin__c == 'GBL') {
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'SPUA', 'Both status should be equals for SP Under Analysis');
                    System.assertEquals(caseOwnerId,claim.ownerid,'Owner must be the default queue!!!!');
                }
                if (claim.cel_ccare_spare_part_origin__c == 'LCL' && !claim.cel_SP_physically_RC__c) {
                    System.assertEquals(claim.cel_ccare_claim_status__c,'CLSPS','Both status should be equals for SP To Be Shipped	');
                }
                if (claim.cel_ccare_spare_part_origin__c == 'LCL' && claim.cel_SP_physically_RC__c) {
                    System.assertEquals('CLURR',claim.cel_ccare_claim_status__c,'Both status should be equals for Under Repair !!');
                }
                System.assertEquals(claim.cel_ccare_spare_part_destination__c,'RCR','Both spare part destinations should be equals');
            } else if (claim.cel_ccare_repair_decision__c == 'NRE') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLASD', 'Both status should be equals for ASQ Shipment Decision');
            }
            System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
        }
        Test.StopTest();
    }

    @isTest
    static void updateCaseFromBeReceivedStoreToStoreAssesmentTest() {
        Test.StartTest();
        product2 pr = new product2(cel_activity_code__c = '3', cel_activity_name__c='Shoes',name='test',cel_sub_activity_code__c ='45');
        insert pr;
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLRBS',cel_ccare_sp_assessment_after_reception__c = 'APD');
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLRBS',cel_ccare_sp_assessment_after_reception__c = 'RFD',cel_ccare_spare_part_origin__c='LCL');
        Case claim3 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLRBS',cel_ccare_sp_assessment_after_reception__c = 'RFD',cel_ccare_spare_part_origin__c='GBL',cel_product__c = pr.id);
        List<Case> claimsToInsert = new List<Case>();
        claimsToInsert.add(claim);
        claimsToInsert.add(claim2);
        claimsToInsert.add(claim3);
        insert claimsToInsert;
        myTask.whatid = claim.id;
        myTask.Subject = 'To Be Received By Store';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLRBS';
        insert myTask;
        For(Case aClaim : claimsToInsert){
        	aClaim.cel_ccare_received_date_by_store__c = Date.today();
        }
        update claimsToInsert;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        claim2 = [SELECT Id, cel_ccare_claim_status__c, cel_ccare_sp_assessment_after_reception__c FROM Case WHERE id = :claim2.Id];
        claim3 = [SELECT Id, cel_ccare_claim_status__c, OwnerId,cel_ccare_sp_assessment_after_reception__c FROM Case WHERE id = :claim3.Id];
        id ownerCaseID =[Select id from Group WHERE type ='Queue' AND developerName ='ASQ_SP_BELTS' Limit 1].id;
        System.assertEquals('CLSAT',claim.cel_ccare_claim_status__c,'both status should be equals for Store Assessment');
        System.assertEquals('CLSPS',claim2.cel_ccare_claim_status__c,'both status should be equals for SP To Be Shipped');
        System.assertEquals('SPUA',claim3.cel_ccare_claim_status__c,'both status should be equals for SP Under Analysis');
        System.assertEquals(ownerCaseID,claim3.OwnerId,'Claim ownerId must be the target queue');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }
    @isTest
    static void asqShipmentDecisionTest() {
        Test.StartTest();
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLASD', description = 'CNE');
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLASD', description = 'STORE');
        Case claim3 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLASD', description = 'QVDL');
        Case claim4 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLASD', description = 'SHSO');
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);
        claimsToCreate.add(claim4);


        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_not_repairable_item_destination__c = claim.description;
        }
        update claimsToCreate;

        List<Case> claims = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_not_repairable_item_destination__c,
                cel_ccare_request_type__c,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 2
        ];
        for (case claim : claims) {
            if (claim.cel_not_repairable_item_destination__c == 'STORE') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTSS', 'both status should be equals for To Be Shipped To Store');
            } else if (claim.cel_not_repairable_item_destination__c == 'CNE') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTRA', 'both status should be equals for To Be Received By ASQ');
                System.assertEquals(claim.cel_ccare_request_type__c, 'CNE', 'both request types should be equals ');
            } else if (claim.cel_not_repairable_item_destination__c == 'QVDL') {
                System.assertEquals(claim.cel_ccare_claim_status__c,'CMTBI','both status should be equals for CEGID MOVEMENT TO BE ISSUED');
                System.assertEquals(claim.cel_ccare_request_type__c , 'CNE','both request types should be equals ');
            } else if (claim.cel_not_repairable_item_destination__c == 'SHSO') {
                System.assertEquals(claim.cel_ccare_claim_status__c,'CMTBI','both status should be equals for CEGID MOVEMENT TO BE ISSUED');
                System.assertEquals(claim.cel_ccare_request_type__c , 'RFD','both request types should be equals to refused');
            }
            System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
        }
        Test.StopTest();
    }

    @isTest
    static void updateCaseShippedToRCToReceivedByRCTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLRRC');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'To Be Received By RC';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLRRC';
        insert myTask;
        claim.cel_ccare_received_date_by_RC__c = Date.today();
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLRCAT', 'Both status should be equals for RC Assessment	 ');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }
    @isTest
    static void updateCaseToRCFinalAssessmentTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLURR');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'Under Repair';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLURR';
        insert myTask;
        claim.cel_ccare_repair_end_date__c = Date.today();
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLRCFAT', 'Both status should be equals for RC Final Assessment');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }

    @isTest
    static void updateCaseContactClientTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLCCD');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'Contact Client';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLCCD';
        insert myTask;
        claim.cel_ccare_client_contacted_date__c = Date.today();
        claim.cel_ccare_client_pick_up_option__c = 'DYTC';
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLIDY', 'both status should be equals for Item Delivery');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }

    @isTest
    static void updateCaseFromToBeShippedStoreToReceivedStoreTest() {
        Test.StartTest();
        sources.add(sourceCSC);
        sources.add(sourceWH);
        sources.add(sourceStore);
        insert sources;
        Case claim1 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPSS',
            cel_ccare_claim_source__c = sourceWH.Id
        );
        Case claim2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPSS',
            cel_ccare_claim_source__c = sourceCSC.Id
        );
        Case claim3 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPSS',
            cel_ccare_claim_source__c = sourceStore.Id
        );
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);

        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_ccare_sp_shipment_date_to_store__c = Date.today();
        }
        update claimsToCreate;

        claimsToCreate = [SELECT Id, cel_ccare_claim_source_Type__c, cel_ccare_claim_status__c, (SELECT id FROM tasks) FROM Case LIMIT 3];
        for (case claim : claimsToCreate) {
            if (claim.cel_ccare_claim_source_Type__c == 'Wholesaler') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
                System.assertEquals(claim.tasks.size(), 1, '1 task should be created');
            } else if (claim.cel_ccare_claim_source_Type__c == 'CSC') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLIDY', 'both status should be equals for Item Delivery');
                System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
            } else if (claim.cel_ccare_claim_source_Type__c == 'Store') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLRBS', 'both status should be equals for To Be Received By Store	');
                System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
            }
        }
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromSPTOSPUnderAnalysesTest() {
        List <Case> cases = new List <Case>();
        Test.StartTest();
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, Subject = 'claim 1 SHIP', cel_ccare_claim_status__c = 'SPUA');
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, Subject = 'claim 2 ASQ', cel_ccare_claim_status__c = 'SPUA');
        Case claim3 = new Case(recordtypeid = CEL_Constants.caseCCareID, Subject = 'claim 3 Pending', cel_ccare_claim_status__c = 'SPUA');
        cases.add(claim1);
        cases.add(claim2);
        cases.add(claim3);
        insert cases;
        for (Case aCase : cases){
            aCase.cel_ccare_claim_status__c = 'SPUA';
        }
        update cases;
        List <Case> claimsToBeUpdated = [SELECT Id, cel_ccare_claim_status__c, cel_sp_status__c, Subject FROM Case WHERE Subject IN ('claim 1 SHIP','claim 2 ASQ','claim 3 Pending')];
        for (Case aCase : claimsToBeUpdated){
            if (aCase.Subject == 'claim 1 SHIP'){
                aCase.cel_sp_status__c = 'SHP';
            }
            if (aCase.Subject == 'claim 2 ASQ'){
                aCase.cel_sp_status__c = 'ASQ';
            }
            if (aCase.Subject == 'claim 3 Pending'){
                aCase.cel_sp_status__c = 'PEG';
            }
        }
        update claimsToBeUpdated;
        List <Case> claims = [SELECT Id, cel_ccare_claim_status__c, Subject,cel_sp_status__c FROM Case WHERE Subject IN ('claim 1 SHIP','claim 2 ASQ','claim 3 Pending')];
        Test.StopTest();
        for (Case aCase : claims){
            if (aCase.Subject == 'claim 1 SHIP'){
                System.assertEquals('CLSPS', aCase.cel_ccare_claim_status__c, 'Claim status should be equal to SP to be shipped!!!');
            }
            if (aCase.Subject == 'claim 2 ASQ'){
                System.assertEquals('CLAAT', aCase.cel_ccare_claim_status__c, 'Claim status should be equal to Asq assessment !!!');
            }
            if (aCase.Subject == 'claim 3 Pending'){
                System.assertEquals('SPPA', aCase.cel_ccare_claim_status__c, 'Claim status should be equal to pending availability !!!'); 
            }
        }
    }

    @isTest
    static void updateCaseRCFinalAssessementTest() {
        Test.StartTest();
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, description = 'YES', cel_ccare_repair_end_date__c = Date.today());
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, description = 'NO', cel_ccare_repair_end_date__c = Date.today());
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        insert claimsToCreate;
        for (Case claim : claimsToCreate) {
            claim.cel_ccare_claim_status__c = 'CLRCFAT';
        }
        update claimsToCreate;
        claimsToCreate = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_repair_result_picklist__c,
                description,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 2
        ];
        for (Case claim : claimsToCreate) {
            claim.cel_ccare_repair_result_picklist__c = claim.description;
        }
        update claimsToCreate;

        claimsToCreate = [
            SELECT Id, cel_ccare_claim_status__c, cel_ccare_repair_result_picklist__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 2
        ];
        for (case claim : claimsToCreate) {
            if (claim.cel_ccare_repair_result_picklist__c == 'YES') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTSS', 'Both status should be equals for To Be Shipped To Store');
            } else if (claim.cel_ccare_repair_result_picklist__c == 'NO') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLASD', 'Both status should be equals for ASQ Shipment Decision');
            }
            System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
        }
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromSPAssesmentToSPToBeShippedTest() {
        Test.StartTest();
        Map<user, List<String>> RCMap = CEL_ASQ_TaskMgr_Helper.RCMap();
        insert product;
        sources.add(sourceCSC);
        sources.add(sourceWH);
        sources.add(sourceStore);
        insert sources;

        Case claim1 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = sourceWH.Id,
            cel_ccare_spare_part_destination__c = 'STE'
        );
        Case claim2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = sourceCSC.Id,
            cel_ccare_spare_part_destination__c = 'STE'
        );
        Case claim3 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = sourceStore.Id,
            cel_ccare_spare_part_destination__c = 'STE'
        );

        Case claim4 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_spare_part_destination__c = 'ASQ'
        );

        Case claim5 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_spare_part_destination__c = 'RCR'
        );
        Case claim6 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_spare_part_destination__c = 'ASQ',
            cel_rc_location_sp_final_destination__c = 'RCIT002'
        );
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);
        claimsToCreate.add(claim4);
        claimsToCreate.add(claim5);
        claimsToCreate.add(claim6);
        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_ccare_SP_shipment_date__c = Date.today();
        }
        update claimsToCreate;

        List<Case> claims = [
            SELECT
                Id,
                OwnerId,
                cel_ccare_claim_status__c,
                cel_ccare_spare_part_destination__c,
                cel_ccare_claim_source_Type__c,
                cel_rc_location_sp_final_destination__c,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 6
        ];
        for (case claim : claims) {
            if (claim.cel_ccare_spare_part_destination__c.equals('RCR') || claim.cel_ccare_spare_part_destination__c.equals('ASQ')) {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLSPR', 'both status should be equals for SP To Be Received');
            } else if (claim.cel_ccare_spare_part_destination__c.equals('STE')) {
                if (claim.cel_ccare_claim_source_Type__c.equals('CSC')) {
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLIDY', 'both status should be equals for Item Delivery');
                } else if (claim.cel_ccare_claim_source_Type__c.equals('Wholesaler')) {
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
                } else {
                    System.assertEquals(
                        claim.cel_ccare_claim_status__c,
                        'CLRBS',
                        'Both status should be equals for Claim Closed To Be Received By Store'
                    );
                }
            }
            if (claim.cel_rc_location_sp_final_destination__c != null) {
                System.assertEquals(
                    CEL_ASQ_TaskMgr.getUser(RCMap, claim6.cel_rc_location_sp_final_destination__c).id,
                    claim.OwnerId,
                    'Case owner must be under user who has the RC selected under his scope.'
                );
            }
        }

        Test.StopTest();
    }
    @isTest
    static void updateCaseStoreAssementTest() {
        Test.StartTest();
        insert sourceStore;
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSAT', description = 'APD', Origin = 'STK');
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSAT', description = 'APD', Origin = 'CLI');
        Case claim3 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSAT', description = 'RFD');
        Case claim4 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSAT', description = 'APD', Origin = 'CLI', cel_ccare_repair_result_picklist__c ='YES', cel_ccare_claim_source__c = sourceStore.id);
        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);
        claimsToCreate.add(claim4);

        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_ccare_final_store_assessment__c = claim.description;
        }
        update claimsToCreate;

        List<Case> claims = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_final_store_assessment__c,
                cel_ccare_request_type__c,
                cel_ccare_second_ASQ_Passage__c,
                Origin,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 3
        ];
        List<cel_email_tracking__c> emailTrack = [
                        SELECT Id, cel_status__c 
                        FROM cel_email_tracking__c 
                        WHERE cel_template__c = 'H_TEMPLATE_ITEM_READY_STORE'];
        for (case claim : claims) {
            if (claim.cel_ccare_final_store_assessment__c == 'APD') {
                if (claim.Origin == 'STK') {
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
                    System.assertEquals(claim.tasks.size(), 1, '1 task should be created');
                } else {
                    System.assertEquals(1, emailTrack.size(), 'The emailTrack list should contain one element');
                    System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCD', 'Both status should be equals for Contact Client');
                    System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
                    System.assertEquals('READY TO SEND',emailTrack.get(0).cel_status__c, 'Email tracking should be in READY TO SEND STATUS!');
                }
            } else if (claim.cel_ccare_final_store_assessment__c == 'RFD') {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLAAT', 'Both Status should be equals for ASQ Assessment');
                System.assertEquals(claim.cel_ccare_request_type__c, null, 'Request type should be null');
                System.assertEquals(claim.cel_ccare_second_ASQ_Passage__c, true, 'second asq passage should be equal to true');
                System.assertEquals(claim.tasks.size(), 2, '2 tasks should be created');
            }
        }
        Test.StopTest();
    }
    @isTest
    static void updateCaseFromItemToBeShippedStoreToBeReceivedByStoreTest() {
        Test.StartTest();
        insert product;
        sources.add(sourceCSC);
        sources.add(sourceWH);
        sources.add(sourceStore);
        insert sources;

        Case claim1 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLTSS',
            cel_ccare_claim_source__c = sourceWH.Id
        );
        Case claim2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLTSS',
            cel_ccare_claim_source__c = sourceCSC.Id
        );
        Case claim3 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLTSS',
            cel_ccare_claim_source__c = sourceStore.Id
        );

        List<Case> claimsToCreate = new List<Case>();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        claimsToCreate.add(claim3);
        insert claimsToCreate;

        for (Case claim : claimsToCreate) {
            claim.cel_ccare_shipment_date_to_store__c = Date.today();
        }
        update claimsToCreate;

        List<Case> claims = [
            SELECT
                Id,
                cel_ccare_claim_status__c,
                cel_ccare_claim_source_Type__c,
                cel_ccare_claim_closing_date__c,
                (SELECT id, subject, cel_Activity_Status__c FROM tasks)
            FROM Case
            LIMIT 5
        ];
        for (case claim : claims) {
            if (claim.cel_ccare_claim_source_Type__c.equals('CSC')) {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLIDY', 'both status should be equals for Item Delivery');
            } else if (claim.cel_ccare_claim_source_Type__c.equals('Wholesaler')) {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Both status should be equals for Claim Closed');
            } else {
                System.assertEquals(claim.cel_ccare_claim_status__c, 'CLRBS', 'Both status should be equals for To Be Received By Store');
            }
        }

        Test.StopTest();
    }
    @isTest
    static void updateCaseFromCNTORecivedByASQTest() {
        Test.StartTest();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLTBA', cel_ccare_request_type__c = 'CNE');
        insert claim;
        myTask.whatid = claim.id;
        myTask.Subject = 'To Be Shipped To ASQ';
        myTask.cel_Activity_Status__c = 'TODO';
        myTask.cel_claim_status__c = 'CLTBA';
        insert myTask;
        claim.cel_ccare_shipment_to_ASQ__c = Date.today();
        claim.cel_ccare_ship_to_ASQ_tracking_number__c = '123456';
        update claim;
        claim = [SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case WHERE id = :claim.Id];
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLTRA', 'Both status should be equals for To Be Received By ASQ');
        System.assertEquals(claim.tasks.size(), 3, '3 tasks should be created');
        Test.StopTest();
    }

    @isTest
    static void forceCloseClaimAndTaskTest() {
        List<Case> cases = new List<Case>();
        List<Task> tasks = new List<Task>();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLCPD');
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLTRA');
        cases.add(claim);
        cases.add(claim1);
        insert cases;

        myTask.whatid = claim.id;
        myTask.Subject = 'Client Pending Quotation Decision';
        myTask.cel_Activity_Status__c = 'TODO';

        Task myTask1 = new Task(whatid = claim1.id, Subject = 'Client Pending Quotation Decision', cel_Activity_Status__c = 'TODO');
        tasks.add(myTask);
        tasks.add(myTask1);
        insert tasks;

        Test.StartTest();
        claim.cel_ccare_forced_closure_reason__c = 'SYSTEM_BUG';
        update claim;
        claim1.cel_ccare_CN_item_received_date__c = Date.today();
        update claim1;
        Test.StopTest();
        claim = [
            SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c, Status FROM tasks)
            FROM Case
            WHERE id = :claim.Id
        ];
        //Case should ignore trigger after update and all tasks should be closed from forceCloseClaimAndTasks
        System.assertEquals('CBSA', claim.cel_ccare_claim_status__c, 'Claim status should be equal to closed by sys admin !!!');
        System.assertEquals('DONE', claim.tasks.get(0).cel_Activity_Status__c, 'Claim task should be closed !!!');
        System.assertEquals('CLOSED', claim.tasks.get(0).Status, 'Claim task status should be CLOSED !!!');

        claim1 = [
            SELECT Id, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c, Status FROM tasks ORDER BY createddate)
            FROM Case
            WHERE id = :claim1.Id
        ];
        //Case should Entre trigger after update 'UpdateCaseFromRecivedByAsqToCNAssesment'
        //New task should be created from trigger
        //First task should be closed from closeTask
        System.assertEquals('CNFAA', claim1.cel_ccare_claim_status__c, 'Claim status should be equal to CNFAA !!!');
        System.assertEquals('DONE', claim1.tasks.get(0).cel_Activity_Status__c, 'Claim task should be closed !!!');
    }

    @isTest
    static void setClosingDateTest() {
        Test.StartTest();
        insert product;
        Case claimWithProduct = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_product__c = product.id);
        insert claimWithProduct;
        claimWithProduct.cel_ccare_claim_status__c = 'CLCCC';
        update claimWithProduct;
        Test.StopTest();
        Case claim = [SELECT Id, cel_ccare_claim_closing_date__c FROM Case WHERE cel_ccare_claim_status__c = 'CLCCC' LIMIT 1];
        System.assertEquals(claim.cel_ccare_claim_closing_date__c, date.today(), 'Both dates should be equals');
    }

    @isTest
    static void testOwnerAssignation() {
        Account anAccount = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'account test', cel_store_code_Y2__c = 'FRS01');
        insert anAccount;
        List<User> listeUsers = new List<User>();
        Profile asq = [SELECT id, name FROM profile WHERE name = 'ASQ' LIMIT 1];
        Profile repaircenter = [SELECT id, name FROM profile WHERE name = 'Repair Center' LIMIT 1];
        User anRCUser = new User(
            alias = 'userRC',
            email = 'testUserRC@celine.fr',
            cel_UserCube_ID__c = 'userRC',
            emailencodingkey = 'UTF-8',
            profileid = repaircenter.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_C_CARE_repair_centres__c = 'RCCA002',
            cel_c_care_retail_stores__c = 'FRS01',
            cel_C_CARE_role__c = 'RC',
            cel_C_CARE_user__c = true
        );
        listeUsers.add(anRCUser);
        User anASQMUser = new User(
            alias = 'userASQM',
            email = 'testUserASQMe@celine.fr',
            cel_UserCube_ID__c = 'userInact',
            emailencodingkey = 'UTF-8',
            profileid = asq.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_C_CARE_managed_wholesalers__c = '14112',
            cel_c_care_retail_stores__c = 'FRS01',
            cel_C_CARE_role__c = 'ASQM',
            cel_C_CARE_user__c = true
        );
        listeUsers.add(anASQMUser);
        insert listeUsers;
        Case claim1 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLRRC',
            description = 'NRE',
            cel_ccare_claim_source__c = anAccount.Id,
            OwnerId = anRCUser.id
        );
        insert claim1;

        claim1.cel_ccare_received_date_by_RC__c = Date.today();
        update claim1;

        Case claim2 = [SELECT Id, cel_ccare_claim_status__c, OwnerId FROM Case WHERE id = :claim1.Id];
        system.AssertEquals(claim2.cel_ccare_claim_status__c, 'CLRCAT');

        claim2.cel_ccare_repair_start_date__c = Date.today();
        claim2.cel_ccare_repair_decision__c = claim1.description;
        update claim2;

        Case claims = [SELECT Id, cel_ccare_claim_status__c, OwnerId, description FROM Case];
        System.assertEquals(claims.cel_ccare_claim_status__c, 'CLASD', 'status should be equal to ASQ Shipment Decision');
        System.assertEquals(claims.OwnerId, anASQMUser.id, 'claims with ASQ Shipment decision should be assigned to asq');
    }

    @isTest
    static void testClientProposedPriceP3() {
        List<Case> cases = new List<Case>();
        List<cel_ccare_ASQ_claim_assesment__c> ASQClaims = new List<cel_ccare_ASQ_claim_assesment__c>();

        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_change_request__c = true);
        cases.add(claim1);
        Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_change_request__c = false);
        cases.add(claim2);
        insert cases;
        cel_ccare_ASQ_claim_assesment__c ASQ = new cel_ccare_ASQ_claim_assesment__c(cel_claim_ID__c = claim1.id, cel_price_local__c = 500);
        ASQClaims.Add(ASQ);
        cel_ccare_ASQ_claim_assesment__c ASQ1 = new cel_ccare_ASQ_claim_assesment__c(cel_claim_ID__c = claim2.id, cel_price_local__c = 600);
        ASQClaims.Add(ASQ1);
        insert ASQClaims;
        cel_ccare_store_claim_assesment__c claimstore = new cel_ccare_store_claim_assesment__c(
            cel_claim_ID__c = claim2.id,
            cel_store_FT0__c = false,
            cel_price_local__c = 100
        );
        insert claimstore;
        Case claims = [
            SELECT Id, cel_ccare_ASQ_P2_calculated__c, cel_ccare_client_proposed_price_P3_local__c
            FROM Case
            WHERE cel_ccare_change_request__c = TRUE
        ];
        system.assertEquals(
            claims.cel_ccare_client_proposed_price_P3_local__c,
            claims.cel_ccare_ASQ_P2_calculated__c,
            'both values should be equals '
        );
        Case claims1 = [
            SELECT Id, cel_ccare_store_P1_FT0_calculated__c, cel_ccare_ASQ_P2_calculated__c, cel_ccare_client_proposed_price_P3_local__c
            FROM Case
            WHERE cel_ccare_change_request__c = FALSE
        ];
        system.assertEquals(
            claims1.cel_ccare_client_proposed_price_P3_local__c,
            claims1.cel_ccare_store_P1_FT0_calculated__c,
            'both values should be equals '
        );
    }
    @isTest
    static void testClosedTaskBasedOnStatus() {
        Test.StartTest();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        User u = new User(
            alias = 'test',
            email = 'testtask@celine.fr',
            cel_UserCube_ID__c = 'testtask',
            emailencodingkey = 'UTF-8',
            lastname = 'testclosedtask',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP'
        );
        insert u;
        Case aCaseCLDTC = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLDTC',
            cel_ccare_claim_source__c = sourceWH.Id,
            Ownerid = u.id
        );
        insert aCaseCLDTC;
        insert product;

        aCaseCLDTC.cel_product__c = product.id;
        update aCaseCLDTC;
        Case claim = [SELECT Id, cel_product__c, cel_ccare_claim_status__c, (SELECT id, subject, cel_Activity_Status__c FROM tasks) FROM Case];
        System.assertEquals(claim.tasks.size(), 2, '2 task should be created');
        System.assertEquals(claim.cel_ccare_claim_status__c, 'CLAAT', 'Both Status should be equals for ASQ Assessment');
        System.assertEquals('DONE', claim.tasks.get(0).cel_Activity_Status__c, 'Claim task should be closed !!!');
        Test.StopTest();
    }
    @isTest
    static void exclusionEmailCELINETest() {
        List<Account> accounts = new List<Account>();
        List<Case> cases = new List<Case>();
        Test.StartTest();
        Account aStore = new Account(
            recordtypeid = CEL_Constants.storeRtID, name = 'account 1 test', cel_store_code_Y2__c = 'FRS01', 
            cel_store_status__c = 'Open',
            cel_is_VOC_active__c = false, 
            cel_c_care_email_active__c = true,
            cel_store_distribution_channel__c ='RETAIL'            
        );
        accounts.add(aStore);
        Account anAccount1 = new Account(
            recordtypeid = CEL_Constants.peronAccountRtID,
            LastName = 'Celine to failed',
            cel_addr_1_country__c ='USA', 
            cel_FLEN_Active__c = false, 
            cel_email_validity__c = true,
            cel_do_not_email__c =true,
            cel_PersonEmail__c = 'test@celine.com',
            cel_customer_main_store__c = 'AE005'
        );
        accounts.add(anAccount1);
        Account anAccount2 = new Account(
            recordtypeid = CEL_Constants.peronAccountRtID,
            LastName = 'Celine to SUccESS',
            cel_addr_1_country__c ='USA', 
            cel_FLEN_Active__c = false,
            cel_email_validity__c = true,
            cel_do_not_email__c =true,
            cel_PersonEmail__c = 'test@outlook.com',
            cel_customer_main_store__c = 'AE005'
        );
        accounts.add(anAccount2);
        insert accounts;
        Case claimWithEmailCELINE = new Case(
            AccountId = anAccount1.Id,
            recordtypeid = CEL_Constants.caseCCareID, 
            cel_ccare_claim_source__c = aStore.Id, 
            cel_ccare_client_email__c = 'test@celine.com',
            Origin = 'CLI',
            cel_ccare_request_type__c = 'RPR',
            cel_ccare_claim_status__c ='CLTBA'
        );
        cases.add(claimWithEmailCELINE);
        Case claimWithEmailTest = new Case(
            AccountId = anAccount2.Id,
           recordtypeid = CEL_Constants.caseCCareID, 
            cel_ccare_claim_source__c = aStore.Id, 
            cel_ccare_client_email__c = 'test@outlook.com',
            Origin = 'CLI',
            cel_ccare_request_type__c = 'RPR',
            cel_ccare_claim_status__c ='CLTBA'
        );
        cases.add(claimWithEmailTest);
        insert cases;
        List<Id> casesIds = new List<Id>();
        List<Case> casesToClose = [SELECT Id,cel_ccare_claim_status__c from Case where Origin = 'CLI'] ; 
        for (Case c : casesToClose) {
            c.cel_ccare_claim_status__c = 'CLCCC';
            casesIds.add(c.Id);
        }
        update casesToClose;
        Test.StopTest();
        List<cel_email_tracking__c> emailTrack = [
            SELECT Id 
            FROM cel_email_tracking__c 
            WHERE cel_case_id__c IN :casesIds AND cel_template__c = 'TEMPLATE_DUE_AFTER_SALES'];
        System.assertEquals(1, emailTrack.size(), 'The emailTrack list should contain one element');
    }

    @isTest
    static void updateCaseCGIDMouvementToBeIssuedToClaimClosedTest() {
        Test.StartTest();
        List<Case> caseList = new List<Case>();
        Case claim = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CMTBI',cel_ccare_claim_source__c = sourceStore.Id);
        Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CMTBI',cel_ccare_claim_source__c = sourceStore.Id);
        caseList.add(claim);
        caseList.add(claim1);
        insert caseList;
        claim.cel_ccare_quality_voucher_number__c = '1218955';
        claim.cel_ccare_cegid_movement_date__c = Date.today();

        claim1.cel_ccare_des_number__c = '12189575';
        claim1.cel_ccare_cegid_movement_date__c = Date.today();

        update caseList;
        List<Case> claims = [SELECT Id, cel_ccare_claim_source_Type__c, cel_ccare_claim_status__c FROM Case];
        for (Case c : claims) {
                System.assertEquals('CLCCC', c.cel_ccare_claim_status__c, 'Both status should be equals for Claim Closed');
            }
        Test.StopTest();
    }

    @isTest
    static void testClosedTaskBasedOnSKUProd() {
        Test.StartTest();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        User u = new User(
            alias = 'test',
            email = 'testtask@celine.fr',
            cel_UserCube_ID__c = 'testtask',
            emailencodingkey = 'UTF-8',
            lastname = 'testclosedtask',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP'
        );
        insert u;
        List<Product2> products = new List<Product2>();
        Product2 aProduct = new Product2(Name = 'Abandoned product', cel_id_sku__c = 'SKUX0001', cel_color_gen_code__c = 'SKUX0001.C1');
        Product2 aProduct2 = new Product2(Name = 'Abandoned product2', cel_id_sku__c = 'SKUX0002', cel_color_gen_code__c = 'SKUX0002.C1');
        products.add(aProduct);
        products.add(aProduct2);
        insert products;
        List<Case> cases = new List<Case>();
        Case aCaseRIS1 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLDTC',
            cel_ccare_claim_source__c = sourceWH.Id,
            cel_ccare_request_type__c = 'RIS',
            cel_product__c = aProduct2.Id,
            Ownerid = u.id
        );
        cases.add(aCaseRIS1);
        Case aCaseRIS2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLDTC',
            cel_ccare_claim_source__c = sourceWH.Id,
            cel_ccare_request_type__c = 'RIS',
            Ownerid = u.id
        );
        cases.add(aCaseRIS2);
        insert cases;
        aCaseRIS2.cel_product__c = aProduct.Id;
        update aCaseRIS2;
        List<Case> claims = [SELECT Id, cel_ccare_claim_status__c, cel_ccare_claim_product_SKU__c,cel_ccare_claim_closing_date__c FROM Case];
        for (Case claim : claims) {
            System.assertEquals(claim.cel_ccare_claim_status__c, 'CLCCC', 'Case must be closed !');
            System.assertNotEquals(null, claim.cel_ccare_claim_product_SKU__c, 'cel_ccare_claim_product_SKU__c must not be empty !');
            System.assertEquals(date.today(), claim.cel_ccare_claim_closing_date__c, 'cel_ccare_claim_closing_date__c must be today s date  !');
        }
        Test.StopTest();
    }
	@isTest
    static void testClosingTasks() {
		List<Case> cases = new List<Case>();
		List<Case> casesToClose = new List<Case>();
		Test.StartTest();
		Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLSRC');
		Case claim2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'SPPA');
		Case claim3 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CNFAA', cel_ccare_request_type__c = 'CNE');
		cases.add(claim1);
		cases.add(claim2);
		cases.add(claim3);
		insert cases;
        claim2.cel_ccare_claim_status__c = 'SPPA';
        update claim2;
		claim3.cel_ccare_claim_status__c = 'CNFAA';
        update claim3;
		claim1.cel_ccare_claim_status__c = 'CLCCC';
		claim2.cel_ccare_claim_status__c = 'CLCCC';
		claim3.cel_ccare_claim_status__c = 'CLCCC';
		casesToClose.add(claim1);
		casesToClose.add(claim2);
		casesToClose.add(claim3);
		update casesToClose;
		List<Task> tasksRelatedToclaim1 = [SELECT id, cel_Activity_status__c, Status FROM TASK WHERE cel_ccare_case__c = :claim1.Id];
		List<Task> tasksRelatedToclaim2 = [SELECT id, cel_Activity_status__c, Status FROM TASK WHERE cel_ccare_case__c = :claim2.Id];
		List<Task> tasksRelatedToclaim3 = [SELECT id, cel_Activity_status__c, Status FROM TASK WHERE cel_ccare_case__c = :claim3.Id];
        for (Task atask : tasksRelatedToclaim1) {
             System.assertEquals('DONE', atask.cel_Activity_status__c, 'Task must be done!');
			 System.assertEquals('CLOSED', atask.Status, 'Task must be Closed!');
        }
		for (Task atask : tasksRelatedToclaim2) {
             System.assertEquals('DONE', atask.cel_Activity_status__c, 'Task must be done!');
			 System.assertEquals('CLOSED', atask.Status, 'Task must be Closed!');
        }
		for (Task atask : tasksRelatedToclaim3) {
             System.assertEquals('DONE', atask.cel_Activity_status__c, 'Task must be done!');
			 System.assertEquals('CLOSED', atask.Status, 'Task must be Closed!');
        }
        Test.StopTest();
    }
}