/**
 * this class is for testing Formula cel_region_main_store__c on Account object
 */
@isTest
public class CEL_StoreHierarchy_TEST {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> accountsStore = new List<Account>();
            List<Account> accounts = new List<Account>();

            Account storeAPAC = new Account(
                name = 'StoreAPAC',
                cel_hierarchy_region__c = 'REST OF GREATER CHINA',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeAPAC1 = new Account(
                name = 'StoreAPAC1',
                cel_hierarchy_region__c = 'SOUTH EAST ASIA & OCEANIA',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeAPAC2 = new Account(name = 'StoreAPAC2', cel_hierarchy_region__c = 'SOUTH KOREA', recordtypeid = CEL_Constants.storeRtID);
            Account storeCN = new Account(name = 'StoreCN', cel_hierarchy_region__c = 'MAINLAND CHINA', recordtypeid = CEL_Constants.storeRtID);
            Account storeUS = new Account(name = 'StoreUS', cel_hierarchy_region__c = 'AMERICAS', recordtypeid = CEL_Constants.storeRtID);
            Account storeMDE = new Account(
                name = 'StoreMDE',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                cel_hierarchy_subregion__c = 'MIDDLE EAST',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeEUR = new Account(
                name = 'StoreEUR',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                cel_hierarchy_subregion__c = 'EUROPE CENTRAL',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeEUR1 = new Account(
                name = 'StoreEUR1',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                cel_hierarchy_subregion__c = 'EUROPE EASTERN',
                recordtypeid = CEL_Constants.storeRtID
            );

            Account storeEUR2 = new Account(
                name = 'StoreEUR2',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                cel_hierarchy_subregion__c = 'EUROPE NORTH',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeEUR3 = new Account(
                name = 'StoreEUR3',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                cel_hierarchy_subregion__c = 'EUROPE SOUTH',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeEUR4 = new Account(
                name = 'StoreEUR4',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                cel_hierarchy_subregion__c = 'France & MC',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeEUR5 = new Account(
                name = 'StoreEUR5',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                cel_hierarchy_subregion__c = 'EUROPE CENTRAL',
                recordtypeid = CEL_Constants.storeRtID
            );
            Account storeJAPAN = new Account(name = 'StoreAPAN', cel_hierarchy_region__c = 'JAPAN', recordtypeid = CEL_Constants.storeRtID);
            Account store = new Account(name = 'Store', cel_hierarchy_region__c = 'Autre Region', recordtypeid = CEL_Constants.storeRtID);

            accountsStore.add(storeAPAC);
            accountsStore.add(storeAPAC1);
            accountsStore.add(storeAPAC2);
            accountsStore.add(storeCN);
            accountsStore.add(storeUS);
            accountsStore.add(storeMDE);
            accountsStore.add(storeEUR);
            accountsStore.add(storeEUR1);
            accountsStore.add(storeEUR2);
            accountsStore.add(storeEUR3);
            accountsStore.add(storeEUR4);
            accountsStore.add(storeEUR5);
            accountsStore.add(storeJAPAN);
            accountsStore.add(store);

            insert accountsStore;

            Account accountAPAC = new Account(
                FirstName = 'test',
                LastName = 'apac',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeAPAC.Id
            );

            Account accountAPAC1 = new Account(
                FirstName = 'test1',
                LastName = 'apac',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeAPAC.Id
            );
            Account accountAPAC2 = new Account(
                FirstName = 'test2',
                LastName = 'apac',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeAPAC.Id
            );
            Account accountCN = new Account(
                FirstName = 'test',
                LastName = 'CN',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeCN.Id
            );
            Account accountUS = new Account(
                FirstName = 'test',
                LastName = 'US',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeUS.Id
            );
            Account accountMDE = new Account(
                FirstName = 'test',
                LastName = 'MDE',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeMDE.Id
            );
            Account accountEUR = new Account(
                FirstName = 'test',
                LastName = 'EUR',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeEUR.Id
            );
            Account accountEUR1 = new Account(
                FirstName = 'test',
                LastName = 'EUR1',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeEUR1.Id
            );
            Account accountEUR2 = new Account(
                FirstName = 'test',
                LastName = 'EUR2',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeEUR2.Id
            );
            Account accountEUR3 = new Account(
                FirstName = 'test',
                LastName = 'EUR3',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeEUR3.Id
            );
            Account accountEUR4 = new Account(
                FirstName = 'test',
                LastName = 'EUR4',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeEUR4.Id
            );
            Account accountEUR5 = new Account(
                FirstName = 'test',
                LastName = 'EUR5',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeEUR5.Id
            );
            Account accountJAPAN = new Account(
                FirstName = 'test',
                LastName = 'JAPAN',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeJAPAN.Id
            );
            Account account = new Account(
                FirstName = 'test',
                LastName = 'Autre Region',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = store.Id
            );

            accounts.add(accountAPAC);
            accounts.add(accountAPAC1);
            accounts.add(accountAPAC2);
            accounts.add(accountCN);
            accounts.add(accountUS);
            accounts.add(accountMDE);
            accounts.add(accountEUR);
            accounts.add(accountEUR1);
            accounts.add(accountEUR2);
            accounts.add(accountEUR3);
            accounts.add(accountEUR4);
            accounts.add(accountEUR5);
            accounts.add(accountJAPAN);
            accounts.add(account);
            insert accounts;
        }
    }

    @isTest
    static void testRegionMainStore() {
        Account accountAPAC = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'apac' LIMIT 1];
        Account accountAPAC1 = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test1' AND lastName = 'apac' LIMIT 1];
        Account accountAPAC2 = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test2' AND lastName = 'apac' LIMIT 1];
        Account accountCN = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'CN' LIMIT 1];
        Account accountUS = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'US' LIMIT 1];
        Account accountMDE = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'MDE' LIMIT 1];
        Account accountEUR = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'EUR' LIMIT 1];
        Account accountEUR1 = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'EUR1' LIMIT 1];
        Account accountEUR2 = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'EUR2' LIMIT 1];
        Account accountEUR3 = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'EUR3' LIMIT 1];
        Account accountEUR4 = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'EUR4' LIMIT 1];
        Account accountEUR5 = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'EUR5' LIMIT 1];
        Account accountJAPAN = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'JAPAN' LIMIT 1];
        Account accountnone = [SELECT Id, cel_region_main_store__c FROM Account WHERE firstName = 'test' AND lastName = 'Autre Region' LIMIT 1];

        System.assertEquals('APAC', accountAPAC.cel_region_main_store__c, 'Region main Store  should be APAC !!!');
        System.assertEquals('APAC', accountAPAC1.cel_region_main_store__c, 'Region main Store  should be APAC !!!');
        System.assertEquals('APAC', accountAPAC2.cel_region_main_store__c, 'Region main Store  should be APAC !!!');
        System.assertEquals('CN', accountCN.cel_region_main_store__c, 'Region main Store  should be CN !!!');
        System.assertEquals('US', accountUS.cel_region_main_store__c, 'Region main Store  should be US !!!');
        System.assertEquals('MDE', accountMDE.cel_region_main_store__c, 'Region main Store  should be MDE !!!');
        System.assertEquals('EUR', accountEUR.cel_region_main_store__c, 'Region main Store  should be EUR !!!');
        System.assertEquals('EUR', accountEUR1.cel_region_main_store__c, 'Region main Store  should be EUR !!!');
        System.assertEquals('EUR', accountEUR2.cel_region_main_store__c, 'Region main Store  should be EUR !!!');
        System.assertEquals('EUR', accountEUR3.cel_region_main_store__c, 'Region main Store  should be EUR !!!');
        System.assertEquals('EUR', accountEUR4.cel_region_main_store__c, 'Region main Store  should be EUR !!!');
        System.assertEquals('EUR', accountEUR5.cel_region_main_store__c, 'Region main Store  should be EUR !!!');
        System.assertEquals('JPN', accountJAPAN.cel_region_main_store__c, 'Region main Store  should be JPN !!!');
        System.assertEquals('AUTRE REGION', accountnone.cel_region_main_store__c, 'Region main Store  should be Autre Region !!!');
    }
    @isTest
    static void testMainStoreHierarchy() {
        Account accountEUR = [
            SELECT Id, cel_region_main_store__c, cel_main_store_region__c, cel_main_store_sub_region__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'EUR'
            LIMIT 1
        ];
        System.assertEquals(
            'EUROPE MIDDLE EAST & AFRICA',
            accountEUR.cel_main_store_region__c,
            'Main Store Region should be Equal to hierarchy region of Related store !!'
        );
        System.assertEquals(
            'EUROPE CENTRAL',
            accountEUR.cel_main_store_sub_region__c,
            'Main Store Sub Region should be Equal to hierarchy Subregion of Related store !!!'
        );
    }
}