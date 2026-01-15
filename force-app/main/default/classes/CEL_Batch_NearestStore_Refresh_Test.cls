@isTest
public with sharing class CEL_Batch_NearestStore_Refresh_Test {
    @testSetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            list<Account> ListeStores = new List<Account>();
            list<Account> ListeMasters = new List<Account>();
            Account store = new Account(
                name = 'store',
                recordtypeid = CEL_Constants.storeRtID,
                cel_addr_1_country__c = 'AUS',
                cel_store_code_Y2__c = 'A13',
                cel_store_status__c = 'Open',
                cel_Store_Geocoding__Longitude__s = 3.3078528,
                cel_Store_Geocoding__Latitude__s = 42.868122,
                cel_store_distribution_channel__c = 'RETAIL',
                cel_categories_men__c = 'SHOES'
            );
            Account store1 = new Account(
                name = 'store1',
                recordtypeid = CEL_Constants.storeRtID,
                cel_addr_1_country__c = 'AUS',
                cel_store_code_Y2__c = 'A14',
                cel_store_status__c = 'Open',
                cel_Store_Geocoding__Longitude__s = 5.3079748,
                cel_Store_Geocoding__Latitude__s = 28.868141,
                cel_store_distribution_channel__c = 'RETAIL',
                cel_categories_men__c = 'ACCESSORIES'
            );
            ListeStores.add(store1);
            ListeStores.add(store);
            insert ListeStores;
            Account masterAccountMR = new Account(
                FirstName = 'MR Account',
                LastName = 'TestRefresh',
                Salutation = 'MR',
                cel_ext_account_id__c = '0015617156',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test5',
                cel_lastname_2__c = 'LN test5',
                cel_addr_1_line_1__c = '53 Av. Montaigne ',
                cel_addr_1_line_2__c = '',
                cel_addr_1_line_3__c = '',
                cel_addr_1_line_4__c = '',
                cel_addr_1_zipcode__c = '75008',
                cel_addr_1_country__c = 'FRA',
                cel_addr_1_city__c = 'Paris',
                cel_addr_1_region__c = 'île-de-france',
                cel_addr_1_validity__c = true
            );
            Account masterAccountMR1 = new Account(
                FirstName = 'MR Account',
                LastName = 'TestRefresh1',
                Salutation = 'MR',
                cel_ext_account_id__c = '0015156',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = '53 Av. Montaigne ',
                cel_addr_1_line_2__c = '',
                cel_addr_1_line_3__c = '',
                cel_addr_1_line_4__c = '',
                cel_addr_1_zipcode__c = '75008',
                cel_addr_1_country__c = 'FRA',
                cel_addr_1_city__c = 'Paris',
                cel_addr_1_region__c = 'île-de-france',
                cel_addr_1_validity__c = true,
                cel_customer_main_store__c = 'FRS01'
            );
            ListeMasters.add(masterAccountMR);
            ListeMasters.add(masterAccountMR1);
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));
            insert ListeMasters;
            Test.stopTest();
        }
    }

    @istest
    static void TestBatch() {
        Account Customer = [
            SELECT
                id,
                cel_customer_geocoding__Latitude__s,
                cel_customer_geocoding__Longitude__s,
                cel_customer_nearest_store__c,
                cel_customer_nearest_store__r.cel_store_status__c,
                cel_customer_distance_nearest_store__c
            FROM Account
            WHERE LastName = 'TestRefresh'
            LIMIT 1
        ];

        Account NearstStore = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'store'
            LIMIT 1
        ];
        System.assertEquals(Customer.cel_customer_nearest_store__c, NearstStore.id, 'Nearest store must be equal');

        Account ClosedStore = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'store'
            LIMIT 1
        ];
        ClosedStore.cel_store_status__c = 'Closed';
        update ClosedStore;
        Test.startTest();
        Database.executeBatch(new CEL_Batch_NearestStore_Refresh());
        Test.stopTest();
        Account RefreshCustomer = [
            SELECT
                id,
                cel_customer_geocoding__Latitude__s,
                cel_customer_geocoding__Longitude__s,
                cel_customer_nearest_store__c,
                cel_customer_nearest_store__r.cel_store_status__c,
                cel_customer_distance_nearest_store__c
            FROM Account
            WHERE LastName = 'TestRefresh'
            LIMIT 1
        ];
        Account NearstStore1 = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'store1'
            LIMIT 1
        ];
        System.assertEquals(RefreshCustomer.cel_customer_nearest_store__c, NearstStore1.id, 'Nearest store must be updated to opened one');
    }
    @istest
    static void TestBatchWithmainstore() {
        Account Customer = [
            SELECT id, cel_customer_nearest_store__c, cel_customer_nearest_store__r.cel_store_status__c, cel_customer_distance_nearest_store__c
            FROM Account
            WHERE cel_customer_main_store__c = 'FRS01'
            LIMIT 1
        ];
        Account NearstStore = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'store'
            LIMIT 1
        ];
        System.assertEquals(Customer.cel_customer_nearest_store__c, NearstStore.id, 'Nearest store must be equal');
        Account ClosedStore = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'store'
            LIMIT 1
        ];
        ClosedStore.cel_store_status__c = 'Closed';
        update ClosedStore;
        Test.startTest();
        Database.executeBatch(new CEL_Batch_NearestStore_Refresh(new List<String>{ 'FRS01' }));
        Test.stopTest();
        Account RefreshedCustomer = [
            SELECT id, cel_customer_nearest_store__c, cel_customer_nearest_store__r.cel_store_status__c, cel_customer_distance_nearest_store__c
            FROM Account
            WHERE cel_customer_main_store__c = 'FRS01'
            LIMIT 1
        ];
        Account NearstStore1 = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'store1'
            LIMIT 1
        ];
        System.assertEquals(RefreshedCustomer.cel_customer_nearest_store__c, NearstStore1.id, 'Nearest store must be updated to opened one');
    }
}