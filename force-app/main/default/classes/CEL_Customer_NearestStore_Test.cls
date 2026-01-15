@isTest
public with sharing class CEL_Customer_NearestStore_Test {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;

    @testSetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            list<Account> ListeStores = new List<Account>();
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
                cel_Store_Geocoding__Longitude__s = 5.3079748,
                cel_Store_Geocoding__Latitude__s = 28.868141,
                cel_store_distribution_channel__c = 'RETAIL',
                cel_categories_women__c = 'SHOES'
            );
            ListeStores.add(store2);
            ListeStores.add(store1);
            insert ListeStores;
        }
    }

    @istest
    static void TestCustomerNearestStore() {
        list<Account> ListeCustomers = new List<Account>();
        Account masterAccountMR = new Account(
            FirstName = 'MR Account',
            LastName = 'Test',
            Salutation = 'MR',
            cel_ext_account_id__c = '001101710',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = '53 Av. Montaigne ',
            cel_addr_1_line_2__c = '',
            cel_addr_1_line_3__c = '',
            cel_addr_1_line_4__c = '',
            cel_addr_1_zipcode__c = '75008',
            cel_addr_1_country__c = 'FRA',
            cel_addr_1_city__c = 'Paris',
            cel_addr_1_region__c = 'île-de-france',
            cel_addr_1_validity__c = true,
            cel_segmentation__c = 'FASHR'
        );
        Account masterAccountMR1 = new Account(
            FirstName = 'MR Account',
            LastName = 'Test1',
            Salutation = 'MR',
            cel_ext_account_id__c = '0011017105',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = '53 Av. Montaigne ',
            cel_addr_1_line_2__c = '',
            cel_addr_1_line_3__c = '',
            cel_addr_1_line_4__c = '',
            cel_addr_1_country__c = 'FRA',
            cel_addr_1_city__c = 'Paris',
            cel_addr_1_region__c = 'île-de-france',
            cel_segmentation__c = 'PR',
            cel_is_prospect__c = true
        );
        Account masterAccountSHA = new Account(
            FirstName = 'SHA Account',
            LastName = 'Testsha',
            Salutation = 'SHA',
            cel_ext_account_id__c = '001101729',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = '53 Av. Montaigne ',
            cel_addr_1_line_2__c = '',
            cel_addr_1_line_3__c = '',
            cel_addr_1_line_4__c = '',
            cel_addr_1_zipcode__c = '75008',
            cel_addr_1_country__c = 'FRA',
            cel_addr_1_city__c = 'Paris',
            cel_addr_1_region__c = 'île-de-france',
            cel_addr_1_validity__c = true,
            cel_segmentation__c = 'PR',
            cel_is_prospect__c = true
        );
        Account masterAccount = new Account(
            FirstName = 'MR Account',
            LastName = 'TestUpdate',
            Salutation = 'MR',
            cel_ext_account_id__c = '0011017156',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = '53 Av. Montaigne ',
            cel_addr_1_line_2__c = '',
            cel_addr_1_line_3__c = '',
            cel_addr_1_line_4__c = '',
            cel_addr_1_zipcode__c = '75008',
            cel_addr_1_country__c = 'FRA',
            cel_addr_1_city__c = 'Paris',
            cel_addr_1_region__c = 'île-de-france',
            cel_addr_1_validity__c = true,
            cel_segmentation__c = 'PR',
            cel_is_prospect__c = true
        );

        ListeCustomers.add(masterAccountMR);
        ListeCustomers.add(masterAccountMR1);
        ListeCustomers.add(masterAccountSHA);
        ListeCustomers.add(masterAccount);
        string OldAdress = CEL_NearStore_Helper.convertAddress(masterAccount, '1');

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));
        insert ListeCustomers;
        masterAccount.cel_addr_1_line_1__c = 'Département de Paris';
        update masterAccount;
        Test.stopTest();

        //Store  FOR MEN
        Account aStore = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'Store Test 1'
            LIMIT 1
        ];
        Account aCustomer = [
            SELECT
                id,
                cel_customer_geocoding__Latitude__s,
                cel_customer_geocoding__Longitude__s,
                cel_customer_nearest_store__c,
                cel_customer_distance_nearest_store__c
            FROM Account
            WHERE LastName = 'Test'
            LIMIT 1
        ];
        Location customerLocation = Location.newInstance(
            aCustomer.cel_customer_geocoding__Latitude__s,
            aCustomer.cel_customer_geocoding__Longitude__s
        );
        Location storeLocation = Location.newInstance(aStore.cel_Store_Geocoding__Latitude__s, aStore.cel_Store_Geocoding__Longitude__s);
        Double distance = Location.getDistance(customerLocation, storeLocation, 'km');

        System.Assertequals(distance, aCustomer.cel_customer_distance_nearest_store__c, 'Both distances should be equal (Salutation MR)!!!');
        System.Assertequals(aStore.id, aCustomer.cel_customer_nearest_store__c, 'Both storeid and nearest store should be equal (Salutation MR)!!!');
        System.assertEquals(48.868122.setScale(6), aCustomer.cel_customer_geocoding__Latitude__s.setScale(6), 'Both latitudes should be equals !!!');
        System.assertEquals(
            2.3078528.setScale(6),
            aCustomer.cel_customer_geocoding__Longitude__s.setScale(6),
            'Both longitudes should be equals  !!!'
        );
        //Store  FOR WOMEN
        Account bStore = [
            SELECT id, cel_Store_Geocoding__Longitude__s, cel_Store_Geocoding__Latitude__s
            FROM Account
            WHERE Name = 'Store Test 2'
            LIMIT 1
        ];
        Account SHACustomer = [
            SELECT
                id,
                cel_customer_geocoding__Latitude__s,
                cel_customer_geocoding__Longitude__s,
                cel_customer_nearest_store__c,
                cel_customer_distance_nearest_store__c
            FROM Account
            WHERE LastName = 'Testsha'
            LIMIT 1
        ];
        Location customerLocation1 = Location.newInstance(
            SHACustomer.cel_customer_geocoding__Latitude__s,
            SHACustomer.cel_customer_geocoding__Longitude__s
        );
        Location storeLocation1 = Location.newInstance(bStore.cel_Store_Geocoding__Latitude__s, bStore.cel_Store_Geocoding__Longitude__s);
        Double distance1 = Location.getDistance(customerLocation1, storeLocation1, 'km');

        System.assertEquals(distance1, SHACustomer.cel_customer_distance_nearest_store__c, 'Both distances should be equal(Salutation SHA) !!!');
        System.Assertequals(
            bStore.id,
            SHACustomer.cel_customer_nearest_store__c,
            'Both STORE ID AND NEAREST STORE  should be equal (Salutation SHA)!!!'
        );

        Account bCustomer = [
            SELECT
                id,
                cel_customer_geocoding__Latitude__s,
                cel_customer_geocoding__Longitude__s,
                cel_customer_nearest_store__c,
                cel_customer_distance_nearest_store__c
            FROM Account
            WHERE LastName = 'Test1'
            LIMIT 1
        ];
        System.Assertequals(
            null,
            bCustomer.cel_customer_distance_nearest_store__c,
            'distance to nearest store  should not be filled for customer with false validity'
        );

        string NewAddress = CEL_NearStore_Helper.convertAddress(masterAccount, '1');
        Account dCustomer = [
            SELECT
                id,
                cel_customer_geocoding__Latitude__s,
                cel_customer_geocoding__Longitude__s,
                cel_customer_nearest_store__c,
                cel_customer_distance_nearest_store__c
            FROM Account
            WHERE LastName = 'TestUpdate'
            LIMIT 1
        ];
        System.assertNotEquals(NewAddress, OldAdress, 'adress have been updated !!!');
        System.assertEquals(
            48.868122.setScale(6),
            dCustomer.cel_customer_geocoding__Latitude__s.setScale(6),
            'Both latitudes should be equals after update !!!'
        );
        System.assertEquals(
            2.307853.setScale(6),
            dCustomer.cel_customer_geocoding__Longitude__s.setScale(6),
            'Both longitudes should be equals after update  !!!'
        );
    }
}