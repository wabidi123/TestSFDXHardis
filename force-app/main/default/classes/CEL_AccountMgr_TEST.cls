@isTest
public class CEL_AccountMgr_TEST {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Account accountStore = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_store_status__c = 'Open',
                cel_addr_1_country__c = 'FRA',
                name = 'storetest'
            );
            insert accountStore;

            cel_transcodification__c transco01 = new cel_transcodification__c(
                Name = 'France',
                RecordTypeID = CEL_Constants.transcoCountryRtID,
                cel_transcodification_code__c = 'FRA'
            );
            insert transco01;
            Contact ct = new contact(Firstname = 'Test', Lastname = 'test');
            insert ct;
            List<Account> accts = Cel_DataFactoryForTests.createAccounts(1);
            cel_VOC_Feedback__c VOCFeedBack1 = new cel_VOC_Feedback__c(
                recordTypeId = CEL_Constants.salesVocRecordType,
                cel_sale_associate__c = ct.id,
                cel_related_customer__c = accts.get(0).Id
            );
            insert VOCFeedBack1;
        }
    }
    @isTest
    static void testGetContactDetailsNull() {
        System.assertEquals(null, CEL_AccountMgr.getContactDetails(null));
    }

    @isTest
    static void testGetContactDetailsNotNullNotExisting() {
        Cel_DataFactoryForTests.createCustomSettings();
        List<Account> accts = [SELECT id, name FROM Account WHERE RecordTypeId = :CEL_Constants.peronAccountRtID];
        Account a = accts.get(0);
        delete a;
        System.assertEquals(null, CEL_AccountMgr.getContactDetails(a.Id));
    }

    @isTest
    static void testGetContactDetailsNotNullExisting() {
        Cel_DataFactoryForTests.createCustomSettings();
        List<Account> accts = [SELECT id, name FROM Account WHERE RecordTypeId = :CEL_Constants.peronAccountRtID];
        Account a = accts.get(0);
        System.assertNotEquals(null, CEL_AccountMgr.getContactDetails(a.Id));
    }

    @isTest
    static void testGetAvailableLists() {
        System.assertNotEquals(null, CEL_AccountMgr.getAvailableCountryList());
        System.assertNotEquals(null, CEL_AccountMgr.getAvailableChannelList());
        System.assertNotEquals(null, CEL_AccountMgr.getAvailableLanguageList());
    }

    @isTest
    static void testGetPersonContactIDNotNullExisting() {
        Cel_DataFactoryForTests.createCustomSettings();
        List<Account> accts = [SELECT id, name FROM Account WHERE RecordTypeId = :CEL_Constants.peronAccountRtID];
        Account a = accts.get(0);
        System.assertNotEquals(null, CEL_AccountMgr.getPersonContactID(a.Id));
    }

    @isTest
    static void testGetPersonContactIDNull() {
        Cel_DataFactoryForTests.createCustomSettings();
        System.assertEquals(null, CEL_AccountMgr.getPersonContactID(null));
    }

    @isTest
    static void testGetPersonContactNotNullNotExisting() {
        Cel_DataFactoryForTests.createCustomSettings();
        List<Account> accts = [SELECT id, name FROM Account WHERE RecordTypeId = :CEL_Constants.peronAccountRtID];
        Account a = accts.get(0);
        delete a;
        System.assertEquals(null, CEL_AccountMgr.getPersonContactID(a.Id));
    }

    @isTest
    static void testGetAvailableAppoitementList() {
        System.assertNotEquals(null, CEL_AccountMgr.getAvailablePreferredAppointmentTime());
    }

    @isTest
    static void testanonymizeAccount() {
        List<Account> accts = [SELECT id, name FROM Account WHERE RecordTypeId = :CEL_Constants.peronAccountRtID];
        System.assertEquals(true, CEL_AccountMgr.anonymizeAccount(accts));
        System.assertNotEquals(null, CEL_AccountMgr.getAvailableSalutationList());
        System.assertNotEquals(null, CEL_AccountMgr.getAvailableNationalityList());
    }

    @isTest
    static void testGetStores() {
        List<Id> idStoresLst = new List<Id>();
        Set<Id> idStoresSet = new Set<Id>();
        List<Account> accounts = [SELECT id, name FROM Account WHERE RecordTypeId = :CEL_Constants.peronAccountRtID];
        List<Account> stores = [SELECT id, name FROM Account WHERE RecordTypeId = :CEL_Constants.storeRtID];
        for (Account store : stores) {
            idStoresLst.add(store.id);
            idStoresSet.add(store.id);
        }
        System.assertNotEquals(null, CEL_AccountMgr.getAllStoresOpen());
        System.assertNotEquals(null, CEL_AccountMgr.getMainStoreOfTheBestTransaction(accounts));
        System.assertNotEquals(null, CEL_AccountMgr.getOpenStoresCountries());
        System.assertNotEquals(null, CEL_AccountMgr.getAvailableStoresList());
        System.assertNotEquals(null, CEL_AccountMgr.getStoresByIds(idStoresLst));
        System.assertNotEquals(null, CEL_AccountMgr.getStoresBySetIds(idStoresSet));
        System.assertNotEquals(null, CEL_AccountMgr.getStoresCountriesByIds(idStoresLst));
        System.assertNotEquals(null, CEL_AccountMgr.getStoresByCodeY2(idStoresLst));
    }
    @isTest
    static void testGetCountries() {
        List<Id> idCountriesLst = new List<Id>();
        Set<Id> idCountriesSet = new Set<Id>();
        List<cel_transcodification__c> countries = [
            SELECT id, name
            FROM cel_transcodification__c
            WHERE RecordTypeId = :CEL_Constants.transcoCountryRtID
        ];
        for (cel_transcodification__c country : countries) {
            idCountriesLst.add(country.id);
            idCountriesSet.add(country.id);
        }
        System.assertNotEquals(null, CEL_AccountMgr.getStoresByCountryId(idCountriesLst));
        System.assertNotEquals(null, CEL_AccountMgr.getStoresByCountry(idCountriesLst));
        System.assertNotEquals(null, CEL_AccountMgr.getStoresByAreaId(idCountriesLst));
    }
}