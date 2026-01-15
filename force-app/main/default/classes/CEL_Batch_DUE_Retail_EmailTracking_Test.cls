@istest
public class CEL_Batch_DUE_Retail_EmailTracking_Test {
    @isTest
    static void testBatchRetail() {
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_OK'));
        List<Account> accounts = new List<Account>();
        List<cel_transaction__c> transactions = new List<cel_transaction__c>();
        List<cel_Transaction_Line__c> transactionLines = new List<cel_Transaction_Line__c>();
        Account aStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'StoreTest',
            cel_store_code_Y2__c = 'YTS01',
            cel_addr_1_country__c = 'FRA',
            cel_store_status__c = 'Open',
            cel_store_commercial_zone__c = 'EUR',
            cel_store_distribution_channel__c ='RETAIL'
        );
        accounts.add(aStore);
        Account anAccount = new Account(
            LastName = 'Test',
            cel_discount_reason__c = NULL,
            cel_ext_account_id__c = 'EXTRetail',
            cel_PersonEmail__c = 'test@test.com',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_customer_main_store__c = 'FRS01',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            Salutation = 'M',
            cel_segmentation__c = 'VIC',
            cel_addr_1_country__c = 'USA',
            cel_store_status__c = 'Future',
            cel_is_VOC_active__c = false
        );
        accounts.add(anAccount);
        //add an account with a person email containing @celine 
        Account anAccount2 = new Account(
            LastName = 'Test',
            cel_ext_account_id__c = 'EXTRetail1',
            cel_PersonEmail__c = 'test@celine.com',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_customer_main_store__c = 'FRS01',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            Salutation = 'M',
            cel_segmentation__c = 'VIC',
            cel_addr_1_country__c = 'USA',
            cel_store_status__c = 'Future',
            cel_is_VOC_active__c = false
        );
        accounts.add(anAccount2);
        insert accounts;
        cel_transaction__c aTransaction = new cel_transaction__c(
            recordTypeId = CEL_Constants.salesMovementRtID,
            cel_store__c = aStore.id,
            cel_AccountId__c = anAccount.id,
            cel_transaction_type__c = 'SAM',
            cel_transaction_real_date__c = date.Today().addDays(-1),
            cel_transaction_accounting_date__c = date.Today().addDays(-2),
            cel_is_distant_sale__c = FALSE
        );
        transactions.add(aTransaction);
        cel_transaction__c aTransaction2 = new cel_transaction__c(
            recordTypeId = CEL_Constants.salesMovementRtID,
            cel_store__c = aStore.id,
            cel_AccountId__c = anAccount2.id,
            cel_transaction_type__c = 'SAM',
            cel_transaction_real_date__c = date.Today().addDays(-1),
            cel_transaction_accounting_date__c = date.Today().addDays(-2),
            cel_is_distant_sale__c = FALSE
        );
        transactions.add(aTransaction2);
        insert transactions;
        Test.setCreatedDate(aTransaction.Id, Date.today().addDays(-1));
        Test.setCreatedDate(aTransaction2.Id, Date.today().addDays(-1));
        cel_Transaction_Line__c aTransactionLine = new cel_Transaction_Line__c(
            Name = 'TestDUEEmail',
            cel_transaction__c = aTransaction.id,
            cel_net_value_local_tax_inc_eur__c = 100
        );
        transactionLines.add(aTransactionLine);
        cel_Transaction_Line__c aTransactionLine2 = new cel_Transaction_Line__c(
            Name = 'TestDUEEmailCELINE',
            cel_transaction__c = aTransaction2.id,
            cel_net_value_local_tax_inc_eur__c = 100
        );
        transactionLines.add(aTransactionLine2);
        insert transactionLines;
        Test.setCreatedDate(aTransactionLine.Id, Date.today().addDays(-1));
        Test.setCreatedDate(aTransactionLine2.Id, Date.today().addDays(-1));
        Test.startTest();
        database.executeBatch(new CEL_Batch_DUE_Retail_EmailTracking());
        Test.stopTest();
        List<cel_email_tracking__c> CreatedEmailTracking = [SELECT Id, cel_template__c, cel_external_id__c FROM cel_email_tracking__c];
        System.assertEquals(1, CreatedEmailTracking.size(), 'A Retail email tracking must be created !');
        System.assertEquals('TEMPLATE_DUE_RETAIL', CreatedEmailTracking.get(0).cel_template__c, 'Template should be equal TEMPLATE_DUE_RETAIL !');
    }


    @isTest
    static void testBatchRemote() {
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_OK'));
        List<Account> accounts = new List<Account>();
        List<cel_transaction__c> transactions = new List<cel_transaction__c>();
        List<cel_Transaction_Line__c> transactionLines = new List<cel_Transaction_Line__c>();
        Account aStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'StoreTest1',
            cel_store_code_Y2__c = 'FR001',
            cel_addr_1_country__c = 'FRA',
            cel_store_status__c = 'Open',
            cel_store_type_yext__c = 'DEPARTMENT_STORE',
            cel_store_commercial_zone__c = 'EUR',
            cel_store_distribution_channel__c ='RETAIL'
        );
        accounts.add(aStore);
        Account anAccount = new Account(
            LastName = 'Test',
            cel_ext_account_id__c = 'EXTRemote',
            cel_PersonEmail__c = 'test1@test.com',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_customer_main_store__c = 'FRS01',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            Salutation = 'M',
            cel_segmentation__c = 'VIC',
            cel_addr_1_country__c = 'USA'
        );
        accounts.add(anAccount);
        //add an account with a person email containing @celine 
        Account anAccount2 = new Account(
            LastName = 'Test',
            cel_ext_account_id__c = 'EXTRetail1',
            cel_PersonEmail__c = 'test@celine.com',
            recordTypeId = CEL_Constants.peronAccountRtID,
            cel_customer_main_store__c = 'FRS01',
            cel_do_not_email__c = true,
            cel_email_validity__c = true,
            cel_FLEN_Active__c = false,
            Salutation = 'M',
            cel_segmentation__c = 'VIC',
            cel_addr_1_country__c = 'FRA'
        );
        accounts.add(anAccount2);
        insert accounts;
        cel_transaction__c aTransaction = new cel_transaction__c(
            recordTypeId = CEL_Constants.salesMovementRtID,
            cel_store__c = aStore.id,
            cel_AccountId__c = anAccount.id,
            cel_transaction_type__c = 'SAM',
            cel_transaction_real_date__c = date.Today().addDays(-1),
            cel_transaction_accounting_date__c = date.Today().addDays(-2),
            cel_is_distant_sale__c = true
        );
        transactions.add(aTransaction);
        cel_transaction__c aTransaction2 = new cel_transaction__c(
            recordTypeId = CEL_Constants.salesMovementRtID,
            cel_store__c = aStore.id,
            cel_AccountId__c = anAccount2.id,
            cel_transaction_type__c = 'SAM',
            cel_transaction_real_date__c = date.Today().addDays(-1),
            cel_transaction_accounting_date__c = date.Today().addDays(-2),
            cel_is_distant_sale__c = true
        );
        transactions.add(aTransaction2);
        insert transactions;
        Test.setCreatedDate(aTransaction.Id, Date.today().addDays(-1));
        Test.setCreatedDate(aTransaction2.Id, Date.today().addDays(-1));
        cel_Transaction_Line__c aTransactionLine = new cel_Transaction_Line__c(
            Name = 'TestDUEEmail',
            cel_transaction__c = aTransaction.id,
            cel_net_value_local_tax_inc_eur__c = 100
        );
        transactionLines.add(aTransactionLine);
        cel_Transaction_Line__c aTransactionLine2 = new cel_Transaction_Line__c(
            Name = 'TestDUEEmailCELINE',
            cel_transaction__c = aTransaction2.id,
            cel_net_value_local_tax_inc_eur__c = 100
        );
        transactionLines.add(aTransactionLine2);
        insert transactionLines;
        Test.setCreatedDate(aTransactionLine.Id, Date.today().addDays(-1));
        Test.setCreatedDate(aTransactionLine2.Id, Date.today().addDays(-1));
        Test.startTest();
        database.executeBatch(new CEL_Batch_DUE_Retail_EmailTracking());
        Test.stopTest();
        List<cel_email_tracking__c> CreatedEmailTracking = [SELECT Id, cel_template__c, cel_external_id__c FROM cel_email_tracking__c];
        System.assertEquals(1, CreatedEmailTracking.size(), 'A Remote email tracking must be created !');
        System.assertEquals('TEMPLATE_DUE_REMOTE_PURCHASE', CreatedEmailTracking.get(0).cel_template__c, 'Template should be equal TEMPLATE_DUE_REMOTE_PURCHASE !');
}
        
}