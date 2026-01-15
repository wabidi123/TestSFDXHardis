@istest
public class CEL_Batch_InitGeoCode_NearStore_Test {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Cel_Transaction__c> transacs = new List<Cel_Transaction__c>();
            List<Account> accounts = new List<Account>();
            List<Account> accountsCustomers = new List<Account>();

            Account store = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_store_distribution_channel__c = 'DIGITAL',
                cel_store_type_yext__c ='ECOM_DOMESTIC',
                name = 'Store ecommerce'
            );
            Account store1 = new Account(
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
            Account store2 = new Account(
                name = 'Store Test 2',
                recordtypeid = CEL_Constants.storeRtID,
                cel_addr_1_country__c = 'AUS',
                cel_store_code_Y2__c = 'A13',
                cel_store_status__c = 'Open',
                cel_Store_Geocoding__Longitude__s = 5.3079750,
                cel_Store_Geocoding__Latitude__s = 28.868141,
                cel_store_distribution_channel__c = 'RETAIL',
                cel_categories_women__c = 'SHOES',
                cel_categories_men__c = 'SHOES'
            );
            Account storeExcluded = new Account(
                name = 'Store Test EXCLUDED',
                recordtypeid = CEL_Constants.storeRtID,
                cel_addr_1_country__c = 'AUS',
                cel_store_status__c = 'Open',
                cel_Store_Geocoding__Longitude__s = 5.3079748,
                cel_Store_Geocoding__Latitude__s = 28.868141,
                cel_store_distribution_channel__c = 'RETAIL',
                cel_categories_women__c = 'SHOES',
                cel_categories_men__c = 'SHOES',
                cel_store_type_yext__c = 'AIRPORT'
            );
            Account storeXNONSTORE = new Account(
                name = 'Store Test EXCLUDED X NON STORE',
                recordtypeid = CEL_Constants.storeRtID,
                cel_addr_1_country__c = 'AUS',
                cel_store_code_Y2__c = 'FR011',
                cel_store_status__c = 'Open',
                cel_Store_Geocoding__Longitude__s = 5.3079748,
                cel_Store_Geocoding__Latitude__s = 28.868141,
                cel_store_distribution_channel__c = 'RETAIL',
                cel_categories_women__c = 'SHOES',
                cel_categories_men__c = 'SHOES',
                cel_store_type_yext__c = 'X_NON_STORE'
            );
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
                cel_PersonEmail__c = 'merge1@test.fr'
            );

            Account masterAccount2 = new Account(
                FirstName = 'isTest2',
                LastName = 'isTest2',
                Salutation = 'Ms',
                cel_ext_account_id__c = '000101710',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test4',
                cel_lastname_2__c = 'LN test4',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'merge2@test.fr'
            );

            Account masterAccountHIE = new Account(
                FirstName = 'isTestHIE',
                LastName = 'isTestHIE',
                Salutation = 'HIE',
                cel_ext_account_id__c = '001101710',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test4',
                cel_lastname_2__c = 'LN test4',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'mergeHIE@test.fr'
            );

            Account masterAccountSHK = new Account(
                FirstName = 'isTestSHK',
                LastName = 'isTestSHK',
                Salutation = 'SHK',
                cel_ext_account_id__c = '110101710',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test4',
                cel_lastname_2__c = 'LN test4',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'mergeSHK@test.fr'
            );

            Account masterAccountHEE = new Account(
                FirstName = 'isTestHEE',
                LastName = 'isTestHEE',
                Salutation = 'HEE',
                cel_ext_account_id__c = '001901710',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test4',
                cel_lastname_2__c = 'LN test4',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'mergeHEE@test.fr'
            );

            Account masterAccountSHA = new Account(
                FirstName = 'isTestSHA',
                LastName = 'isTestSHA',
                Salutation = 'SHA',
                cel_ext_account_id__c = '220101710',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test4',
                cel_lastname_2__c = 'LN test4',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'mergeSHA@test.fr'
            );
            Account masterAccountM = new Account(
                FirstName = 'isTestM',
                LastName = 'isTestM',
                Salutation = 'M',
                cel_ext_account_id__c = '220109913',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test4',
                cel_lastname_2__c = 'LN test4',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'mergeSHA@test.fr'
            );
            accountsCustomers.add(store);
            accountsCustomers.add(masterAccount1);
            accountsCustomers.add(masterAccount2);
            accountsCustomers.add(masterAccountSHA);
            accountsCustomers.add(masterAccountHEE);
            accountsCustomers.add(masterAccountHIE);
            accountsCustomers.add(masterAccountSHK);
            accountsCustomers.add(masterAccountM);
            insert accountsCustomers;

            Cel_Transaction__c tr = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            Cel_Transaction__c tr1 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount2.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            Cel_Transaction__c trHIE = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccountHIE.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            Cel_Transaction__c trSHK = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccountSHK.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            Cel_Transaction__c trHEE = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccountHEE.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            Cel_Transaction__c trSHA = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccountSHA.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            //Adding data to test End to End DTS Rules (None of this should work)
            //Store with channel != EC (transactions is not done from ecommerce store)
            Account store3 = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_store_distribution_channel__c = 'RETAIL',
                name = 'Store not ecommerce'
            );
            Cel_Transaction__c tr2 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store3.Id,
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
                cel_addr_billing_country__c = 'FRA'
            );

            // Store with status = Closed (ecommerce)
            Account store4 = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Closed',
                cel_store_distribution_channel__c = 'DIGITAL',
                cel_store_type_yext__c ='ECOM_DOMESTIC',
                name = 'Store ecommerce closed'
            );
            Cel_Transaction__c tr3 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store4.Id,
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
                cel_addr_billing_country__c = 'FRA'
            );

            //Adding stores with closest geolocalisation but should not be selected
            // Store with geo = null
            Account store5 = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_store_distribution_channel__c = 'RETAIL',
                name = 'Store with geo null'
            );
            // Store with status != Open
            Account store6 = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Closed',
                cel_store_distribution_channel__c = 'RETAIL',
                name = 'Store with status not open',
                cel_Store_Geocoding__Longitude__s = 3.3078528,
                cel_Store_Geocoding__Latitude__s = 48.868122
            );
            // Store with channel not DS OR RE
            Account store7 = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_store_distribution_channel__c = 'DIGITAL',
                cel_store_type_yext__c ='ECOM_DOMESTIC',
                name = 'Store with channel not ds or re',
                cel_Store_Geocoding__Longitude__s = 3.3078528,
                cel_Store_Geocoding__Latitude__s = 48.868122
            );
            accounts.add(store1);
            accounts.add(store2);
            accounts.add(store3);
            accounts.add(store4);
            accounts.add(store5);
            accounts.add(store6);
            accounts.add(store7);
            accounts.add(storeExcluded);
            accounts.add(storeXNONSTORE);
            insert accounts;

            //Add transaction with type not SAM
            cel_Transaction__c tr10 = new cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount2.Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_transaction_type__c = 'RRN',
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
                cel_addr_billing_country__c = 'FRA'
            );

            //Add transaction with pickup not null
            cel_Transaction__c tr11 = new cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount2.Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_pickup_store__c = 'BEW01',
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
                cel_addr_billing_country__c = 'FRA'
            );

            //Add transaction with nearest store not null
            cel_Transaction__c tr13 = new cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount2.Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_nearest_store__c = store.Id,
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
                cel_addr_shipping__Latitude__s = 48.123456,
                cel_addr_shipping__Longitude__s = 48.123456
            );

            //Add transaction with gift flag true
            cel_Transaction__c tr14 = new cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccount2.Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_transaction_type__c = 'SAM',
                cel_store__c = store.Id,
                cel_is_gift__c = true,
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
                cel_addr_billing_country__c = 'FRA'
            );

            Cel_Transaction__c tr15 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today().addDays(-1),
                cel_AccountId__c = masterAccount1.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            Cel_Transaction__c trM = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccountM.Id,
                cel_transaction_accounting_date__c = System.Today(),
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
                cel_addr_billing_country__c = 'FRA'
            );

            transacs.add(tr);
            transacs.add(tr1);
            transacs.add(trSHA);
            transacs.add(trHEE);
            transacs.add(trHIE);
            transacs.add(trSHK);
            transacs.add(tr2);
            transacs.add(tr3);
            transacs.add(tr10);
            transacs.add(tr11);
            transacs.add(tr13);
            transacs.add(tr14);
            transacs.add(tr15);
            transacs.add(trM);
            insert transacs;
        }
    }

    @isTest
    static void testUpdateTransactionsWithPassingDates() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));
        DateTime endDate = date.today().addDays(-1);
        DateTime startDate = date.today().addDays(-5);
        Database.executeBatch(new CEL_Batch_InitGeoCode_NearStore(startDate, endDate));
        Test.stopTest();
        //Test how many transaction's fields ( long , lat, nearest store, distance are filled)
        List<cel_Transaction__c> listeTrans = [
            SELECT
                id,
                cel_AccountId__c,
                cel_AccountId__r.Salutation,
                cel_nearest_store__c,
                cel_addr_shipping__Latitude__s,
                cel_addr_shipping__Longitude__s,
                cel_distance_nearest_store__c,
                cel_transaction_real_date__c,
                cel_addr_shipping_line_1__c,
                cel_addr_shipping_line_2__c,
                cel_addr_shipping_line_3__c,
                cel_addr_billing_line_1__c,
                cel_addr_billing_line_2__c,
                cel_addr_billing_line_3__c,
                cel_addr_shipping_city__c,
                cel_addr_billing_city__c,
                cel_addr_shipping_country__c,
                cel_addr_billing_country__c,
                cel_addr_shipping_region__c,
                cel_addr_billing_region__c,
                cel_addr_shipping_zipcode__c,
                cel_addr_billing_zipcode__c
            FROM cel_transaction__c
            WHERE
                cel_addr_shipping__Longitude__s != NULL
                AND cel_addr_shipping__Latitude__s != NULL
                AND cel_distance_nearest_store__c != NULL
                AND cel_transaction_real_date__c >= :startDate
                AND cel_transaction_real_date__c <= :endDate
                AND cel_nearest_store__c != NULL
        ];
        System.assertEquals(1, listeTrans.size(), 'List size should be 1, only 1 transaction responds to DTS RULES !!!');
    }

    @isTest
    static void testUpdateTransactions() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));
        Database.executeBatch(new CEL_Batch_InitGeoCode_NearStore());
        Test.stopTest();
        //Test how many transaction's fields ( long , lat, nearest store, distance are filled)
        List<cel_Transaction__c> listeTrans = [
            SELECT
                id,
                cel_AccountId__c,
                cel_AccountId__r.Salutation,
                cel_nearest_store__c,
                cel_addr_shipping__Latitude__s,
                cel_addr_shipping__Longitude__s,
                cel_distance_nearest_store__c,
                cel_addr_shipping_line_1__c,
                cel_addr_shipping_line_2__c,
                cel_addr_shipping_line_3__c,
                cel_addr_billing_line_1__c,
                cel_addr_billing_line_2__c,
                cel_addr_billing_line_3__c,
                cel_addr_shipping_city__c,
                cel_addr_billing_city__c,
                cel_addr_shipping_country__c,
                cel_addr_billing_country__c,
                cel_addr_shipping_region__c,
                cel_addr_billing_region__c,
                cel_addr_shipping_zipcode__c,
                cel_addr_billing_zipcode__c
            FROM cel_transaction__c
            WHERE
                cel_addr_shipping__Longitude__s != NULL
                AND cel_addr_shipping__Latitude__s != NULL
                AND cel_distance_nearest_store__c != NULL
                AND cel_nearest_store__c != NULL
        ];
        System.assertEquals(7, listeTrans.size(), 'Liste size should be 6, only 6 transactions responds to DTS RULES !!!');
    }
    @isTest
    static void testBatch() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));
        Database.executeBatch(new CEL_Batch_InitGeoCode_NearStore());
        Test.stopTest();
        //Store  FOR MEN
        Account aStore = [
            SELECT Id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'Store Test 1'
            LIMIT 1
        ];
        //Store not the nearest but FOR WOMEN BUT the nearest Stores are EXCLUDED : AIRPORT OR X_NON_STORE
        Account aStore1 = [
            SELECT Id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'Store Test 2'
            LIMIT 1
        ];
        // Transaction with customer's salutation = MR
        cel_Transaction__c aTrans = [
            SELECT id, cel_nearest_store__c, cel_addr_shipping__Latitude__s, cel_addr_shipping__Longitude__s, cel_distance_nearest_store__c
            FROM cel_transaction__c
            WHERE cel_AccountId__r.Name = 'isTest1 isTest1'
            LIMIT 1
        ];
        // Transaction with customer's salutation = MS
        // Need to take the farest store, (Nearest store is for men)
        cel_Transaction__c aTrans1 = [
            SELECT id, cel_nearest_store__c, cel_addr_shipping__Latitude__s, cel_addr_shipping__Longitude__s, cel_distance_nearest_store__c
            FROM cel_transaction__c
            WHERE cel_AccountId__r.Name = 'isTest2 isTest2'
            LIMIT 1
        ];
        // Transaction with customer's salutation = SHA
        cel_Transaction__c aTransSHA = [
            SELECT id, cel_nearest_store__c, cel_addr_shipping__Latitude__s, cel_addr_shipping__Longitude__s, cel_distance_nearest_store__c
            FROM cel_transaction__c
            WHERE cel_AccountId__r.Name = 'isTestSHA isTestSHA'
            LIMIT 1
        ];
        // Transaction with customer's salutation = SHK
        cel_Transaction__c aTransSHK = [
            SELECT id, cel_nearest_store__c, cel_addr_shipping__Latitude__s, cel_addr_shipping__Longitude__s, cel_distance_nearest_store__c
            FROM cel_transaction__c
            WHERE cel_AccountId__r.Name = 'isTestSHK isTestSHK'
            LIMIT 1
        ];
        // Transaction with customer's salutation = HEE
        cel_Transaction__c aTransHEE = [
            SELECT id, cel_nearest_store__c, cel_addr_shipping__Latitude__s, cel_addr_shipping__Longitude__s, cel_distance_nearest_store__c
            FROM cel_transaction__c
            WHERE cel_AccountId__r.Name = 'isTestHEE isTestHEE'
            LIMIT 1
        ];
        // Transaction with customer's salutation = HIE
        cel_Transaction__c aTransHIE = [
            SELECT id, cel_nearest_store__c, cel_addr_shipping__Latitude__s, cel_addr_shipping__Longitude__s, cel_distance_nearest_store__c
            FROM cel_transaction__c
            WHERE cel_AccountId__r.Name = 'isTestHIE isTestHIE'
            LIMIT 1
        ];
        // Transaction with customer's salutation = M
        cel_Transaction__c aTransM = [
            SELECT id, cel_nearest_store__c, cel_addr_shipping__Latitude__s, cel_addr_shipping__Longitude__s, cel_distance_nearest_store__c
            FROM cel_transaction__c
            WHERE cel_AccountId__r.Name = 'isTestM isTestM'
            LIMIT 1
        ];

        Location customerLocation = Location.newInstance(aTrans.cel_addr_shipping__Latitude__s, aTrans.cel_addr_shipping__Longitude__s);
        Location storeLocation = Location.newInstance(aStore.cel_Store_Geocoding__Latitude__s, aStore.cel_Store_Geocoding__Longitude__s);
        Double distance = Location.getDistance(customerLocation, storeLocation, 'km');

        System.assertEquals(distance, aTrans.cel_distance_nearest_store__c, 'Both distances should be equal (Salutation MR)!!!');
        System.assertEquals(aStore.Id, aTrans.cel_nearest_store__c, 'Store Id and transaction nearest store should be equal (Salutation MR) !!!');
        System.assertEquals(2.3078528.setScale(6), aTrans.cel_addr_shipping__Longitude__s.setScale(6), 'Both latitudes should be equals !!!');
        System.assertEquals(48.868122.setScale(6), aTrans.cel_addr_shipping__Latitude__s.setScale(6), 'Both longitudes should be equals  !!!');

        Location customerLocation1 = Location.newInstance(aTrans1.cel_addr_shipping__Latitude__s, aTrans1.cel_addr_shipping__Longitude__s);
        Location storeLocation1 = Location.newInstance(aStore1.cel_Store_Geocoding__Latitude__s, aStore1.cel_Store_Geocoding__Longitude__s);
        Double distance1 = Location.getDistance(customerLocation1, storeLocation1, 'km');

        System.assertEquals(distance1, aTrans1.cel_distance_nearest_store__c, 'Both distances should be equal (Salutation MS)!!!');
        System.assertEquals(
            aStore1.Id,
            aTrans1.cel_nearest_store__c,
            'Store 1 Id and transaction 1 nearest store should be equal (Salutation MS) !!!'
        );

        System.assertEquals(distance1, aTransHEE.cel_distance_nearest_store__c, 'Both distances should be equal (Salutation HEE)!!!');
        System.assertEquals(
            aStore1.Id,
            aTransHEE.cel_nearest_store__c,
            'Store 1 Id and transactionHEE nearest store should be equal (Salutation HEE) !!!'
        );

        System.assertEquals(distance1, aTransSHA.cel_distance_nearest_store__c, 'Both distances should be equal (Salutation SHA)!!!');
        System.assertEquals(
            aStore1.Id,
            aTransSHA.cel_nearest_store__c,
            'Store 1 Id and transactionHEE nearest store should be equal (Salutation SHA) !!!'
        );

        System.assertEquals(distance, aTransSHK.cel_distance_nearest_store__c, 'Both distances should be equal (Salutation SHK)!!!');
        System.assertEquals(
            aStore.Id,
            aTransSHK.cel_nearest_store__c,
            'Store Id and transactionHEE nearest store should be equal (Salutation SHK) !!!'
        );

        System.assertEquals(distance, aTransHIE.cel_distance_nearest_store__c, 'Both distances should be equal (Salutation HIE)!!!');
        System.assertEquals(
            aStore.Id,
            aTransHIE.cel_nearest_store__c,
            'Store Id and transactionHEE nearest store should be equal (Salutation HIE) !!!'
        );

        System.assertEquals(distance, aTransM.cel_distance_nearest_store__c, 'Both distances should be equal (Salutation M)!!!');
        System.assertEquals(aStore.Id, aTransM.cel_nearest_store__c, 'Store Id and transaction nearest store should be equal (Salutation M) !!!');
    }

     @isTest
    static void testKOResonse() {
        Account storeKO = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_store_distribution_channel__c = 'EC',
                name = 'Store ecommerce'
        );
        insert storeKO ;
        Account masterAccountKO = new Account(
                FirstName = 'KOTest1',
                LastName = 'KOTest1',
                Salutation = 'Mr',
                cel_ext_account_id__c = '0001017099',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'KO test1',
                cel_lastname_2__c = 'KO test2'
        );
        insert masterAccountKO;
         cel_Transaction__c trKO = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_AccountId__c = masterAccountKO.Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_transaction_type__c = 'SAM',
                cel_store__c = storeKO.Id,
             	cel_addr_billing_line_1__c = '53 Av.'
         );
        insert trKO;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_KO',400));
        Database.executeBatch(new CEL_Batch_InitGeoCode_NearStore());
        Test.stopTest();
        cel_Transaction__c trKOupdated = [SELECT Id, cel_addr_shipping__Longitude__s,cel_addr_shipping__Latitude__s FROM cel_Transaction__c WHERE cel_AccountId__c = : masterAccountKO.id ];
        System.assertEquals(null, trKOupdated.cel_addr_shipping__Longitude__s);
        System.assertEquals(null, trKOupdated.cel_addr_shipping__Latitude__s);

    }
}