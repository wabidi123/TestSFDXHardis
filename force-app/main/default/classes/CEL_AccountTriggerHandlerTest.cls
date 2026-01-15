@isTest
public class CEL_AccountTriggerHandlerTest {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;
    static ID slavePersonAccountRtID = CEL_Constants.slavePersonAccountRtID;
    @testSetup
    static void testSetup() {
        List<Account> stores = new List<Account>();
        Account aStoreFR = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'France store',
            cel_addr_1_country__c = 'FRA',
            cel_store_code_Y2__c = 'FR001'
        );
        Account aStoreMC = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'Monaco store',
            cel_addr_1_country__c = 'MCO',
            cel_store_code_Y2__c = 'FR002'
        );
        Account aStoreGE = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'Germany store',
            cel_addr_1_country__c = 'DEU',
            cel_store_code_Y2__c = 'DE001'
        );
        stores.add(aStoreFR);
        stores.add(aStoreMC);
        stores.add(aStoreGE);
        insert stores;
    }

    @isTest
    static void testDuplicateFirstNameAndLName() {
        Account martin = new Account(
            RecordTypeId = personAccountRtID,
            cel_email_2__c = 'Martin@test.com',
            cel_PersonEmail__c = 'Martin@test.com',
            FirstName = 'Martin',
            LastName = 'Rosso',
            PersonHomePhone = '123456',
            PersonMobilePhone = '123456',
            PersonOtherPhone = '123456',
            cel_other_phone__c = '123456',
            cel_optin_sms__c = false,
            cel_second_email_validity__c = false,
            cel_id_check__c = false,
            cel_MTO__c = false,
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '123456',
            cel_addr_1_country__c = 'FRA',
            cel_addr_1_city__c = 'FRA',
            cel_addr_1_zipcode__c = '12'
        );
        insert martin;
        Account martinDuplicate = new Account(
            FirstName = 'Rosso',
            LastName = 'Martin',
            PersonHomePhone = '123456',
            PersonMobilePhone = '123456',
            PersonOtherPhone = '123456',
            cel_optin_sms__c = false,
            cel_second_email_validity__c = false,
            cel_id_check__c = false,
            cel_MTO__c = false,
            RecordTypeId = slavePersonAccountRtID,
            cel_nationality__c = 'FRA',
            cel_other_phone__c = '123456',
            cel_addr_1_country__c = 'FRA',
            cel_addr_1_city__c = 'FRA',
            cel_addr_1_region__c = 'FRA',
            cel_addr_1_zipcode__c = '12'
        );
        Test.startTest();
        insert martinDuplicate;
        Test.stopTest();
        List<Account> martinaccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
            FROM Account
            WHERE (FirstName = 'Martin' OR LastName = 'Martin') AND RecordTypeId = :personAccountRtID
        ];
        System.assertEquals(1, martinaccts.size());
        List<Account> slavesaccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
            FROM Account
            WHERE (FirstName = 'Martin' OR LastName = 'Martin') AND RecordTypeId = :slavePersonAccountRtID
        ];
        System.assertEquals(1, slavesaccts.size());
    }

    @isTest
    static void testDuplicateAddressComparisons() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'bypassCallGoogleApi' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = owner.Id, PermissionSetId = byPassPset.Id);
        insert permissionSetAssignment;
        System.runAs(owner){
            Account jhon = new Account(
                cel_ext_account_id__c = 'DIGTU1239685741',
                FirstName = 'Jhon',
                LastName = 'Ghabriel',
                PersonEmail = 'jhon@test.fr',
                cel_total_sales_full_history__c = 1500,
                cel_firstname_2__c = 'Jhon',
                cel_lastname_2__c = 'Ghabriel',
                cel_addr_1_line_1__c = 'ADDR_1_LINE_1',
                cel_addr_2_line_1__c = 'ADDR_2_LINE_1',
                cel_addr_1_line_2__c = 'ADDR_1_LINE_2',
                cel_addr_1_line_3__c = 'ADDR_1_LINE_3',
                cel_passeport_number__c = 'Y066',
                cel_addr_1_zipcode__c = '75001',
                cel_addr_2_zipcode__c = '75001',
                cel_addr_1_city__c = 'PARIS',
                cel_addr_1_country__c = 'FRA',
                cel_addr_1_region__c = 'FRA',
                cel_PersonEmail__c = 'jhon@test.fr',
                cel_nb_transactions_12_months__c = 1,
                PersonBirthDate = Date.newInstance(1955, 1, 31),
                cel_birthdate_day__c = 31,
                RecordTypeId = slavePersonAccountRtID,
                cel_birthdate_month__c = 1,
                cel_birthdate_year__c = 1955,
                PersonMobilePhone = '0123456789',
                PersonOtherPhone = '0123456789',
                cel_line_id__c = '147859611'
            );
            insert jhon;
            Account jhonDuplicate = new Account(
                FirstName = 'Jhon',
                LastName = 'Ghabriel',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_firstname_2__c = 'Jhon',
                cel_lastname_2__c = 'Ghabriel',
                cel_addr_1_line_1__c = 'ADDR_1_LINE_1',
                cel_addr_1_line_2__c = 'ADDR_1_LINE_2',
                cel_addr_2_line_1__c = 'ADDR_2_LINE_1',
                cel_addr_1_line_3__c = 'ADDR_1_LINE_3',
                cel_addr_1_zipcode__c = '75001',
                cel_addr_1_country__c = 'FRA',
                cel_addr_1_region__c = 'FRA',
                PersonEmail = 'jhon1@test.fr'
            );
            Test.startTest();
            insert jhonDuplicate;
            Test.stopTest();
            List<Account> jhonaccts = [
                SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
                FROM Account
                WHERE (FirstName = 'Jhon' OR LastName = 'Jhon') AND RecordTypeId = :personAccountRtID
            ];
            System.assertEquals(1, jhonaccts.size());
            List<Account> slavesaccts = [
                SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
                FROM Account
                WHERE (FirstName = 'Jhon' OR LastName = 'Jhon') AND RecordTypeId = :slavePersonAccountRtID
            ];
            System.assertEquals(1, slavesaccts.size());
        }
    }

    @isTest
    static void testDuplicateEmailComparisons() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));

        Account fabia = new Account(
            RecordTypeId = personAccountRtID,
            Type = 'CLI',
            FirstName = 'Fabia',
            LastName = 'CLR',
            PersonEmail = 'fabia@test.fr',
            cel_total_sales_full_history__c = 1500,
            cel_addr_1_zipcode__c = '75002',
            cel_addr_2_zipcode__c = '75002',
            cel_addr_1_city__c = 'PARIS',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'fabia@test.fr',
            cel_nb_transactions_12_months__c = 1,
            PersonBirthDate = Date.newInstance(1955, 1, 31),
            cel_birthdate_day__c = 31,
            cel_birthdate_month__c = 1,
            cel_birthdate_year__c = 1955,
            cel_email_mailable__c = 'Y',
            cel_mobile_mailable__c = 'Y',
            cel_is_email_contactibiliy__c = true,
            cel_homephone_mailable__c = 'Y',
            cel_is_phone_contactability__c = true,
            cel_address_mailable__c = 'Y',
            cel_addr_1_validity__c = true,
            cel_optin_postal_mail__c = true
        );
        insert fabia;
        Account fabiaDuplicate = new Account(
            Type = 'CLI',
            FirstName = 'Fabia',
            LastName = 'CLR',
            PersonEmail = 'fabia@test.fr',
            cel_total_sales_full_history__c = 1500,
            cel_passeport_number__c = 'Y066',
            cel_addr_1_zipcode__c = '75002',
            cel_addr_2_zipcode__c = '75002',
            cel_addr_1_city__c = 'PARIS',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'fabia@test.fr',
            cel_nb_transactions_12_months__c = 1,
            PersonBirthDate = Date.newInstance(1955, 1, 31),
            cel_birthdate_day__c = 31,
            RecordTypeId = slavePersonAccountRtID,
            cel_birthdate_month__c = 1,
            cel_birthdate_year__c = 1955,
            cel_email_mailable__c = 'Y',
            cel_mobile_mailable__c = 'Y',
            cel_is_email_contactibiliy__c = true,
            cel_homephone_mailable__c = 'Y',
            cel_is_phone_contactability__c = true,
            cel_address_mailable__c = 'Y',
            cel_addr_1_validity__c = true,
            cel_optin_postal_mail__c = true
        );

        insert fabiaDuplicate;
        Test.stopTest();
        List<Account> fabiaccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
            FROM Account
            WHERE cel_PersonEmail__c = 'fabia@test.fr' AND RecordTypeId = :personAccountRtID
        ];
        System.assertEquals(1, fabiaccts.size());
        List<Account> slavesaccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
            FROM Account
            WHERE cel_PersonEmail__c = 'fabia@test.fr' AND RecordTypeId = :slavePersonAccountRtID
        ];
        System.assertEquals(1, slavesaccts.size());
    }

    @isTest
    static void testMasterandSlavesRanking() {
        Account a = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_ext_account_id__c = 'DIGTU000124',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            Similar_Address__c = 'addr1---addr2',
            cel_similar_to_id__c = '123456'
        );
        Account b = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = null,
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_ext_account_id__c = 'CHTU000714',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            Similar_Address__c = 'addr1---addr2',
            cel_similar_to_id__c = '123456'
        );
        Account c = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = null,
            cel_nb_transactions_12_months__c = 100 + 1,
            cel_total_sales_12_months__c = 100,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_ext_account_id__c = 'TU00125478',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            Similar_Address__c = 'addr1---addr2',
            cel_similar_to_id__c = '123456'
        );
        Test.startTest();
        insert a;
        insert b;
        insert c;
        Test.stopTest();
        List<Account> diGaccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000124' AND RecordTypeId = :personAccountRtID
        ];
        System.assertEquals(1, diGaccts.size());
        List<Account> slavesaccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714' AND RecordTypeId = :slavePersonAccountRtID
        ];
        System.assertEquals(1, diGaccts.size());
    }

    @isTest
    static void testMergeMasterSlave() {
        Account aDig = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_ext_account_id__c = 'DIGTU000128',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr'
        );
        Task aTask = new Task(cel_Customer_Task_Type__c = 'VOC-GG', whatid = aDig.id);
        Account aCh = new Account(
            FirstName = 'Test2',
            LastName = 'Account2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr2l2',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_ext_account_id__c = 'CHTU000714',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr'
        );
        Task aTaskc = new Task(cel_Customer_Task_Type__c = 'VOC-GG', whatid = aCh.id);
        insert aTaskc;
        Test.startTest();
        insert aCh;
        insert aTask;
        insert (aDig);
        Test.stopTest();
        List<Account> masterccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000128' AND RecordTypeId = :personAccountRtID
        ];
        List<Task> digTasks = [SELECT id, cel_Customer_Task_Type__c FROM task WHERE whatid = :masterccts[0].id];
        //Test Merged fields to the master from highest ranked slave
        System.assertEquals('addr2l2', masterccts[0].cel_addr_1_line_2__c);
        System.assertEquals('FN test', masterccts[0].cel_firstname_2__c);
        System.assertEquals('LN test', masterccts[0].cel_lastname_2__c);
    }
    @isTest
    static void testMergeFlagEcoGuest() {
        // TODO find a way to isolate testing dataset
        //Testing the update of cel__is_eco_guest__c flag after merge
        //Case 1 : Master eco guest true and Slave eco guest false
        Account masterAccount = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            cel_ext_account_id__c = 'DIGTU000101706',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_is_eco_guest__c = true
        );

        Account slaveAccount = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            cel_ext_account_id__c = 'TU000173312',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_is_eco_guest__c = false
        );
        //Case 2 : Master eco guest true and Slave eco guest true
        Account masterAccount2 = new Account(
            FirstName = 'Test2',
            LastName = 'Account2',
            cel_ext_account_id__c = 'DIGTU000101707',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test2',
            cel_lastname_2__c = 'LN test2',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge2@test.fr',
            cel_is_eco_guest__c = true
        );
        insert masterAccount2;
        Account slaveAccount2 = new Account(
            FirstName = 'Test2',
            LastName = 'Account2',
            cel_ext_account_id__c = 'TU000173313',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test2',
            cel_lastname_2__c = 'LN test2',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge2@test.fr',
            cel_is_eco_guest__c = true
        );
        //Case 3 : Master eco guest false and Slave eco guest false
        Account masterAccount3 = new Account(
            FirstName = 'Test3',
            LastName = 'Account3',
            cel_ext_account_id__c = 'DIGTU000101708',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test3',
            cel_lastname_2__c = 'LN test3',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge3@test.fr',
            cel_is_eco_guest__c = false
        );
        insert masterAccount3;
        Account slaveAccount3 = new Account(
            FirstName = 'Test3',
            LastName = 'Account3',
            cel_ext_account_id__c = 'TU000173314',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge3@test.fr',
            cel_is_eco_guest__c = false
        );

        //Case 4 : Master eco guest false and Slave eco guest true
        Account masterAccount4 = new Account(
            FirstName = 'Test4',
            LastName = 'Account4',
            cel_ext_account_id__c = 'DIGTU000101709',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge4@test.fr',
            cel_is_eco_guest__c = false
        );
        insert masterAccount4;
        Account slaveAccount4 = new Account(
            FirstName = 'Test4',
            LastName = 'Account4',
            cel_ext_account_id__c = 'TU000173315',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge4@test.fr',
            cel_is_eco_guest__c = true
        );

        Test.startTest();
        insert masterAccount;
        insert slaveAccount;
        insert slaveAccount2;
        insert slaveAccount3;
        insert slaveAccount4;
        update masterAccount;
        Test.stopTest();
        /****** Case 1 Assertion****/
        List<Account> mastersList = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000101708' AND RecordTypeId = :personAccountRtID
        ];
        List<Account> slavesList = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'TU000173312'
        ];
        System.assertEquals(false, mastersList[0].cel_is_eco_guest__c);
        System.assertEquals(false, slavesList[0].cel_is_eco_guest__c);
        /****** Case 2 Assertion ****/
        List<Account> mastersList2 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000101707' AND RecordTypeId = :personAccountRtID
        ];
        List<Account> slavesList2 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'TU000173313'
        ];
        System.assertEquals(true, mastersList2[0].cel_is_eco_guest__c);
        System.assertEquals(true, slavesList2[0].cel_is_eco_guest__c);
        /****** Case 3 Assertion ****/
        List<Account> mastersList3 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000101708' AND RecordTypeId = :personAccountRtID
        ];
        List<Account> slavesList3 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'TU000173314'
        ];
        System.assertEquals(false, mastersList3[0].cel_is_eco_guest__c);
        System.assertEquals(false, slavesList3[0].cel_is_eco_guest__c);
        /****** Case 4 Assertion****/
        List<Account> mastersList4 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000101709' AND RecordTypeId = :personAccountRtID
        ];
        List<Account> slavesList4 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'TU000173312'
        ];
        System.assertEquals(false, mastersList4[0].cel_is_eco_guest__c);
        System.assertEquals(false, slavesList4[0].cel_is_eco_guest__c);
    }

    @isTest
    static void testExcludeGuestFromMerge() {
        //Case 4 : Master eco guest false and Slave eco guest true
        Account masterAccount1 = new Account(
            FirstName = 'Test1',
            LastName = 'Account1',
            cel_ext_account_id__c = 'DIGTU000101709',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge1@test.fr',
            cel_origine__c = '24S'
        );
        insert masterAccount1;
        Account masterAccount2 = new Account(
            FirstName = 'Test1',
            LastName = 'Account1',
            cel_ext_account_id__c = 'TU000173315',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge1@test.fr',
            cel_origine__c = '24S'
        );

        Test.startTest();
        insert masterAccount2;
        update masterAccount1;
        Test.stopTest();
        /****** Assertion****/
        Account master1 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000101709'
            LIMIT 1
        ];
        Account master2 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'TU000173315'
            LIMIT 1
        ];
        System.assertEquals(personAccountRtID, master1.RecordTypeId);
        System.assertEquals(personAccountRtID, master2.RecordTypeId);
    }

    @isTest
    static void testMergeOptinFields() {
        Account aDig = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_ext_account_id__c = 'DIGTU000128',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_optin_sms__c = false,
            cel_do_not_email__c = false,
            cel_legal_terms_consent__c = false ,
            cel_mandatory_data_consent__c = false ,
            cel_optional_data_consent__c = false , 
            cel_third_party_data_consent__c = false,
            cel_overseas_transfer_consent__c = false
        );
        Account aWCS = new Account(
            FirstName = 'Test2',
            cel_origine__c = 'WCS',
            LastName = 'Account2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr2l2',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_optin_sms__c = true,
            cel_do_not_email__c = true,
            cel_ext_account_id__c = 'CHTU000714',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_legal_terms_consent__c = true ,
            cel_mandatory_data_consent__c = true ,
            cel_optional_data_consent__c = true , 
            cel_third_party_data_consent__c = true,
            cel_overseas_transfer_consent__c = true
        );
        Test.startTest();
        insert aDig;
        Id[] fixedSearchResults = new List<Id>{ aDig.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert aWCS;
        List<Account> masterccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c,
            cel_legal_terms_consent__c,cel_mandatory_data_consent__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000128'
        ];
        List<Account> slaveccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c,
            cel_legal_terms_consent__c,cel_mandatory_data_consent__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714'
        ];

        //Test Merged optin fields to the master from highest ranked slave
        System.assertEquals(1, masterccts.size());
        System.assertEquals(personAccountRtID, masterccts.get(0).RecordTypeID);
        System.assertEquals(true, masterccts.get(0).cel_optin_sms__c);
        System.assertEquals(true, masterccts.get(0).cel_do_not_email__c);
        System.assertEquals(true, masterccts.get(0).cel_legal_terms_consent__c);
        System.assertEquals(true, masterccts.get(0).cel_mandatory_data_consent__c);

        System.assertEquals(1, slaveccts.size());
        System.assertEquals(slavePersonAccountRtID, slaveccts.get(0).RecordTypeID);
        Test.stopTest();
    }
    @isTest
    static void testOnBeforeInsert() {
        Cel_DataFactoryForTests.createCustomSettings();
        Cel_DataFactoryForTests.createTranscodifications(1, CEL_Constants.transcoAreaRtID);
        Cel_DataFactoryForTests.createTranscodifications(1, CEL_Constants.transcoTitleRtID);
        Cel_DataFactoryForTests.createStores(1);
        List<Account> accts = Cel_DataFactoryForTests.createAccounts(1);
        // Account with salutation and segment
        Account acc = new Account(
            FirstName = 'TestMaster1',
            LastName = 'TestName1',
            cel_segmentation__c = 'FASHC',
            cel_optin_sms__c = true,
            cel_salutation_label__c = 'MME',
            PersonEmail = 'test@test.fr',
            cel_nationality__c = 'FRA',
            cel_birthdate_day__c = 7,
            cel_birthdate_month__c = 12,
            cel_birthdate_year__c = 1991,
            cel_addr_1_country__c = 'FRA',
            cel_shoes__c = '35',
            cel_colourtone__c = 'BRI',
            cel_customer_store_code_creation__c = 'CN025',
            cel_creation_date__c = (date) date.today().addDays(2)
        );
        Account a = new Account(FirstName = 'Test', LastName = 'Nationality Null', RecordTypeID = CEL_Constants.peronAccountRtID);
        Test.startTest();
        insert acc;
        insert a;
        Test.stopTest();
        /****** Assertion****/
        Account aac2 = [SELECT Id, cel_nationality__c FROM Account WHERE LastName = 'Nationality Null' LIMIT 1];
        System.assertEquals(aac2.cel_nationality__c, '999', 'Nationality must be equal to 999');
        acc.cel_segmentation__c = 'FASHC';
        update acc;
        acc.cel_segmentation__c = 'PREREP';
        update acc;
    }

    @isTest
    static void testOnAfterInsert() {
        Id storeRtID = CEL_Constants.storeRtID;
        Account store = new Account(name = 'Store', recordtypeid = storeRtID, cel_addr_1_country__c = 'AUS', cel_store_code_Y2__c = 'A12');
        insert store;
        List<account> accts = new List<account>();

        Account a = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            Similar_Address__c = 'addr1---addr2',
            cel_similar_to_id__c = '123456'
        );
        Account b = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = null,
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            Similar_Address__c = 'addr1---addr2',
            cel_similar_to_id__c = '123456'
        );
        Account c = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = null,
            cel_nb_transactions_12_months__c = 100 + 1,
            cel_total_sales_12_months__c = 100,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            Similar_Address__c = 'addr1---addr2',
            cel_similar_to_id__c = '123456'
        );
        Account d = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 99,
            cel_total_sales_12_months__c = 100,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            Similar_Address__c = 'addr1---addr2',
            cel_similar_to_id__c = '123456'
        );
        insert (a);
        insert (b);
        insert (c);
        insert (d);
    }

    @isTest
    static void testOnBeforeUpdate() {
        Cel_DataFactoryForTests.createCustomSettings();
        Cel_DataFactoryForTests.createTranscodifications(1, CEL_Constants.transcoAreaRtID);
        Cel_DataFactoryForTests.createTranscodifications(1, CEL_Constants.transcoTitleRtID);
        List<Account> stores = Cel_DataFactoryForTests.createStores(1);
        List<Account> accts = Cel_DataFactoryForTests.createAccounts(1);
        Account a = accts.get(0);
        a.PersonBirthDate = Date.newInstance(1993, 10, 12);
        update a;
        Account s = stores.get(0);
        s.cel_addr_1_region__c = 'EMEA';
        update s;
        delete a;
        undelete a;
        Id storeRtID = CEL_Constants.storeRtID;
        Account store = new Account(
            name = 'Store',
            recordtypeid = storeRtID,
            cel_Store_Geocoding__Latitude__s = 17,
            cel_Store_Geocoding__Longitude__s = 17
        );
        insert store;
        Account customer = new Account(name = 'Customer', cel_Customer_Geocoding__Latitude__s = 13, cel_Customer_Geocoding__Longitude__s = 12);
        insert customer;
        customer.cel_Customer_Geocoding__Latitude__s = 12;
        update customer;
    }

    @isTest
    static void testOnAfterUpdate() {
        // List<Account> accts = Cel_DataFactoryForTests.createAccountsWithTask(3,3);
        List<account> accts = new List<account>();

        Account a = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr'
        );
        Account b = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 1,
            cel_total_sales_12_months__c = 100,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 0,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_validity__c = true,
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr'
        );

        accts.add(a);
        accts.add(b);
        //accts.add(c);
        //accts.add(d);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));

        insert (accts);
        Account ac = [SELECT Id FROM Account WHERE FirstName = 'Test' AND LastName = 'Account' LIMIT 1];
        //Account ac = accts.get(0);
        ac.ownerid = UserInfo.getUserId();
        Test.stopTest();
        update (ac);
    }

    @isTest
    static void testLookupMergeTransaction() {
        List<Cel_Transaction__c> transacs = new List<Cel_Transaction__c>();
        Account masterAccount1 = new Account(
            FirstName = 'Test1',
            LastName = 'Account1',
            cel_ext_account_id__c = 'TU000101709',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge1@test.fr'
        );
        insert masterAccount1;
        for (Integer k = 0; k < 250; k++) {
            transacs.add(
                new Cel_Transaction__c(
                    cel_transaction_real_date__c = date.today(),
                    cel_AccountId__c = masterAccount1.Id,
                    cel_transaction_accounting_date__c = System.Today()
                )
            );
        }
        insert transacs;
        Account masterAccount2 = new Account(
            FirstName = 'Test1',
            LastName = 'Account1',
            cel_ext_account_id__c = 'DIGTU000101709',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge1@test.fr'
        );

        Test.startTest();
        insert masterAccount2;
        update masterAccount1;
        Test.stopTest();
        /****** Assertion****/
        Account master1 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000101709'
            LIMIT 1
        ];
        Account master2 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'TU000101709'
            LIMIT 1
        ];
        System.assertEquals(personAccountRtID, master1.RecordTypeId);
        System.assertEquals(personAccountRtID, master2.RecordTypeId);
    }

    @isTest
    static void testUnsubscribeUseCase() {
        /*****************Use Case :unsubscribe ==> Test if optout date email 1/2 are updated********************** */
        Account account = new Account(
            FirstName = 'Ghab',
            LastName = 'Man',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_firstname_2__c = 'Man',
            cel_lastname_2__c = 'Ghab',
            cel_do_not_email__c = true,
            cel_second_email_optin__c = true,
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'unsubscribe@test.fr'
        );
        insert account;
        account.cel_do_not_email__c = false;
        account.cel_second_email_optin__c = false;
        Test.startTest();
        update account;
        Test.stopTest();
        Account acc = [
            SELECT
                Id,
                cel_do_not_email__c,
                cel_second_email_optin__c,
                cel_date_optout_email1__c,
                cel_date_optout_email2__c,
                FirstName,
                LastName,
                cel_firstname_2__c,
                cel_lastname_2__c,
                cel_addr_1_line_2__c
            FROM Account
            WHERE id = :account.Id
        ];
        System.assertNotEquals(null, acc.cel_date_optout_email1__c);
        System.assertNotEquals(null, acc.cel_date_optout_email2__c);
    }

    @istest
    static void TestUpdateMainStore() {
        List<Account> AccountToUpdate = new List<Account>();
        Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
        insert aContact;
        Account aAccount = new Account(
            FirstName = 'Fname',
            LastName = 'Lname',
            cel_customer_main_store__c = 'FR009',
            cel_segmentation__c = 'VIC',
            cel_main_sa__c = aContact.id
        );
        insert aAccount;
        Account bAccount = new Account(
            FirstName = 'Fname',
            LastName = 'Lname',
            cel_customer_main_store__c = 'FR009',
            cel_segmentation__c = 'VIC',
            cel_main_sa__c = aContact.id
        );
        insert bAccount;
        Contact bContact = new Contact(FirstName = 'Fname2', LastName = 'Lname2');
        insert bContact;
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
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
        insert u;
        cel_reassigned_SA__c rMain = new cel_reassigned_SA__c(cel_main_sa_recommended__c = 'USER.ID', cel_customer__c = aAccount.id);
        insert rMain;
        Task aTask = [SELECT Id, cel_reassigned_SA__c, cel_Activity_Status__c FROM Task WHERE cel_customer_task_type__c = 'TCR' LIMIT 1];
        System.assertEquals(aTask.cel_reassigned_SA__c, rMain.id);
        aAccount.cel_main_sa__c = bContact.id;
        bAccount.cel_main_sa__c = bContact.id;
        AccountToUpdate.add(aAccount);
        AccountToUpdate.add(bAccount);
        update AccountToUpdate;
        Task bTask = [
            SELECT Id, cel_reassigned_SA__c, cel_Activity_Status__c
            FROM Task
            WHERE cel_customer_task_type__c = 'TCR' AND whatid = :aAccount.id
            LIMIT 1
        ];
        system.assertequals(bTask.cel_Activity_Status__c, 'DONE');
    }
    @isTest
    static void testAccountSrouce() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_API_INTEGRATION_USER, 'API_Integration_User');
        System.runAs(owner) {
            test.startTest();
            Account accountTest = new Account(
                FirstName = 'TASrouce',
                LastName = 'TASrouce1',
                cel_segmentation__c = 'FASHC',
                PersonEmail = 'TASource@test.fr'
            );
            insert accountTest;
            test.stopTest();
            Account aAccount1 = [SELECT Id, AccountSource, PersonEmail FROM Account WHERE FirstName = 'TASrouce' AND LastName = 'TASrouce1' LIMIT 1];
            System.assertEquals(null, aAccount1.AccountSource, 'Account Source Should be null !!!');
        }

    }

    @isTest
    static void updateTask() {
        test.startTest();
        User u;
        User u1;
        Account a;
        Account a1;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(thisUser) {
            Contact bContact = new Contact(FirstName = 'Fname2', LastName = 'Lname2');
            insert bContact;
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
            List<User> listeUsers = new List<User>();
            List<Account> listeAccounts = new List<Account>();
            List<Task> listeTasks = new List<Task>();
            u = new User(
                alias = 'test123',
                email = 'test1234@celine.fr',
                cel_UserCube_ID__c = 'test2',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                cel_Retail_User_Spoken_Language__c = 'JPN',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                cel_CEGID_Retail_User_Code__c = 'USER.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = bContact.id
            );
            listeUsers.add(u);
            u1 = new User(
                alias = 'test1',
                email = 'test1@celine.fr',
                cel_UserCube_ID__c = 'test3',
                emailencodingkey = 'UTF-8',
                profileid = storemanager.id,
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                cel_Retail_User_Spoken_Language__c = 'FRE',
                localesidkey = 'fr_FR_EURO',
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test1',
                cel_CEGID_Retail_User_Code__c = 'USER1.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = bContact.id
            );
            listeUsers.add(u1);
            insert listeUsers;
            a = new Account(
                FirstName = 'Test11',
                LastName = 'Account11',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'merge@test.fr'
            );
            listeAccounts.add(a);
            a1 = new Account(
                FirstName = 'Test111',
                LastName = 'Account111',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'merge1@test.fr'
            );
            listeAccounts.add(a1);
            insert listeAccounts;
            Campaign cm = new Campaign(name = 'Test', Clienteling_Actions_History__c = a.id);
            insert cm;
            cel_Campaign_Member_Status__c cp = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = cm.id);
            insert cp;
            Task aTask = new Task(whatid = a.id, cel_CAM__c = true, cel_CAM_ID__c = cp.Id, cel_Customer_Task_Type__c = 'CAM');
            Task aTask1 = new Task(cel_Customer_Task_Type__c = 'SVA', whatid = a.id, subject = 'BCD');
            Task aTask2 = new Task(cel_Customer_Task_Type__c = 'TCB', whatid = a1.id, subject = 'BCD');
            listeTasks.add(aTask);
            listeTasks.add(aTask1);
            listeTasks.add(aTask2);
            insert listeTasks;
        }
        System.runAs(u) {
            Account ac = [SELECT Id, ownerid, cel_addr_1_line_1__c FROM Account WHERE FirstName = 'Test11' AND LastName = 'Account11' LIMIT 1];
            User ud = [SELECT Id FROM User WHERE email = 'test1234@celine.fr' AND alias = 'test123' LIMIT 1];
            Account ac1 = [SELECT Id, ownerid FROM Account WHERE FirstName = 'Test111' AND LastName = 'Account111' LIMIT 1];
            User ud1 = [SELECT Id FROM User WHERE email = 'test1@celine.fr' AND alias = 'test1' LIMIT 1];
            ac.ownerid = ud.Id;
            ac.cel_addr_1_line_1__c = 'addr1LL1';
            ac1.ownerid = ud1.Id;
            update (ac);
            update (ac1);
        }
        test.stopTest();
        Task aTaskT = [SELECT id, Status FROM Task WHERE cel_Customer_Task_Type__c = 'CAM' LIMIT 1];
        Task aTaskT2 = [SELECT id, Subject FROM Task WHERE cel_Customer_Task_Type__c = 'SVA' LIMIT 1];
        Task aTaskT3 = [SELECT id, Subject FROM Task WHERE cel_Customer_Task_Type__c = 'TCB' LIMIT 1];
        System.assertEquals('CLOSED', aTaskT.Status, 'Status should be equal to closed !!!');
        String subjectJPN = Cel_Task_Bundle.taskTypes.get('SVA').get('JPN').get('subject');
        System.assertEquals(subjectJPN, aTaskT2.Subject, 'Subject should be in Japanese Language!!!');
        System.assertEquals(
            'Best Client Birthday',
            aTaskT3.Subject,
            'Subject should be equal to topClientsBirthdayTask subject where language = ENG !!!'
        );
    }
    @isTest
    static void vrByPassTest() {
        test.startTest();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User userWithBypass = new User(
            alias = 'usWBypas',
            email = 'userWithBypass@celine.fr',
            cel_UserCube_ID__c = 'WBypass',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            cel_Retail_User_Spoken_Language__c = 'JPN',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'bPAss',
            cel_CEGID_Retail_User_Code__c = 'USER1.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );

        User userWithoutBypass = new User(
            alias = 'uWBypas',
            email = 'userWithoutBypass@celine.fr',
            cel_UserCube_ID__c = 'WtBypass',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            cel_Retail_User_Spoken_Language__c = 'JPN',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'NbPAss',
            cel_CEGID_Retail_User_Code__c = 'USER2.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName()
        );

        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert userWithBypass;
            insert userWithoutBypass;

            //    Given user w/permissions userWithBypass
            PermissionSet psbypass = new PermissionSet(Label = 'BypassVR', Name = 'BypassVR');
            insert psbypass;
            SetupEntityAccess sea = new SetupEntityAccess(
                ParentId = psbypass.Id,
                SetupEntityId = [SELECT Id FROM CustomPermission WHERE DeveloperName = 'ByPassValidationRule'].get(0).Id
            );
            insert sea;
            PermissionSetAssignment psa = new PermissionSetAssignment(AssigneeId = userWithBypass.Id, PermissionSetId = psbypass.Id);
            insert psa;
            //    Given user w/permissions userWithoutBypass
            PermissionSet psnobypass = new PermissionSet(Label = 'NoBypassVR', Name = 'NoBypassVR');
            insert psnobypass;
            PermissionSetAssignment psa2 = new PermissionSetAssignment(AssigneeId = userWithoutBypass.Id, PermissionSetId = psnobypass.Id);
            insert psa2;
        }

        System.runAs(userWithBypass) {
            Account a1 = new Account(
                FirstName = 'TestAccountBypass',
                LastName = 'Account111',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'merge1@test.fr',
                cel_birthdate_year__c = date.today().YEAR() + 1
            );
            insert a1;
        }

        System.runAs(userWithoutBypass) {
            Account a2 = new Account(
                FirstName = 'TestAccountNoBypass',
                LastName = 'Account111',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'merge1@test.fr',
                cel_birthdate_year__c = date.today().YEAR() + 1
            );

            try {
                insert a2;
            } catch (DmlException e) {
                System.assertEquals(
                    'Insert failed. First exception on row 0; first error: FIELD_CUSTOM_VALIDATION_EXCEPTION, Vous devez fournir une année inferieure à l\'année en cours: []',
                    e.getMessage()
                );
                System.assertEquals('FIELD_CUSTOM_VALIDATION_EXCEPTION', e.getDmlStatusCode(0));
            }
        }
        test.stopTest();
        List<Account> acBypass = [SELECT Id, ownerid, cel_addr_1_line_1__c FROM Account WHERE FirstName = 'TestAccountBypass'];
        List<Account> acNoBypass = [SELECT Id, ownerid, cel_addr_1_line_1__c FROM Account WHERE FirstName = 'TestAccountNoBypass'];
        System.assertEquals(acBypass.size(), 1, 'One account must be created');
        System.assertEquals(acNoBypass.size(), 0, 'No account must be created');
    }

    @istest
    static void TestUpdateStoreFields() {
        Account aAccount = new Account(Name = 'test', RecordTypeId = CEL_Constants.storeRtID, cel_store_manager_phone__c = '0000000');
        insert aAccount;
        Contact bContact = new Contact(FirstName = 'Fname2', LastName = 'Lname2');
        insert bContact;
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Lname',
            Firstname = 'Fname',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            cel_CEGID_Retail_User_Code__c = 'USER.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = bContact.id
        );
        insert u;
        Test.startTest();
        aAccount.cel_store_manager_fullname__c = 'Fname Lname';
        update aAccount;
        Test.stopTest();
        Account Acc = [
            SELECT cel_store_manager_fullname__c, cel_store_manager_firstname__c, cel_store_manager_lastname__c, cel_store_manager_email__c
            FROM Account
            WHERE cel_store_manager_fullname__c != NULL
            LIMIT 1
        ];
        User us = [SELECT Name, firstName, lastName, FederationIdentifier FROM User WHERE Firstname = 'Fname' LIMIT 1];
        system.assertequals(Acc.cel_store_manager_firstname__c, us.firstName, 'Names should be equals');
        system.assertequals(Acc.cel_store_manager_lastname__c, us.lastName, 'lastNames should be equals');
        system.assertequals(Acc.cel_store_manager_email__c, us.FederationIdentifier, 'Emails should be equals');
    }

    @istest
    static void TestControleMasterSansCegidId() {
        Account testMaster = new Account(
            RecordTypeId = personAccountRtID,
            FirstName = 'Master',
            LastName = 'WithoutCegidId',
            PersonEmail = 'Master@test.fr'
        );
        Account testMaster1 = new Account(
            RecordTypeId = personAccountRtID,
            FirstName = 'Master',
            LastName = 'WithCegidId',
            PersonEmail = 'Master1@test.fr',
            cel_ext_account_id__c = '125xx'
        );
        insert testMaster;
        insert testMaster1;
        Account Acc = [
            SELECT cel_ext_account_id__c, cel_do_not_display__c
            FROM Account
            WHERE LastName = 'WithoutCegidId'
            LIMIT 1
        ];
        Account Acc1 = [
            SELECT cel_ext_account_id__c, cel_do_not_display__c
            FROM Account
            WHERE LastName = 'WithCegidId'
            LIMIT 1
        ];
        system.assertequals(Acc.cel_do_not_display__c, true, 'the master without cegid id should not be displayed');
        system.assertequals(Acc1.cel_do_not_display__c, false, 'the master with cegid id should  be displayed');
    }

    @istest
    static void testSetLocalCustomer() {
        Test.startTest();

        List<Account> accounts = new List<Account>();
        Account clientFR = new Account(
            FirstName = 'Client',
            LastName = 'FRANCE',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_addr_1_line_1__c = 'ADDR_1_LINE_1',
            cel_addr_1_zipcode__c = '75001',
            cel_addr_1_country__c = 'FRA',
            cel_customer_local_type__c = 'True'

        );

        Account clientMC = new Account(
            FirstName = 'Client',
            LastName = 'MONACO',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_addr_1_line_1__c = 'ADDR_1_LINE_1',
            cel_addr_1_zipcode__c = '75001',
            cel_addr_1_country__c = 'MCO',
            cel_customer_local_type__c = 'true'
        );

        Account clientNotLocal = new Account(
            FirstName = 'Client',
            LastName = 'NOT LOCAL',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_addr_1_line_1__c = 'ADDR_1_LINE_1',
            cel_addr_1_zipcode__c = '75001',
            cel_addr_1_country__c = 'DEU',
            cel_customer_local_type__c = 'false'

        );
        accounts.add(clientFR);
        accounts.add(clientMC);
        accounts.add(clientNotLocal);
        insert accounts;
        Test.stopTest();

        Account anAccountFR = [SELECT Id, cel_local_customer__c FROM Account WHERE FirstName = 'Client' AND LastName = 'FRANCE' LIMIT 1];
        Account anAccountMC = [SELECT Id, cel_local_customer__c FROM Account WHERE FirstName = 'Client' AND LastName = 'MONACO' LIMIT 1];
        Account anAccountNL = [SELECT Id, cel_local_customer__c FROM Account WHERE FirstName = 'Client' AND LastName = 'NOT LOCAL' LIMIT 1];

        system.assertequals(true, anAccountFR.cel_local_customer__c, 'Client from FRANCE should have local customer = true !!!');
        system.assertequals(true, anAccountMC.cel_local_customer__c, 'Client from MONACO should have local customer = true !!!');
        system.assertequals(false, anAccountNL.cel_local_customer__c, 'Client NOT LOCAL should have local customer = false !!!');
    }
    //This test is for the calculation of client gender.
    @IsTest
    static void ClientGenderTest() {
        List<Account> Accounts = new List<Account>();
        Account anAccount = new Account(
            FirstName = 'Man',
            LastName = 'Gender',
            cel_ext_account_id__c = 'DIG0001XBB',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_Gender__c = 'M'
        );
        Accounts.add(anAccount);
        Account anAccount2 = new Account(
            FirstName = 'Female',
            LastName = 'Gender',
            cel_ext_account_id__c = 'DIG0001XBB0',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_Gender__c = 'F'
        );
        Accounts.add(anAccount2);
        Account anAccount3 = new Account(
            FirstName = 'Man',
            LastName = 'Salutation SHK',
            cel_ext_account_id__c = 'DIG0001XBB1',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            Salutation = 'SHK'
        );
        Accounts.add(anAccount3);
        Account anAccount4 = new Account(
            FirstName = 'Female',
            LastName = 'Salutation MLE',
            cel_ext_account_id__c = 'DIG0001XBB2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            Salutation = 'MLE'
        );
        Accounts.add(anAccount4);
        Account anAccount5 = new Account(
            FirstName = 'No gender',
            LastName = 'Salutation DR',
            cel_ext_account_id__c = 'DIG0001XBB3',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            Salutation = 'DR'
        );
        Accounts.add(anAccount5);
        insert Accounts;
        Account testaccount1 = [
            SELECT FirstName, LastName, cel_gender_calculated__c
            FROM Account
            WHERE FirstName = 'Man' AND LastName = 'Gender'
            LIMIT 1
        ];
        Account testaccount2 = [
            SELECT FirstName, LastName, cel_gender_calculated__c
            FROM Account
            WHERE FirstName = 'Female' AND LastName = 'Gender'
            LIMIT 1
        ];
        Account testaccount3 = [
            SELECT FirstName, LastName, cel_gender_calculated__c
            FROM Account
            WHERE FirstName = 'MAN' AND LastName = 'Salutation SHK'
            LIMIT 1
        ];
        Account testaccount4 = [
            SELECT FirstName, LastName, cel_gender_calculated__c
            FROM Account
            WHERE FirstName = 'Female' AND LastName = 'Salutation MLE'
            LIMIT 1
        ];
        Account testaccount5 = [
            SELECT FirstName, LastName, cel_gender_calculated__c
            FROM Account
            WHERE FirstName = 'No gender' AND LastName = 'Salutation DR'
            LIMIT 1
        ];
        Assert.areEqual('M', testaccount1.cel_gender_calculated__c, 'Gender should be Man!');
        Assert.areEqual('F', testaccount2.cel_gender_calculated__c, 'Gender shouled be female!');
        Assert.areEqual('M', testaccount3.cel_gender_calculated__c, 'Gender should be Man!');
        Assert.areEqual('F', testaccount4.cel_gender_calculated__c, 'Gender shouled be female');
        Assert.areEqual('NA', testaccount5.cel_gender_calculated__c, 'Gender shouled be NA!');
    }

    @IsTest
    static void SkipMainStoreMainSACalculationTest() {
        test.startTest();
        List<Account> Accounts = new List<Account>();
        Account aStoreTest = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'France store',
            cel_addr_1_country__c = 'FRA',
            cel_store_code_Y2__c = 'FR005',
            cel_store_status__c = 'Open'
        );
        insert aStoreTest;
        Account aStoreTestClosed = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'France store',
            cel_addr_1_country__c = 'FRA',
            cel_store_code_Y2__c = 'FR006',
            cel_store_status__c = 'Closed'
        );
        insert aStoreTestClosed;
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
        insert aContact;
        User u = new User(
            alias = 'test123',
            email = 'test12345@celine.fr',
            cel_UserCube_ID__c = 'test25',
            emailencodingkey = 'UTF-8',
            profileid = storemanager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test123',
            cel_CEGID_Retail_User_Code__c = 'USER9.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = aContact.id
        );
        insert u;
        Account anAccount = new Account(
            FirstName = 'Client',
            LastName = 'Calculation',
            cel_ext_account_id__c = 'DIG0001XBC',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_know_your_client_SA_ID__c = 'Client SA ID is known',
            cel_main_store__c = aStoreTest.Id,
            OwnerId = u.id
        );
        Accounts.add(anAccount);
        Account anAccount2 = new Account(
            FirstName = 'Client',
            LastName = 'Skip',
            cel_ext_account_id__c = 'DIG0001XBC0',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_main_store__c = aStoreTest.Id,
            OwnerId = u.id
        );
        Accounts.add(anAccount2);
        Account anAccount3 = new Account(
            FirstName = 'Client',
            LastName = 'Calculation after update',
            cel_ext_account_id__c = 'DIG0001XBC1',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_main_store__c = aStoreTest.Id,
            OwnerId = u.id
        );
        Accounts.add(anAccount3);
        Account anAccount4 = new Account(
            FirstName = 'Client',
            LastName = 'Skip after update',
            cel_ext_account_id__c = 'DIG0001XBC2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_know_your_client_SA_ID__c = 'Client SA ID is known before update',
            cel_main_store__c = aStoreTest.Id,
            OwnerId = u.id
        );
        Accounts.add(anAccount4);
        Account anAccount5 = new Account(
            FirstName = 'Client',
            LastName = 'Skip non store',
            cel_ext_account_id__c = 'DIG0001XBC3',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_know_your_client_SA_ID__c = 'Client SA ID is known',
            OwnerId = u.id
        );
        Accounts.add(anAccount5);
        Account anAccount6 = new Account(
            FirstName = 'Client',
            LastName = 'Skip store inactif',
            cel_ext_account_id__c = 'DIG0001XBC5',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_know_your_client_SA_ID__c = 'Client SA ID is known',
            cel_main_store__c = aStoreTestClosed.Id,
            OwnerId = u.id
        );
        Accounts.add(anAccount6);
        insert Accounts;
        anAccount3.cel_know_your_client_SA_ID__c = 'Client SA ID is known after update';
        update anAccount3;
        anAccount4.cel_know_your_client_SA_ID__c = '';
        update anAccount4;
        Account testaccount1 = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Calculation'
            LIMIT 1
        ];
        Account testaccount2 = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Skip'
            LIMIT 1
        ];
        Account testaccount3 = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Calculation after update'
            LIMIT 1
        ];
        Account testaccount4 = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Skip after update'
            LIMIT 1
        ];
        Account testaccount5 = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Skip non store'
            LIMIT 1
        ];
        Account testaccount6 = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Skip store inactif'
            LIMIT 1
        ];
        test.stopTest();
        Assert.areEqual(true, testaccount1.cel_skip_main_store_main_SA_calculation__c, 'Main store / Main SA should be calculated!');
        Assert.areEqual(false, testaccount2.cel_skip_main_store_main_SA_calculation__c, 'Main store / Main SA should be not calculated!');
        Assert.areEqual(true, testaccount3.cel_skip_main_store_main_SA_calculation__c, 'Main store / Main SA should be calculated!');
        Assert.areEqual(false, testaccount4.cel_skip_main_store_main_SA_calculation__c, 'Main store / Main SA should be not calculated!');
        Assert.areEqual(
            false,
            testaccount5.cel_skip_main_store_main_SA_calculation__c,
            'Main store / Main SA should be not calculated because no main store!'
        );
        Assert.areEqual(
            false,
            testaccount6.cel_skip_main_store_main_SA_calculation__c,
            'Main store / Main SA should be not calculated, store inactif!'
        );

        testaccount1.cel_override_main_store_SA_calculation__c = 'N';
        update testaccount1;
        Account testaccount1N = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Calculation'
            LIMIT 1
        ];
        Assert.areEqual(
            false,
            testaccount1N.cel_skip_main_store_main_SA_calculation__c,
            'Main store / Main SA should be calculated, Override is false!'
        );

        testaccount1N.cel_override_main_store_SA_calculation__c = 'Y';
        update testaccount1N;
        Account testaccount1Y = [
            SELECT FirstName, LastName, cel_skip_main_store_main_SA_calculation__c, cel_override_main_store_SA_calculation__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'Calculation'
            LIMIT 1
        ];
        Assert.areEqual(
            true,
            testaccount1Y.cel_skip_main_store_main_SA_calculation__c,
            'Main store / Main SA should be not calculated, Override is true'
        );
    }

    @IsTest
    static void clearCustomerEmailTest() {
        test.startTest();
        List<Account> Accounts = new List<Account>();
        List<Account> AccountsToUpdate = new List<Account>();
        Account anAccount = new Account(
            FirstName = 'Client',
            LastName = 'ToClear',
            cel_ext_account_id__c = 'DIG0001XBC0',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_PersonEmail__c = 'test@todelete.com'
        );
        Accounts.add(anAccount);
        Account anAccount1 = new Account(
            FirstName = 'Client',
            LastName = 'ToClear1',
            cel_ext_account_id__c = 'DIG0001XBC1',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'test1@todelete.com'
        );
        Accounts.add(anAccount1);
        Account anAccount2 = new Account(
            FirstName = 'Client',
            LastName = 'NotToClear',
            cel_ext_account_id__c = 'DIG0001XBC2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'test@test.com'
        );
        Accounts.add(anAccount2);
        insert Accounts;
        anAccount.cel_PersonEmail__c = 'delete@delete.com';
        AccountsToUpdate.add(anAccount);
        anAccount1.cel_email_2__c = 'delete@delete.com';
        AccountsToUpdate.add(anAccount1);
        anAccount2.cel_email_2__c = 'test@delete.com';
        AccountsToUpdate.add(anAccount2);
        update AccountsToUpdate;
        test.stopTest();
        Account testaccount1 = [
            SELECT FirstName, LastName, cel_PersonEmail__c, cel_email_2__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'ToClear'
            LIMIT 1
        ];
        Account testaccount2 = [
            SELECT FirstName, LastName, cel_PersonEmail__c, cel_email_2__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'ToClear1'
            LIMIT 1
        ];
        Account testaccount3 = [
            SELECT FirstName, LastName, cel_PersonEmail__c, cel_email_2__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'NotToClear'
            LIMIT 1
        ];
        Assert.areEqual(null, testaccount1.cel_PersonEmail__c, 'Person email should be empty!');
        Assert.areEqual(null, testaccount2.cel_email_2__c, 'email 2 should be empty!');
        Assert.areEqual('test@delete.com', testaccount3.cel_email_2__c, 'email should not be null!');
    }
    @IsTest
    static void testClientDoNotDisplay() {
        test.startTest();
        List<Account> Accounts = new List<Account>();
        Account anAccount = new Account(
            FirstName = 'Client',
            LastName = 'ToDisplay',
            RecordTypeID = CEL_Constants.slavePersonAccountRtID,
            cel_segmentation__c = 'PR',
            cel_is_eco_guest__c = true,
            cel_origine__c = 'GNO'
        );
        Accounts.add(anAccount);
        Account anAccount1 = new Account(
            FirstName = 'Client',
            LastName = 'ToDisplay1',
            RecordTypeID = CEL_Constants.slavePersonAccountRtID,
            cel_segmentation__c = 'PR',
            cel_origine__c = 'NLS'
        );
        Accounts.add(anAccount1);
        Account anAccount2 = new Account(
            FirstName = 'Client',
            LastName = 'NotToDisplay',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = 'DGIX001',
            cel_segmentation__c = 'VIC',
            cel_origine__c = 'NLS'
        );
        Accounts.add(anAccount2);
        insert Accounts;
        test.stopTest();
        Account testaccount1 = [
            SELECT FirstName, LastName, cel_do_not_display__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'ToDisplay'
            LIMIT 1
        ];
        Account testaccount2 = [
            SELECT FirstName, LastName, cel_do_not_display__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'ToDisplay1'
            LIMIT 1
        ];
        Account testaccount3 = [
            SELECT FirstName, LastName, cel_do_not_display__c
            FROM Account
            WHERE FirstName = 'Client' AND LastName = 'NotToDisplay'
            LIMIT 1
        ];
        Assert.areEqual(true, testaccount1.cel_do_not_display__c, 'client should be displayed');
        Assert.areEqual(true, testaccount2.cel_do_not_display__c, 'client should be displayed!');
        Assert.areEqual(false, testaccount3.cel_do_not_display__c, 'client should not be displayed!');
    }
    @IsTest
    static void testCcareEmailActive() {
        List<Account> Accounts = new List<Account>();
        Account anAccount = new Account(
            Name = 'inactive store',
            cel_store_code_Y2__c = 'USW03',
            RecordTypeID = CEL_Constants.storeRtID,
            cel_store_distribution_channel__c = 'DIGITAL',
            cel_store_status__c = 'Open'
        );
        Accounts.add(anAccount);
        Account anAccount1 = new Account(
            Name = 'active store',
            cel_store_code_Y2__c = 'USW02',
            RecordTypeID = CEL_Constants.storeRtID,
            cel_store_distribution_channel__c = 'RETAIL',
            cel_store_status__c = 'Open'
        );
        Accounts.add(anAccount1);
        Account anAccount2 = new Account(
            Name = 'active store1',
            cel_store_code_Y2__c = 'USW01',
            RecordTypeID = CEL_Constants.storeRtID,
            cel_store_distribution_channel__c = 'OUTLET',
            cel_store_status__c = 'Open'
        );
        Accounts.add(anAccount2);
        Account anAccount3 = new Account(
            Name = 'active store2',
            cel_store_code_Y2__c = 'USW04',
            RecordTypeID = CEL_Constants.storeRtID,
            cel_store_distribution_channel__c = 'RE',
            cel_store_status__c = 'Open'
        );
        Accounts.add(anAccount3);
        Account anAccount4 = new Account(
            Name = 'active store4',
            cel_store_code_Y2__c = 'USW05',
            RecordTypeID = CEL_Constants.storeRtID,
            cel_store_distribution_channel__c = 'RE',
            cel_store_status__c = 'Closed'
        );
        Accounts.add(anAccount4);
        test.startTest();
        insert Accounts;
        test.stopTest();
        Account testaccount1 = [
            SELECT Name, cel_c_care_email_active__c
            FROM Account
            WHERE Name = 'active store1'
            LIMIT 1
        ];
        Account testaccount2 = [
            SELECT Name, cel_c_care_email_active__c
            FROM Account
            WHERE Name = 'active store'
            LIMIT 1
        ];
        Account testaccount3 = [
            SELECT Name, cel_c_care_email_active__c, cel_store_distribution_channel__c
            FROM Account
            WHERE Name = 'inactive store'
            LIMIT 1
        ];
        Account testaccount4 = [
            SELECT Name, cel_c_care_email_active__c, cel_store_distribution_channel__c
            FROM Account
            WHERE Name = 'active store2'
            LIMIT 1
        ];
        Account testaccount5 = [
            SELECT Name, cel_c_care_email_active__c
            FROM Account
            WHERE Name = 'active store4'
            LIMIT 1
        ];
        System.assertEquals(true, testaccount1.cel_c_care_email_active__c, 'store should be on email active true');
        System.assertEquals(true, testaccount2.cel_c_care_email_active__c, 'store should be on email active true');
        System.assertEquals(true, testaccount4.cel_c_care_email_active__c, 'store should be on email active true');
        System.assertEquals(false, testaccount3.cel_c_care_email_active__c, 'store should be on email active false');
        System.assertEquals(false, testaccount5.cel_c_care_email_active__c, 'store should be on email active false because store is closed');
        testaccount4.cel_store_distribution_channel__c = 'DIGITAL';
        update testaccount4;
        testaccount3.cel_store_distribution_channel__c = 'RE';
        update testaccount3;
        List<Account> accountsToTest = [SELECT Name, cel_c_care_email_active__c
            FROM Account
                                       	WHERE Name IN ('active store2','inactive store')];
        for (Account acc : accountsToTest){
            if (acc.Name == 'active store2') {
                System.assertEquals(false, acc.cel_c_care_email_active__c, 'store should be on email active false');
            } else {
                System.assertEquals(true, acc.cel_c_care_email_active__c, 'store should be on email active true');
            }
        }
    }
    @isTest
    static void skipMergeForChina() {
        Account masterAccount1 = new Account(
            FirstName = 'Test1',
            LastName = 'Account1',
            cel_ext_account_id__c = 'DIGTU000101709',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test4',
            cel_lastname_2__c = 'LN test4',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge1@test.fr',
            cel_customer_store_code_creation__c = 'CNW01'
        );
        insert masterAccount1;
        Account masterAccount2 = new Account(
            FirstName = 'Test1',
            LastName = 'Account1',
            cel_ext_account_id__c = 'TU000173315',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge1@test.fr',
            cel_customer_store_code_creation__c = 'FR001'
        );

        Test.startTest();
        Id[] fixedSearchResults = new List<Id>{ masterAccount1.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert masterAccount2;
        Test.stopTest();
        /****** Assertion****/
        Account master1 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000101709'
            LIMIT 1
        ];
        Account master2 = [
            SELECT Id, cel_is_eco_guest__c, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_lastname_2__c, cel_addr_1_line_2__c
            FROM Account
            WHERE cel_ext_account_id__c = 'TU000173315'
            LIMIT 1
        ];
        System.assertEquals(personAccountRtID, master1.RecordTypeId);
        System.assertEquals(personAccountRtID, master2.RecordTypeId);
    }

    @isTest
    static void testMergeWithKakaoId() {
        Account aDig = new Account(
            FirstName = 'Test Kakao',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_ext_account_id__c = 'DIGTU000128',
            cel_kakao_id__c = 'aKakaoID'
        );

        Account aWCS = new Account(
            FirstName = 'Test Kakao',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_ext_account_id__c = 'CHTU000714',
            cel_kakao_id__c = 'aKakaoID'
        );
        Account aWCSNoMerge = new Account(
            FirstName = 'TTest Kakao',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_ext_account_id__c = 'CHTU000711'
        );
        insert aDig;
        Test.startTest();
        Id[] fixedSearchResults = new List<Id>{ aDig.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert aWCS;
        insert aWCSNoMerge;
        Test.stopTest();
        List<Account> masterccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c IN ('DIGTU000128','CHTU000711')
        ];
        List<Account> slaveccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714'
        ];

        System.assertEquals(2, masterccts.size());
        System.assertEquals(personAccountRtID, masterccts.get(0).RecordTypeID);
        System.assertEquals(personAccountRtID, masterccts.get(1).RecordTypeID);
        System.assertEquals(1, slaveccts.size());
        System.assertEquals(slavePersonAccountRtID, slaveccts.get(0).RecordTypeID);
    }

    @isTest
    static void testMergeKakaoFields() {
        Account aDig = new Account(
            FirstName = 'Test Kakao',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_ext_account_id__c = 'DIGTU000128',
            cel_kakao_id__c = 'aKakaoID'

        );
        Account aWCS = new Account(
            FirstName = 'Test Kakao',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_ext_account_id__c = 'CHTU000714',
            cel_kakao_id__c = 'aKakaoID',
            cel_optin_kakao_friendtalk__c = true,
            cel_optin_kakao_alimtalk__c = true,
            cel_kr_connecting_information__c = 'merge this info'
        );
        insert aDig;
        Test.startTest();
        Id[] fixedSearchResults = new List<Id>{ aDig.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert aWCS;
        Test.stopTest();
        List<Account> masterccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_optin_kakao_friendtalk__c, cel_optin_kakao_alimtalk__c, cel_kr_connecting_information__c, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000128'
        ];
        List<Account> slaveccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714'
        ];
        System.assertEquals(true, masterccts.get(0).cel_optin_kakao_friendtalk__c);
        System.assertEquals(true, masterccts.get(0).cel_optin_kakao_alimtalk__c);
        System.assertEquals('merge this info', masterccts.get(0).cel_kr_connecting_information__c);
    }

    @isTest
    static void testMergeDueFeedbacks() {
        Account aDig = new Account(
            FirstName = 'Test Kakao',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_ext_account_id__c = 'DIGTU000128',
            cel_kakao_id__c = 'aKakaoID'

        );
        insert aDig;
        Account aWCS = new Account(
            FirstName = 'Test Kakao',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 30000,
            cel_ext_account_id__c = 'CHTU000714',
            cel_kakao_id__c = 'aKakaoID',
            cel_optin_kakao_friendtalk__c = true,
            cel_optin_kakao_alimtalk__c = true,
            cel_kr_connecting_information__c = 'merge this info'
        );
        insert aWCS;
        due__Diduenjoy_Feedback__c aFeedback = new due__Diduenjoy_Feedback__c(
            due__Account__c = aWCS.id,
            due__CreatedAt__c = Date.today(),
            due__Permalink__c = 'https://www.exampleforBGASQ.com',
            due__Profile__c = 'Admin',
                due__Custom_2__c ='TEST.D'
        );
        insert aFeedback;

        Test.startTest();
        Id[] fixedSearchResults = new List<Id>{ aDig.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        aWCS.cel_kr_connecting_information__c = 'merge this info!';
        update aWCS;
        Test.stopTest();
        List<Account> masterccts = [
                SELECT Id, RecordType.Name, FirstName, LastName, cel_optin_kakao_friendtalk__c, cel_optin_kakao_alimtalk__c, cel_kr_connecting_information__c, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000128'
        ];
        List<Account> slaveccts = [
            SELECT Id, RecordType.Name, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714'
        ];
            due__Diduenjoy_Feedback__c aFeedback2 = [SELECT Id, due__Account__c FROM due__Diduenjoy_Feedback__c WHERE due__Permalink__c = 'https://www.exampleforBGASQ.com' LIMIT 1];
            System.assertEquals('Master', masterccts.get(0).RecordType.Name,'This account should be Master !!!');
        System.assertEquals('Slave', slaveccts.get(0).RecordType.name, 'This account should be slave!!!');
            System.assertEquals(masterccts.get(0).Id, aFeedback2.due__Account__c,'Both ids should be equals mmm !!!');
    }
    @isTest
    static void testFormulaIsDueActive() {
        List<Account> stores = new List<Account>();
        Account aStoreCN1 = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            Name = 'China store 1',
            cel_store_code_Y2__c ='CN025',
            cel_store_status__c = 'Open'
        );
        Account aStoreCN2 = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            Name = 'China store 2',
            cel_store_code_Y2__c ='CN125',
            cel_store_status__c = 'Closed'
        );
        Account aStoreUSA = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            Name = 'USA store 1',
            cel_store_code_Y2__c ='USS01',
            cel_store_status__c = 'Future'
        );
        Account aStoreCA2 = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            Name = 'Canada store 2',
            cel_store_code_Y2__c ='CA013',
            cel_store_status__c = 'Closed'
        );
        stores.add(aStoreCN1);
        stores.add(aStoreCN2);
        stores.add(aStoreUSA);
        stores.add(aStoreCA2);
        insert stores;
        Test.startTest();
        aStoreCN1 = [
            SELECT Id, cel_is_DUE_VOC_active__c
            FROM Account
            WHERE Name = 'China store 1' AND cel_store_status__c = 'Open'
            LIMIT 1
        ];
        aStoreCN2 = [
            SELECT Id, cel_is_DUE_VOC_active__c
            FROM Account
            WHERE Name = 'China store 2' AND cel_store_status__c = 'Closed'
            LIMIT 1
        ];
        aStoreUSA = [
            SELECT Id, cel_is_DUE_VOC_active__c
            FROM Account
            WHERE Name = 'USA store 1' AND cel_store_status__c = 'Future'
            LIMIT 1
        ];
        aStoreCA2 = [
            SELECT Id, cel_is_DUE_VOC_active__c
            FROM Account
            WHERE Name = 'Canada store 2' AND cel_store_status__c = 'Closed'
            LIMIT 1
        ];
        Test.stopTest();

        system.assertequals(false, aStoreCN1.cel_is_DUE_VOC_active__c, 'Due VOC active should return false for CN !');
        system.assertequals(false, aStoreCN2.cel_is_DUE_VOC_active__c, 'Due VOC active should return false for CN !');
        system.assertequals(true, aStoreUSA.cel_is_DUE_VOC_active__c, 'Due VOC active should return true for USA !');
        system.assertequals(false, aStoreCA2.cel_is_DUE_VOC_active__c, 'Due VOC active should return false for Ca and status closed! ');
    }

    @isTest
    static void testLineFollower() {
        list <account> accounts = new List<Account>();
        Test.startTest();
        Account anAccount1 = new Account(
            LastName = 'Ghabriel',
            PersonEmail = 'jhon@test.fr',
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_line_id__c = '147859611',
            cel_ext_account_id__c = 'DIG009998'
        );
        Account anAccount2 = new Account(
            LastName = 'alan',
            PersonEmail = 'alan@test.fr',
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_line_id_tha__c = '147852369',
            cel_ext_account_id__c = 'DIG009588'
        );
        Account anAccount3 = new Account(
            LastName = 'François',
            PersonEmail = 'Francis@test.fr',
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = 'DIG889588'
        );
        Account anAccount4 = new Account(
            LastName = 'Frank',
            PersonEmail = 'Frank@test.fr',
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = 'DIG889852',
            cel_line_id_twn__c = '488652258'
        );
        accounts.add(anAccount1);
        accounts.add(anAccount2);
        accounts.add(anAccount3);
        accounts.add(anAccount4);

        insert accounts ;
        anAccount3.cel_line_id__c = '147852963';
        update anAccount3 ;
        Test.stopTest();
        Account accountJap = [SELECT Id, cel_line_follower__c,cel_line_follower_tha__c  FROM Account WHERE cel_ext_account_id__c = 'DIG009998' LIMIT 1];
        system.assertequals(true, accountJap.cel_line_follower__c, 'The account must be Line Follower Japan !');
        system.assertequals(false, accountJap.cel_line_follower_tha__c, 'The account must not  be Line Follower Thailand!');

        Account accountThai = [SELECT Id, cel_line_follower_tha__c,cel_line_follower__c  FROM Account WHERE cel_ext_account_id__c = 'DIG009588' LIMIT 1];
        system.assertequals(true, accountThai.cel_line_follower_tha__c, 'The account must be Line Follower Thailand !');
        system.assertequals(false, accountThai.cel_line_follower__c, 'The account must not  be Line Follower Japan!');

        Account account = [SELECT Id, cel_line_follower__c  FROM Account WHERE cel_ext_account_id__c = 'DIG889588' LIMIT 1];
        system.assertequals(true, account.cel_line_follower__c, 'The account must not  be Line Follower Japan!');

        Account accountTaiwan = [SELECT Id, cel_line_follower_twn__c FROM Account WHERE cel_ext_account_id__c = 'DIG889852' LIMIT 1];
        system.assertequals(true, accountTaiwan.cel_line_follower_twn__c, 'The account must be Line Follower Taiwan !');
    }

    @isTest
    static void testFormulaGeoAddrValidity() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'bypassCallGoogleApi' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = owner.Id, PermissionSetId = byPassPset.Id);
        insert permissionSetAssignment;
        System.runAs(owner){
            Test.startTest();
            List<Account> accounts = new List<Account>();
            Account acc1 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'DIG001011',
                cel_addr_1_line_1__c ='line1',
                cel_addr_1_city__c ='FRA',
                cel_addr_1_country__c = 'FRA',
                LastName = 'acc1'
            );
            Account acc2 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'DIG001012',
                cel_addr_1_line_1__c ='line2',
                cel_addr_1_zipcode__c = 'Zip',
                LastName = 'acc2'
            );
            Account acc3 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'DIG001013',
                cel_addr_1_city__c ='FRA',
                cel_addr_1_zipcode__c = 'Zip',
                LastName = 'acc3'
            );
            Account acc4 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'DIG001014',
                cel_addr_1_line_1__c ='Line4',
                cel_addr_1_city__c ='FRA',
                cel_addr_1_zipcode__c = 'Zip',
                cel_addr_1_country__c = 'FRA',
                LastName = 'acc4'
            );
            Account acc5 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = 'DIG001015',
                LastName = 'acc5'
            );
            accounts.add(acc1);
            accounts.add(acc2);
            accounts.add(acc3);
            accounts.add(acc4);
            accounts.add(acc5);
            insert accounts;
            Test.stopTest();
            Account acc11 = [
                SELECT Id, cel_geo_addr_validity__c
                FROM Account
                WHERE cel_ext_account_id__c = 'DIG001011'
                LIMIT 1
            ];
            Account acc12 = [
                SELECT Id, cel_geo_addr_validity__c
                FROM Account
                WHERE cel_ext_account_id__c = 'DIG001012'
                LIMIT 1
            ];
            Account acc13 = [
                SELECT Id, cel_geo_addr_validity__c
                FROM Account
                WHERE cel_ext_account_id__c = 'DIG001013'
                LIMIT 1
            ];
            Account acc14 = [
                SELECT Id, cel_geo_addr_validity__c
                FROM Account
                WHERE cel_ext_account_id__c = 'DIG001014'
                LIMIT 1
            ];
            Account acc15 = [
                SELECT Id, cel_geo_addr_validity__c
                FROM Account
                WHERE cel_ext_account_id__c = 'DIG001015'
                LIMIT 1
            ];
            system.assertequals(false, acc11.cel_geo_addr_validity__c, 'Geo validity must false cuz cel_addr_1_zipcode__c is null !');
            system.assertequals(false, acc12.cel_geo_addr_validity__c, 'Geo validity must false cuz cel_addr_1_zipcode__c is null !!');
            system.assertequals(false, acc13.cel_geo_addr_validity__c, 'Geo validity must false cuz cel_addr_1_zipcode__c is null !!!');
            system.assertequals(true, acc14.cel_geo_addr_validity__c, 'Geo validity must true cuz cel_addr 1 object is not null  !!!!');
            system.assertequals(false, acc15.cel_geo_addr_validity__c, 'Geo validity must false cuz cel_addr_1_zipcode__c is null !!!!!');
        }
    }


    @isTest
    static void testGlobalPercentCalculate() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'bypassCallGoogleApi' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = owner.Id, PermissionSetId = byPassPset.Id);
        insert permissionSetAssignment;
        System.runAs(owner){
            Test.startTest();
            Account accountPercentCalcul = new Account(
                FirstName = 'Juanne',
                LastName = 'Perce',
                Salutation = 'MME',
                cel_passeport_number__c = '123456',
                cel_addr_1_country__c = 'JPN',
                cel_addr_1_city__c = 'JPN',
                cel_nationality__c = 'FRA',
                PersonMobilePhone = '0123456789',
                PersonDoNotCall = true,
                cel_do_not_email__c = true,
                cel_line_id__c = '147859611',
                cel_kakao_id__c = 'aKakaoID',
                cel_wechat_id__c = 'wechatid',
                cel_birthdate_year__c = 1994,
                cel_birthdate_month__c = 01,
                cel_birthdate_day__c = 11,
                cel_addr_1_line_1__c = 'TUN',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_PersonEmail__c = 'Persetoto@test.com',
                cel_leisure__c = 'TRV',
                cel_celine_interests__c = 'STR',
                cel_professional_activity__c = 'ACM',
                cel_cross_group_consent__c= true,
                RecordTypeId = personAccountRtID
            );
            insert accountPercentCalcul;
            Test.stopTest();
            Account accountupdated = [SELECT Id, cel_Global_Note_Percent__c FROM Account WHERE FirstName = 'Juanne' AND LastName = 'Perce'];
            system.assertequals(100 , accountupdated.cel_Global_Note_Percent__c, 'Global Note Percent must be equals !!!');
        }
    }
    @istest
    static void testKYCClosedStore() {
        Test.startTest();
        Account aStoreFR = [
            SELECT Id
            FROM Account
            WHERE Name = 'France store' AND cel_addr_1_country__c = 'FRA' AND cel_store_code_Y2__c = 'FR001'
            LIMIT 1
        ];
        aStoreFR.cel_store_status__c = 'Open';
        update aStoreFR;
        Account client1 = new Account(
            FirstName = 'Client',
            LastName = 'MONACO',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_addr_1_line_1__c = 'ADDR_1_LINE_1',
            cel_addr_1_zipcode__c = '75001',
            cel_addr_1_country__c = 'MCO',
            cel_main_store__c = aStoreFR.Id,
            cel_know_your_client__c = true,
            cel_know_your_client_SA_ID__c = 'test12223654',
            cel_ext_account_id__c = 'EXT001'
        );
        insert client1;
        aStoreFR.cel_store_status__c = 'Closed';
        update aStoreFR;
        Test.stopTest();
        Account client = [
            SELECT Id, cel_know_your_client_SA_ID__c, cel_know_your_client__c
            FROM Account
            WHERE cel_ext_account_id__c = 'EXT001'
            LIMIT 1
        ];
        system.assertequals(null , client.cel_know_your_client_SA_ID__c, 'kyc sa id should pass to null !!!');
        system.assertequals(false , client.cel_know_your_client__c, 'kyc should pass to false !!!');
    }

    @isTest
    static void testDistributionChannelEmailActive() {
        Test.startTest();
        Account aStToUp = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'CEl store',
            cel_addr_1_country__c = 'FRA',
            cel_store_code_Y2__c = 'FR0022',
            cel_store_status__c = 'Open',
            cel_store_distribution_channel__c = 'DS'
        );
        insert aStToUp;
        aStToUp.cel_store_distribution_channel__c = 'RETAIL';
        update aStToUp;
        Account sTR = [
            SELECT Id, cel_c_care_email_active__c
            FROM Account
            WHERE Name = 'CEl store' AND cel_store_status__c = 'Open'
            LIMIT 1
        ];
        system.assertequals(true , sTR.cel_c_care_email_active__c, 'email active must be true !!!');
        sTR.cel_store_distribution_channel__c = 'DIGITAL';
        update sTR;
        Account sTR2 = [
            SELECT Id, cel_c_care_email_active__c
            FROM Account
            WHERE Name = 'CEl store' AND cel_store_status__c = 'Open'
            LIMIT 1
        ];
        system.assertequals(false , sTR2.cel_c_care_email_active__c, 'email active must be false !!!');
        Test.stopTest();
    }

    @isTest
    static void mergeWithLineThailandTest() {
        Account accountMaster = new Account(
            FirstName = 'Test Line',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 200,
            cel_ext_account_id__c = 'DIGTU000128',
            cel_line_id_tha__c = '147859611'
        );
        Account accountMaster2 = new Account(
            FirstName = 'Line japon thailand',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 200,
            cel_ext_account_id__c = 'DIGTU111128',
            cel_line_id_tha__c = '1478896',
            cel_line_id__c = '14785'
        );

        Account accountSlave = new Account(
            FirstName = 'Test Line',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_ext_account_id__c = 'CHTU000714',
            cel_line_id_tha__c = '147859611',
            cel_line_channel_id_tha__c = 'slave test'
        );
        Account accountSlave2 = new Account(
            FirstName = 'Line japon thailand',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_ext_account_id__c = 'ABCTU000714',
            cel_line_id_tha__c = '555555',
            cel_line_id__c = '14785'
        );

        insert new List<Account>{ accountMaster, accountMaster2 };
        Test.startTest();
        Id[] fixedSearchResults = new List<Id>{ accountMaster.Id, accountMaster2.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert accountSlave;
        insert accountSlave2;
        Test.stopTest();
        List<Account> masterccts = [
            SELECT Id, RecordTypeId, cel_line_channel_id_tha__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000128' AND RecordTypeId = :personAccountRtID
        ];
        System.assertEquals(1, masterccts.size(), 'There must be only one master account');

        List<Account> slaveccts = [
            SELECT Id, RecordTypeId, cel_line_channel_id_tha__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714' AND RecordTypeId = :slavePersonAccountRtID
        ];
        System.assertEquals(1, slaveccts.size(), 'the account must be merged ');

        system.assertEquals(
            slaveccts[0].cel_line_channel_id_tha__c,
            masterccts[0].cel_line_channel_id_tha__c,
            'Master thailand line channel id muste be equal slave thailand line channel id '
        );
        List<Account> acctMasterJaponThailand = [
            SELECT Id, RecordTypeId, cel_line_channel_id_tha__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU111128' AND RecordTypeId = :personAccountRtID
        ];
        System.assertEquals(1, acctMasterJaponThailand.size(), 'There must be only one master account');

        List<Account> acctSlaveJaponThailand = [
            SELECT Id, RecordTypeId, cel_line_channel_id_tha__c
            FROM Account
            WHERE cel_ext_account_id__c = 'ABCTU000714' AND RecordTypeId = :slavePersonAccountRtID
        ];
        System.assertEquals(1, acctSlaveJaponThailand.size(), 'the account must be merged ');
    }

    @isTest
    static void mergeWithLineTaiwanTest() {
        Account accountMaster = new Account(
            FirstName = 'Test Line taiwan',
            LastName = 'Account taiwan ',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 200,
            cel_ext_account_id__c = 'DIGTU000999',
            cel_line_id_twn__c = '147859611'
        );
        Account accountMaster2 = new Account(
            FirstName = 'Line taiwan thailand',
            LastName = 'Account taiwan ',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 200,
            cel_ext_account_id__c = 'DIGTU111198',
            cel_line_id_tha__c = '1478896',
            cel_line_id_twn__c = '14785'
        );

        Account accountSlave = new Account(
            FirstName = 'Test Line taiwan',
            LastName = 'Account taiwan ',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_ext_account_id__c = 'CHTU000777',
            cel_line_id_twn__c = '147859611',
            cel_line_channel_id_twn__c = 'slave taiwan test'
        );
        Account accountSlave2 = new Account(
            FirstName = 'Line taiwan thailand',
            LastName = 'Account taiwan',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_ext_account_id__c = 'ABCTU000784',
            cel_line_id_tha__c = '555555',
            cel_line_id_twn__c = '14785'
        );

        insert new List<Account>{ accountMaster, accountMaster2 };
        Test.startTest();
        Id[] fixedSearchResults = new List<Id>{ accountMaster.Id, accountMaster2.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert accountSlave;
        insert accountSlave2;
        Test.stopTest();
        List<Account> masterccts = [
            SELECT Id, RecordTypeId, cel_line_channel_id_twn__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000999' AND RecordTypeId = :personAccountRtID
        ];
        System.assertEquals(1, masterccts.size(), 'There must be only one master account');

        List<Account> slaveccts = [
            SELECT Id, RecordTypeId, cel_line_channel_id_twn__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000777' AND RecordTypeId = :slavePersonAccountRtID
        ];
        System.assertEquals(1, slaveccts.size(), 'the account must be merged ');

        system.assertEquals(
            slaveccts[0].cel_line_channel_id_twn__c,
            masterccts[0].cel_line_channel_id_twn__c,
            'Master taiwan line channel id muste be equal slave taiwan line channel id '
        );
        List<Account> acctMasterTaiwanThailand = [
            SELECT Id, RecordTypeId, cel_line_channel_id_twn__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU111198' AND RecordTypeId = :personAccountRtID
        ];
        System.assertEquals(1, acctMasterTaiwanThailand.size(), 'There must be only one master account');

        List<Account> acctSlaveTaiwanThailand = [
            SELECT Id, RecordTypeId, cel_line_channel_id_twn__c
            FROM Account
            WHERE cel_ext_account_id__c = 'ABCTU000784' AND RecordTypeId = :slavePersonAccountRtID
        ];
        System.assertEquals(1, acctSlaveTaiwanThailand.size(), 'the account must be merged ');
    }
}