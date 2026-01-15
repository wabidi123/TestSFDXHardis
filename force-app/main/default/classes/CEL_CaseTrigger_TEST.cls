@isTest
public class CEL_CaseTrigger_TEST {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;
    static ID caseClaimRtID = CEL_Constants.caseClaimRtID;
    static ID caseCaseRtID = CEL_Constants.caseCaseRtID;
    
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            // Create Accounts with Cases  Claim
            List<Account> getAccountWithCasesClaim = Cel_DataFactoryForTests.createAccountsWithCasesClaim(2, 3);
            // Create Accounts with Cases
            List<Account> getAccountWithCases = Cel_DataFactoryForTests.createAccountsWithCases(2, 3);
        }
    }

    @isTest
    static void testingCaseInsert() {
        Map<ID, Account> mapAccounts = new Map<ID, Account>([SELECT ID, cel_Last_interaction_Date__c, cel_last_outreach_date__c FROM Account]);
        Map<ID, Case> insertedCases = new Map<ID, Case>(
            [SELECT id, CreatedDate, LastModifiedDate, AccountId FROM case WHERE AccountId IN :mapAccounts.keySet() AND RecordTypeID = :caseCaseRtID]
        );
        List<individual> ListIndivuals = new List<individual>(
            [SELECT Id, cel_case__c, cel_start_date_consentment__c FROM individual WHERE cel_case__c IN :insertedCases.keySet()]
        );
        for (case cases : insertedCases.values()) {
            System.assertNotEquals(
                mapAccounts.get(cases.AccountId).cel_last_outreach_date__c,
                cases.CreatedDate.date(),
                'Last outreach date must be equal to Shared Date of Whishlist'
            );
            for (individual ind : ListIndivuals) {
                if (cases.ID == ind.cel_case__c) {
                    System.assertEquals(cases.LastModifiedDate.date(), ind.cel_start_date_consentment__c.date());
                }
            }
        }
    }

    @isTest
    static void testingCaseClaimInsert() {
        Map<ID, Account> mapAccounts = new Map<ID, Account>([SELECT ID, cel_Last_interaction_Date__c, cel_last_outreach_date__c FROM Account]);

        Map<ID, Case> insertedCases = new Map<ID, Case>(
            [
                SELECT id, cel_FirstName__c, CreatedDate, AccountId, LastModifiedDate
                FROM case
                WHERE AccountId IN :mapAccounts.keySet() AND (RecordTypeID = :caseClaimRtID OR RecordTypeID = :CEL_Constants.caseCSCId)
            ]
        );

        List<individual> ListIndivuals = new List<individual>(
            [SELECT Id, cel_case__c, cel_start_date_consentment__c FROM individual WHERE cel_case__c IN :insertedCases.keySet()]
        );
        for (case cases : insertedCases.values()) {
            if (cases.cel_FirstName__c == 'test Date') {
                System.assertEquals(
                    mapAccounts.get(cases.AccountId).cel_last_outreach_date__c,
                    cases.CreatedDate.date(),
                    'Last outreach date must be equal to Shared Date of Whishlist'
                );
            }
            for (individual ind : ListIndivuals) {
                if (cases.ID == ind.cel_case__c) {
                    System.assertEquals(cases.LastModifiedDate.date(), ind.cel_start_date_consentment__c.date());
                }
            }
        }
    }

    @isTest
    static void testingCaseUpdate() {
        Map<ID, Account> mapAccounts = new Map<ID, Account>([SELECT ID FROM Account WHERE lastName LIKE '%Account%']);
        // Get inserted Transactions from Data initialisation
        Map<ID, case> insertedCase = new Map<ID, case>(
            [SELECT id, LastModifiedDate FROM case WHERE AccountId IN :mapAccounts.keySet() AND RecordTypeID = :caseCaseRtID]
        );

        Test.startTest();
        // Perform test

        for (case cases : insertedCase.values()) {
            cases.Priority = 'High';
        }

        update insertedCase.values();

        // Get inserted individuals from Transactions Trigger after case update
        List<individual> ListIndivuals = new List<individual>(
            [SELECT Id, cel_case__c, cel_start_date_consentment__c FROM individual WHERE Cel_case__c IN :insertedCase.keySet()]
        );

        List<Case> ListCaseUpdated = new List<Case>([SELECT id, LastModifiedDate FROM case WHERE ID IN :insertedCase.keySet()]);

        Test.stopTest();

        for (Case Cases : ListCaseUpdated) {
            for (individual ind : ListIndivuals) {
                if (cases.ID == ind.cel_case__c) {
                    System.assertEquals(Cases.LastModifiedDate.date(), ind.cel_start_date_consentment__c.date());
                }
            }
        }
    }

    @isTest
    static void testingCaseClaimUpdate() {
        Map<ID, Account> mapAccounts = new Map<ID, Account>([SELECT ID FROM Account WHERE lastName LIKE '%Account%']);
        // Get inserted Transactions from Data initialisation
        Map<ID, case> insertedCase = new Map<ID, case>(
            [SELECT id, LastModifiedDate FROM case WHERE AccountId IN :mapAccounts.keySet() AND RecordTypeID = :caseClaimRtID]
        );

        Test.startTest();
        // Perform test

        for (case cases : insertedCase.values()) {
            cases.Priority = 'High';
        }

        update insertedCase.values();

        // Get inserted individuals from Transactions Trigger
        List<individual> ListIndivuals = new List<individual>(
            [SELECT Id, cel_case__c, cel_start_date_consentment__c FROM individual WHERE Cel_case__c IN :insertedCase.keySet()]
        );

        List<Case> ListCaseUpdated = new List<Case>([SELECT id, LastModifiedDate FROM case WHERE ID IN :insertedCase.keySet()]);

        Test.stopTest();

        for (Case Cases : ListCaseUpdated) {
            for (individual ind : ListIndivuals) {
                if (cases.ID == ind.cel_case__c) {
                    System.assertEquals(Cases.LastModifiedDate.date(), ind.cel_start_date_consentment__c.date());
                }
            }
        }
    }
    @isTest
    static void testgetDueFeedbackCases() {
        Test.startTest();
        Account testStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'YTS01',
            cel_store_code_Y2__c = 'YTS01',
            cel_store_status__c = 'Open',
            cel_addr_1_country__c ='FRA',
            cel_c_care_email_active__c= true,
            cel_store_distribution_channel__c = 'RETAIL'
        );
        insert testStore;
        Account testAccount = new Account(
            LastName = 'Test',
            cel_ext_account_id__c = 'b',
            cel_PersonEmail__c='test@test.com',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_customer_main_store__c ='FRS01',
            cel_do_not_email__c = true,
            cel_FLEN_Active__c = false,
            cel_email_validity__c = true,
            Salutation='M',
            cel_segmentation__c='VIC'
        );
        insert testAccount;
        Product2 product = new Product2(Name = 'lunettes');
        insert product;
        Case aCase = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_client_email__c ='test@test.com',
            cel_ccare_request_type__c = 'RPR',
            cel_ccare_claim_source__c = testStore.Id,
            AccountId = testAccount.Id,
            Origin ='CLI',
            cel_product__c = product.id
        );
        insert aCase;
        aCase.cel_ccare_claim_status__c= 'CLCCC' ;
        update aCase;
        Test.stopTest();
        List<cel_email_tracking__c> insertedAfterSalesEmailTracking = [SELECT Id,cel_template__c,cel_external_id__c FROM cel_email_tracking__c WHERE cel_template__c ='TEMPLATE_DUE_AFTER_SALES'];
        System.assertEquals(1,insertedAfterSalesEmailTracking.size(),'An after sales email tracking must be created !');
    }
    @isTest
    static void testingCloseCase() {
           Test.startTest();
           Product2 prod = new Product2(Name = 'Abandoned product', cel_id_sku__c = 'SKUX0001', cel_color_gen_code__c = 'SKUX0001.C1');
           insert prod;
           Account testStore = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'StoreTest', cel_store_code_Y2__c = 'YTS01');
           insert testStore;
           Case aCase = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_source__c = testStore.Id,
            Origin = 'CLI',
            cel_ccare_request_type__c='RIS',
            cel_product__c = prod.Id
        );
        insert aCase;
        Test.stopTest();
        Case claim=[select id,cel_ccare_claim_closing_date__c,cel_ccare_claim_status__c From Case WHERE cel_ccare_request_type__c='RIS'];
        System.assertEquals('CLCCC',claim.cel_ccare_claim_status__c,'Claim should be closed');
        System.assertEquals(claim.cel_ccare_claim_closing_date__c, date.today(), 'Both dates should be equals');
    }
    @isTest
    static void finalDeliveryAdressTest() {
        Account testStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'StoreTest',
        	cel_addr_1_line_1__c = '13',
        	cel_addr_1_line_2__c = 'Av. Montaigne',
        	cel_addr_1_line_3__c = 'Store',
        	cel_addr_1_city__c = 'Paris');
        insert testStore;
        Account testMaster = new Account(
            LastName = 'MasterTest',
            cel_ext_account_id__c = 'TestAddress',
            cel_PersonEmail__c='test@test.com',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_addr_2_line_1__c = '73',
            cel_addr_2_line_2__c = 'Av. Montaigne',
            cel_addr_2_line_3__c = 'Fix',
            cel_addr_2_region__c = 'Île-de-France',
            cel_addr_2_city__c= 'Paris',
            cel_addr_2_zipcode__c= '75008',
            cel_addr_2_country__c = 'FRA'
        );
        insert testMaster;
        Test.startTest();
        Case aCase = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_source__c = testStore.Id,
            Origin = 'CLI',
            cel_final_delivery_addr__c = testMaster.Id
        );
        insert aCase;
        Case aCase2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_source__c = testStore.Id,
            Origin = 'CLI',
            cel_final_delivery_addr__c = testStore.Id
        );
        insert aCase2;
        Test.stopTest();
        List<Case> claims=[select id, cel_repair_sp_delivery_addr__c, cel_final_delivery_addr__r.LastName From Case WHERE Origin = 'CLI'];
        for (Case claim : claims) {
            if (claim.cel_final_delivery_addr__r.LastName == 'MasterTest'){
                System.assertEquals(null, claim.cel_repair_sp_delivery_addr__c, 'Person account must be excluded !');
            } else {
                System.assertEquals('13, Av. Montaigne, Store, Paris', claim.cel_repair_sp_delivery_addr__c, 'The two adresse must be the same !');
            }
        }
    }
}