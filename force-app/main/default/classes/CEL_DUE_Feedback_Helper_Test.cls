@isTest
public class CEL_DUE_Feedback_Helper_Test {
    @TestSetup
    static void setup() {
        Account testStore = new Account(RecordTypeId = CEL_Constants.storeRtID, name = 'YTS01', cel_store_code_Y2__c = 'YTS01');
        insert testStore;
        Account testAccount = new Account(
            LastName = 'Test',
            cel_ext_account_id__c = 'b',
            cel_PersonEmail__c = 'test@test.com',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_customer_main_store__c = 'YTS01',
            Salutation = 'M',
            cel_segmentation__c = 'VIC'
        );
        insert testAccount;
        Account testAccountfailed = new Account(
            LastName = 'Test failed',
            cel_ext_account_id__c = 'failed',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_customer_main_store__c = 'YTS01',
            cel_PersonEmail__c = 'test@test.com',
            Salutation = 'M',
            cel_segmentation__c = 'VIC'
        );
        insert testAccountfailed;
        Product2 aProduct = new Product2(Name = 'Abandoned product', cel_id_sku__c = 'SKUX0001', cel_color_gen_code__c = 'SKUX0001.C1');
        insert aProduct;
        cel_Transaction__c testTransaction = new cel_Transaction__c(
            cel_AccountId__c = testAccount.Id,
            cel_store__c = testStore.Id,
            cel_transaction_accounting_date__c = Date.today(),
            recordTypeId = CEL_Constants.salesMovementRtID,
            cel_transaction_type__c = 'SAM'
        );
        insert testTransaction;
        cel_Transaction_Line__c aTransactionLine = new cel_Transaction_Line__c(
            Name = 'aTransLine',
            cel_transaction__c = testTransaction.id,
            cel_Product2Id__c = aProduct.id
        );
        insert aTransactionLine;
        cel_Transaction__c testTransactionfailed = new cel_Transaction__c(
            cel_AccountId__c = testAccountfailed.Id,
            cel_store__c = testStore.Id,
            cel_transaction_accounting_date__c = Date.today(),
            recordTypeId = CEL_Constants.salesMovementRtID,
            cel_transaction_type__c = 'SAM'
        );
        insert testTransactionfailed;
        cel_Transaction_Line__c aTransactionLine2 = new cel_Transaction_Line__c(
            Name = 'aTransLine',
            cel_transaction__c = testTransactionfailed.id,
            cel_Product2Id__c = aProduct.id
        );
        insert aTransactionLine2;
        Case aCase = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_source__c = testStore.Id,
            AccountId = testAccount.Id,
            Origin = 'CLI'
        );
        insert aCase;
    }
    @isTest
    static void testcreateDUEFeedback() {
        Set<Case> cases = new Set<Case>();
        Set<cel_Transaction__c> transactions = new Set<cel_Transaction__c>();
        cel_Transaction__c aTransaction = [
            SELECT
                Id,
                RecordTypeId,
                cel_store__c,
                cel_AccountId__c,
                cel_AccountId__r.PersonContactId,
                cel_AccountId__r.OwnerId,
                cel_transaction_type__c,
                CreatedDate,
           		cel_store__r.cel_store_code_Y2__c,
                cel_transaction_number__c,
                cel_fulfillment_type__c,
                cel_is_distant_sale__c,
                (
                    SELECT
                        Id,
                        cel_id_sku__c,
                        cel_product_activity_name__c,
                        cel_Product2Id__r.cel_color_gen_name__c,
                        cel_Product2Id__r.cel_sub_activity_name__c,
                        cel_sale_associate__r.Name,
                        cel_sale_associate__r.cel_ext_sale_associate_code__c
                    FROM Transactions_Line__r
                )
            FROM cel_Transaction__c
            WHERE cel_transaction_type__c = 'SAM'
            LIMIT 1
        ];
        Case aCase = [SELECT Id, cel_ccare_claim_source__c, AccountId, Account.PersonContactId, Origin, cel_ccare_claim_source__r.cel_store_code_Y2__c FROM Case WHERE Origin = 'CLI' LIMIT 1];
        transactions.add(aTransaction);
        cases.add(aCase);
        Test.startTest();
        CEL_DUE_Feedback_Helper.createRetailEmailTracking(transactions);
        CEL_DUE_Feedback_Helper.createAfterSaleEmailTracking(cases);
        Test.stopTest();
        cel_email_tracking__c insertedRetailEmailTracking = [
            SELECT Id, cel_template__c, cel_external_id__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'TEMPLATE_DUE_RETAIL'
            LIMIT 1
        ];
        cel_email_tracking__c insertedAfterSalesEmailTracking = [
            SELECT Id, cel_template__c, cel_external_id__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'TEMPLATE_DUE_AFTER_SALES'
            LIMIT 1
        ];
        System.assertEquals('TEMPLATE_DUE_RETAIL', insertedRetailEmailTracking.cel_template__c, 'A retail email tracking must be created !');
        System.assertEquals(
            'TEMPLATE_DUE_AFTER_SALES',
            insertedAfterSalesEmailTracking.cel_template__c,
            'An after sales email tracking must be created !'
        );
        System.assertequals(
            String.join(new List<String>{ (String) aTransaction.Id, 'TEMPLATE_DUE_RETAIL' }, '_'),
            insertedRetailEmailTracking.cel_external_id__c,
            'External Id should be equal to TransactionID_TEMPLATE_DUE_RETAIL!!!'
        );
        System.assertequals(
            String.join(new List<String>{ (String) aCase.Id, 'TEMPLATE_DUE_AFTER_SALES' }, '_'),
            insertedAfterSalesEmailTracking.cel_external_id__c,
            'External Id should be equal to CaseID_TEMPLATE_DUE_AFTER_SALES!!!'
        );
    }
    @isTest
    static void TestUpdateEmailTrackStatus() {
        Set<Case> cases = new Set<Case>();
        Set<cel_Transaction__c> transactions = new Set<cel_Transaction__c>();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_OK'));
        cel_Transaction__c aTransaction = [
            SELECT
                Id,
                RecordTypeId,
                cel_store__c,
                cel_AccountId__c,
                cel_AccountId__r.PersonContactId,
                cel_AccountId__r.OwnerId,
                cel_transaction_type__c,
                CreatedDate,
                cel_transaction_number__c,
                cel_fulfillment_type__c,
                cel_is_distant_sale__c,
                cel_store__r.cel_store_code_Y2__c,
                (
                    SELECT
                        Id,
                        cel_id_sku__c,
                        cel_product_activity_name__c,
                        cel_Product2Id__r.cel_color_gen_name__c,
                        cel_Product2Id__r.cel_sub_activity_name__c,
                        cel_sale_associate__r.Name,
                        cel_sale_associate__r.cel_ext_sale_associate_code__c
                    FROM Transactions_Line__r
                )
            FROM cel_Transaction__c
            WHERE cel_transaction_type__c = 'SAM'
            LIMIT 1
        ];
        Case aCase = [SELECT Id, cel_ccare_claim_source__c, AccountId, Account.PersonContactId, Origin, cel_ccare_claim_source__r.cel_store_code_Y2__c FROM Case WHERE Origin = 'CLI' LIMIT 1];
        transactions.add(aTransaction);
        cases.add(aCase);
        CEL_DUE_Feedback_Helper.createRetailEmailTracking(transactions);
        CEL_DUE_Feedback_Helper.createAfterSaleEmailTracking(cases);
        List<cel_email_tracking__c> emailTracks = [
            SELECT
                Id,
                RecordTypeId,
                cel_error_description__c,
                cel_case_id__c,
                cel_case_id__r.CaseNumber,
                cel_case_id__r.cel_ccare_product_name__c,
                cel_case_id__r.cel_ccare_claim_product_SKU__c,
                cel_case_id__r.cel_product__r.cel_activity_name__c,
                cel_case_id__r.cel_ccare_cap_P3_calculated__c,
                cel_case_id__r.cel_ccare_claim_creation_date__c,
                cel_case_id__r.cel_ccare_claim_closing_date__c,
                cel_case_id__r.cel_ccare_client_email__c,
                cel_case_id__r.CreatedBy.Name,
                cel_case_id__r.CreatedBy.cel_CEGID_Retail_User_Code__c,
                cel_case_id__r.CreatedDate,
                cel_case_id__r.AccountId,
                cel_transaction_id__c,
                cel_case_id__r.Description,
                cel_account__c,
                cel_contact__c,
                cel_contact__r.Name,
                cel_account__r.Salutation,
                cel_account__r.Owner.Name,
                cel_account__r.PersonMobilePhone,
                cel_account__r.cel_prefered_communication_language__c,
                cel_account__r.cel_nationality__c,
                cel_account__r.cel_segmentation__c,
                cel_account__r.cel_ext_account_id__c,
                cel_account__r.cel_PersonEmail__c,
                cel_store__c,
                cel_store__r.cel_store_code_Y2__c,
                cel_store__r.cel_addr_1_country__c,
                cel_store__r.Name,
                cel_store__r.cel_hierarchy_region__c,
                cel_external_id__c,
                cel_template__c,
                cel_status__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'TEMPLATE_DUE_RETAIL' OR cel_template__c = 'TEMPLATE_DUE_AFTER_SALES'
        ];
        Test.startTest();
        CEL_DUE_Feedback_Helper.updateEmailTrackStatus(emailTracks);
        Test.stopTest();
        cel_email_tracking__c emailTrackA = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c, cel_transaction_id__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'TEMPLATE_DUE_RETAIL'
        ];
        cel_email_tracking__c emailTrackB = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c, cel_transaction_id__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'TEMPLATE_DUE_AFTER_SALES'
        ];
        System.assertequals('NEW', emailTrackA.cel_status__c, 'Status for retail email tracking should be NEW !!!');
        System.assertequals('NEW', emailTrackB.cel_status__c, 'Status for after sales email tracking should be NEW !!!');
    }
    @isTest
    static void testKOResponse() {
        Set<cel_Transaction__c> transactions = new Set<cel_Transaction__c>();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_KO', 400));
        Test.startTest();
        Account testAccountFailed = [SELECT Id, LastName FROM Account WHERE LastName = 'Test failed'];
        cel_Transaction__c aTransaction = [
            SELECT
                Id,
                RecordTypeId,
                cel_store__c,
                cel_AccountId__c,
                cel_AccountId__r.PersonContactId,
                cel_AccountId__r.OwnerId,
                cel_transaction_type__c,
                CreatedDate,
                cel_transaction_number__c,
           		cel_store__r.cel_store_code_Y2__c,
                cel_fulfillment_type__c,
                cel_is_distant_sale__c,
                (
                    SELECT
                        Id,
                        cel_id_sku__c,
                        cel_product_activity_name__c,
                        cel_Product2Id__r.cel_color_gen_name__c,
                        cel_Product2Id__r.cel_sub_activity_name__c,
                        cel_sale_associate__r.Name,
                        cel_sale_associate__r.cel_ext_sale_associate_code__c
                    FROM Transactions_Line__r
                )
            FROM cel_Transaction__c
            WHERE cel_AccountId__c = :testAccountFailed.Id
            LIMIT 1
        ];
        transactions.add(aTransaction);
        CEL_DUE_Feedback_Helper.createRetailEmailTracking(transactions);
        List<cel_email_tracking__c> emailTracks = [
            SELECT
                Id,
                RecordTypeId,
                cel_error_description__c,
                cel_case_id__c,
                cel_case_id__r.CaseNumber,
                cel_case_id__r.cel_ccare_product_name__c,
                cel_case_id__r.cel_ccare_claim_product_SKU__c,
                cel_case_id__r.cel_product__r.cel_activity_name__c,
                cel_case_id__r.cel_ccare_cap_P3_calculated__c,
                cel_case_id__r.cel_ccare_claim_creation_date__c,
                cel_case_id__r.cel_ccare_claim_closing_date__c,
                cel_case_id__r.cel_ccare_client_email__c,
                cel_transaction_id__c,
                cel_case_id__r.Description,
                cel_case_id__r.CreatedBy.Name,
                cel_case_id__r.CreatedBy.cel_CEGID_Retail_User_Code__c,
                cel_case_id__r.CreatedDate,
                cel_account__c,
                cel_contact__c,
                cel_contact__r.Name,
                cel_account__r.Salutation,
                cel_account__r.cel_prefered_communication_language__c,
                cel_account__r.cel_nationality__c,
                cel_account__r.cel_segmentation__c,
                cel_account__r.cel_ext_account_id__c,
                cel_account__r.cel_PersonEmail__c,
                cel_account__r.Owner.Name,
                cel_account__r.PersonMobilePhone,
                cel_store__c,
                cel_store__r.cel_store_code_Y2__c,
                cel_store__r.cel_addr_1_country__c,
                cel_store__r.Name,
                cel_store__r.cel_hierarchy_region__c,
                cel_external_id__c,
                cel_template__c,
                cel_status__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'TEMPLATE_DUE_RETAIL'
        ];
        CEL_DUE_Feedback_Helper.updateEmailTrackStatus(emailTracks);
        Test.stopTest();
        cel_email_tracking__c emailTrackA = [
            SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c, cel_status__c, cel_transaction_id__c
            FROM cel_email_tracking__c
            WHERE cel_template__c = 'TEMPLATE_DUE_RETAIL'
        ];
        System.assertequals('ERROR', emailTrackA.cel_status__c, 'Status for retail email tracking should be ERROR !!!');
    }
}