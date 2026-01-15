@istest
public class CEL_Batch_DTS_TasksMonitoring_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Cel_Transaction__c> transacs = new List<Cel_Transaction__c>();
            List<Account> accounts = new List<Account>();

            Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
            insert aContact;

            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
            User aUser = new User(
                alias = 'test123',
                email = 'test1234@celine.fr',
                cel_UserCube_ID__c = 'DTSMonit',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                cel_CEGID_Retail_User_Code__c = 'USER.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact.id
            );
            insert aUser;

            Account masterAccount1 = new Account(
                FirstName = 'isTest1',
                LastName = 'isTest1',
                Salutation = 'Mr',
                cel_ext_account_id__c = '000101709',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test4',
                cel_lastname_2__c = 'LN test4',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'testMonitoring@test.fr'
            );

            Account store = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_store_distribution_channel__c = 'DIGITAL',
                name = 'Store ecommerce'
            );

            Account nearestStore = new Account(
                name = 'Store Test 1',
                recordtypeid = CEL_Constants.storeRtID,
                cel_addr_1_country__c = 'AUS',
                cel_store_code_Y2__c = 'A12',
                cel_store_status__c = 'Open',
                cel_Store_Geocoding__Longitude__s = 3.3078528,
                cel_Store_Geocoding__Latitude__s = 42.868122,
                cel_store_distribution_channel__c = 'RETAIL',
                cel_categories_men__c = 'SHOES'
            );
            accounts.add(masterAccount1);
            accounts.add(store);
            accounts.add(nearestStore);
            insert accounts;

            Cel_Transaction__c trAtom1 = new Cel_Transaction__c(
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_real_date__c = System.Today().addDays(-6),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_line_3__c = '',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_region__c = 'île-de-france',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_line_3__c = '',
                cel_addr_billing_city__c = 'Paris',
                cel_addr_billing_region__c = 'île-de-france',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA',
                cel_notify_sa__c = true,
                cel_nearest_store__c = nearestStore.Id
            );

            Cel_Transaction__c trAtom2 = new Cel_Transaction__c(
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_real_date__c = System.Today().addDays(-11),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_line_3__c = '',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_region__c = 'île-de-france',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_line_3__c = '',
                cel_addr_billing_city__c = 'Paris',
                cel_addr_billing_region__c = 'île-de-france',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA',
                cel_notify_sa__c = true,
                cel_nearest_store__c = nearestStore.Id,
                cel_sa_to_notify__c = 'USER1.ID'
            );

            Cel_Transaction__c trAtom3 = new Cel_Transaction__c(
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_real_date__c = System.Today().addDays(-8),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_line_3__c = '',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_region__c = 'île-de-france',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_line_3__c = '',
                cel_addr_billing_city__c = 'Paris',
                cel_addr_billing_region__c = 'île-de-france',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA',
                cel_notify_sa__c = true,
                cel_nearest_store__c = nearestStore.Id
            );

            Cel_Transaction__c trAtom4 = new Cel_Transaction__c(
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_real_date__c = System.Today().addDays(-15),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_line_3__c = '',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_region__c = 'île-de-france',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_line_3__c = '',
                cel_addr_billing_city__c = 'Paris',
                cel_addr_billing_region__c = 'île-de-france',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA',
                cel_notify_sa__c = true,
                cel_nearest_store__c = nearestStore.Id
            );

            Cel_Transaction__c trSF1 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today().addDays(-4),
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_line_3__c = '',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_region__c = 'île-de-france',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_line_3__c = '',
                cel_addr_billing_city__c = '',
                cel_addr_billing_region__c = 'île-de-france',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA',
                cel_notify_sa__c = true,
                cel_nearest_store__c = nearestStore.Id,
                cel_sa_to_notify__c = 'USER.ID'
            );

            Cel_Transaction__c trSF2 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today().addDays(-6),
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_line_3__c = '',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_region__c = 'île-de-france',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_line_3__c = '',
                cel_addr_billing_city__c = '',
                cel_addr_billing_region__c = 'île-de-france',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA',
                cel_notify_sa__c = true,
                cel_nearest_store__c = nearestStore.Id,
                cel_sa_to_notify__c = 'USER.ID'
            );

            Cel_Transaction__c trSF3 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today().addDays(-6),
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_addr_shipping_line_1__c = '54 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_line_3__c = '',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_region__c = 'île-de-france',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '54 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_line_3__c = '',
                cel_addr_billing_city__c = '',
                cel_addr_billing_region__c = 'île-de-france',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA',
                cel_notify_sa__c = true,
                cel_nearest_store__c = nearestStore.Id
            );

            transacs.add(trAtom1);
            transacs.add(trAtom2);
            transacs.add(trAtom3);
            transacs.add(trAtom4);
            transacs.add(trSF1);
            transacs.add(trSF2);
            insert transacs;
        }
    }

    @isTest
    static void testMissingTasksFromSF() {
        List<cel_Transaction__c> listTransactionsSF = [
            SELECT
                id,
                cel_notify_sa__c,
                cel_sa_to_notify__c,
                cel_AccountId__r.Name,
                cel_nearest_store__c,
                cel_distance_nearest_store__c,
                cel_transaction_real_date__c,
                (SELECT Id FROM Activities__r)
            FROM cel_transaction__c
            WHERE
                cel_notify_sa__c = TRUE
                AND cel_sa_to_notify__c = null LIMIT 1
            ];
        cel_Transaction__c aTransaction = listTransactionsSF.get(0);
        System.assertEquals(0, aTransaction.Activities__r.Size(), '0 task should be created !!!');
        aTransaction.cel_sa_to_notify__c = 'USER.ID';
        update aTransaction;
        cel_Transaction__c aTrans = [
            SELECT
                Id,
                (SELECT Id FROM Activities__r)
            FROM cel_transaction__c
            WHERE Id = :aTransaction.Id
            ];
        System.assertEquals(1, aTrans.Activities__r.Size(), '1 task should be created !!!');
    }

    @isTest
    static void testMonitoringEmail() {
        Test.startTest();
        CEL_Batch_DTS_TasksMonitoring monit = new CEL_Batch_DTS_TasksMonitoring();
        monit.execute(null) ;
        Integer emailInvocations = Limits.getEmailInvocations();
        System.assertEquals(1, emailInvocations, '1 email should have been sent');
        Test.stopTest();
    }

    @isTest
    static void testMonitoringEmailWithDateParam() {
        Test.startTest();
        CEL_Batch_DTS_TasksMonitoring monit = new CEL_Batch_DTS_TasksMonitoring(Date.today().addDays(-5), Date.today().addDays(-1));
        monit.execute(null) ;
        Integer emailInvocations = Limits.getEmailInvocations();
        System.assertEquals(1, emailInvocations, '1 email should have been sent');
        Test.stopTest();
    }

    @isTest
    static void testMonitoringEmailwhenEmpty() {
        Test.startTest();
        CEL_Batch_DTS_TasksMonitoring monit = new CEL_Batch_DTS_TasksMonitoring(Date.today().addDays(-1), Date.today().addDays(-1));
        monit.execute(null);
        Test.stopTest();
        List<EmailMessage> emailMessages = [
                select Id, Subject, RelatedToId
				FROM EmailMessage
        ];
        System.assertEquals(0, emailMessages.size(), 'Email must be not sent');
    }
}