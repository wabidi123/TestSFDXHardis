@IsTest
public class CEL_Batch_DUE_ProspectEmailTrackingTest {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            cel_due_survey__mdt prospectSurvey = [SELECT cel_eligible_stores__c FROM cel_due_survey__mdt WHERE DeveloperName ='cel_prospect_survey' LIMIT 1];
			String storeCode = String.isNotBlank(prospectSurvey.cel_eligible_stores__c) ? prospectSurvey.cel_eligible_stores__c.split(';')[0] : 'FR001';
            String storeCode2 = String.isNotBlank(prospectSurvey.cel_eligible_stores__c)
                ? (prospectSurvey.cel_eligible_stores__c.split(';').size() > 2
                ? prospectSurvey.cel_eligible_stores__c.split(';')[2] : 'FR003')
            : 'FR003';
            String storeCodeCSC = String.isNotBlank(prospectSurvey.cel_eligible_stores__c)
    			? (prospectSurvey.cel_eligible_stores__c.split(';').size() > 1
        		? prospectSurvey.cel_eligible_stores__c.split(';')[1] : 'FR002')
    		: 'FR002';
            String storeCode3 = String.isNotBlank(prospectSurvey.cel_eligible_stores__c)
    			? (prospectSurvey.cel_eligible_stores__c.split(';').size() > 3
        		? prospectSurvey.cel_eligible_stores__c.split(';')[3] : 'KR007')
    		: 'KR007';
            List<Account> customers = new List<Account>();
            List<Account> stores = new List<Account>();
            Account store = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                name = 'storetest',
                cel_store_type_yext__c = 'FSS',
                cel_store_distribution_channel__c = 'RETAIL',
                cel_store_code_Y2__c = storeCode,
                cel_store_status__c = 'Open'
            );
            stores.add(store);
            Account storeDigital = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                name = 'storeDigital',
                cel_store_type_yext__c = 'ECOM_DOMESTIC',
                cel_store_distribution_channel__c = 'DIGITAL',
                cel_store_code_Y2__c = storeCode2,
                cel_store_status__c = 'Open'
            );
            stores.add(storeDIGITAL);
            Account storeCSC = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                name = 'storeCSC',
                cel_store_type_yext__c = 'CSC',
                cel_store_code_Y2__c = storeCodeCSC,
                cel_store_status__c = 'Open'
            );
            stores.add(storeCSC);
            Account storeCN = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                name = 'storeCN',
                cel_store_type_yext__c = 'OUTLET',
                cel_store_distribution_channel__c = 'OUTLET',
                cel_store_code_Y2__c = 'CN001',
                cel_store_status__c = 'Open'
            );
            stores.add(storeCN);
			Account storeAirport = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                name = 'storeAirport',
                cel_store_type_yext__c = 'AIRPORT',
                cel_store_distribution_channel__c = 'RETAIL',
                cel_store_code_Y2__c = storeCode3,
                cel_store_status__c = 'Open'
            );
            stores.add(storeAirport);
            insert stores;
            Account customer1 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO001',
                FirstName = 'TestMaster1',
                LastName = 'TestName1',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = store.Id,
                cel_customer_store_code_creation__c = storeCode
            );
            customers.add(customer1);
            Account customer2 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO002',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = storeCSC.Id,
                cel_customer_store_code_creation__c = storeCodeCSC
            );
            customers.add(customer2);
            Account customer3 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO003',
                FirstName = 'TestMaster3',
                LastName = 'TestName3',
                cel_segmentation__c = 'VIC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = store.Id,
                cel_customer_store_code_creation__c = storeCodeCSC
            );
            customers.add(customer3);
            Account customer4 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO004',
                FirstName = 'TestMaster4',
                LastName = 'TestName4',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'WEB',
                cel_main_store__c = store.Id,
                cel_customer_store_code_creation__c = storeCodeCSC
            );
            customers.add(customer4);
            Account customer5 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO005',
                FirstName = 'TestMaster5',
                LastName = 'TestName5',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = store.Id,
                cel_customer_store_code_creation__c = storeCode
            );
            customers.add(customer5);
            Account customer6 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO006',
                FirstName = 'TestMaster6',
                LastName = 'TestName6',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = storeDigital.Id,
                cel_customer_store_code_creation__c = storeCode2
            );
            customers.add(customer6);
            Account customer7 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO007',
                FirstName = 'TestMaster7',
                LastName = 'TestName7',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = store.Id,
                cel_customer_store_code_creation__c = storeCode2
            );
            customers.add(customer7);
            Account customer8 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO008',
                FirstName = 'TestMaster8',
                LastName = 'TestName8',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = storeDigital.Id,
                cel_customer_store_code_creation__c = storeCode
            );
            customers.add(customer8);
            Account customer9 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO009',
                FirstName = 'TestMaster9',
                LastName = 'TestName9',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = storeCN.Id,
                cel_customer_store_code_creation__c = 'CN001'
            );
            customers.add(customer9);
			Account customer10 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'PRO010',
                FirstName = 'TestMaster10',
                LastName = 'TestName10',
                cel_segmentation__c = 'PR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_is_eco_guest__c = false,
                cel_origine__c = 'SEA',
                cel_main_store__c = storeAirport.Id,
                cel_customer_store_code_creation__c = storeCode3,
                cel_addr_1_country__c = 'CHN'
            );
            customers.add(customer10);
            insert customers;
            cel_Transaction__c aTransaction = new cel_Transaction__c(
                cel_transaction_type__c = 'SAM',
                cel_AccountId__c = customer5.id,
                cel_store__c = store.id,
                cel_transaction_real_date__c = date.today().addDays(-1),
                RecordTypeId = CEL_Constants.salesMovementRtID
            );
            insert aTransaction;
        }
    }
    @isTest
    static void testBatch() {
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_TALEND_EMAIL_TRACKING_OK'));
        Test.startTest();
        database.executeBatch(new CEL_Batch_DUE_ProspectEmailTracking(Date.today()));
        Test.stopTest();
        Account aCustomer = [
            SELECT
                Id,
                cel_main_store__c,
                PersonContactId,
                cel_ext_account_id__c,
                cel_customer_store_code_creation__c,
                cel_main_store__r.cel_store_code_Y2__c,
                cel_main_store__r.cel_store_type_yext__c
            FROM Account
            WHERE cel_ext_account_id__c = 'PRO001'
        ];
        List<cel_email_tracking__c> emails = [
            SELECT
                id,
                cel_template__c,
                cel_store__c,
                cel_account__c,
                cel_contact__c,
                RecordTypeId,
                cel_external_id__c,
                cel_email_tracking__c.cel_store__r.cel_store_code_Y2__c
            FROM cel_email_tracking__c
        ];
        System.assertEquals(1, emails.size(), 'One email tracking should be created for customer1 !!');
        System.assertEquals(CEL_Constants.TEMPLATE_DUE_PROSPECT, emails.get(0).cel_template__c, 'Template must be TEMPLATE_DUE_PROSPECT !');
        System.assertEquals(
            emails.get(0).cel_store__r.cel_store_code_Y2__c,
            aCustomer.cel_customer_store_code_creation__c,
            'Store should be attached to the email tracking !'
        );
        System.assertEquals(emails.get(0).cel_account__c, aCustomer.Id, 'Customer should be attached to the email tracking !');
        System.assertEquals(emails.get(0).cel_contact__c, aCustomer.PersonContactId, 'Contact should be attached to the email tracking !');
        System.assertEquals(emails.get(0).RecordTypeId, CEL_Constants.EmailTrackingDUERecordType, 'Email tracking record type must be DUE !');
        String emailTrackExtId = String.join(new List<String>{ (String) aCustomer.Id, CEL_Constants.TEMPLATE_DUE_PROSPECT }, '_');
        System.assertEquals(emails.get(0).cel_external_id__c, emailTrackExtId, 'Email tracking external Id must be filled correctly!');
    }
}