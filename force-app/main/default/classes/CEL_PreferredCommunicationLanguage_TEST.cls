/*
 * This class is used to test all use cases of formula fied cel_prefered_communication_language__c of Account object
 */
@isTest
public class CEL_PreferredCommunicationLanguage_TEST {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;
    static ID storeRtID = CEL_Constants.storeRtID;
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> accounts = new List<Account>();
            List<Account> accountsStore = new List<Account>();
            Account storeRESTGC = new Account(
                name = 'storeRESTGC',
                cel_hierarchy_region__c = 'REST OF GREATER CHINA',
                recordtypeid = storeRtID,
                cel_store_code_Y2__c = 'A22'
            );
            Account storeCHN = new Account(
                name = 'storeCHN',
                cel_hierarchy_region__c = 'MAINLAND CHINA',
                recordtypeid = storeRtID,
                cel_store_code_Y2__c = 'A23'
            );
            Account storeKOR = new Account(
                name = 'storeKOR',
                cel_hierarchy_region__c = 'SOUTH KOREA',
                recordtypeid = storeRtID,
                cel_store_code_Y2__c = 'A24'
            );
            Account storeEMEA = new Account(
                name = 'storeEUR',
                cel_hierarchy_region__c = 'EUROPE MIDDLE EAST & AFRICA',
                recordtypeid = storeRtID,
                cel_store_code_Y2__c = 'A25'
            );
            Account storeJPN = new Account(
                name = 'storeJPN',
                cel_hierarchy_region__c = 'JAPAN',
                recordtypeid = storeRtID,
                cel_store_code_Y2__c = 'A26'
            );
            Account storeOSEA = new Account(
                name = 'storeOSEA',
                cel_hierarchy_region__c = 'SOUTH EAST ASIA & OCEANIA',
                recordtypeid = storeRtID,
                cel_store_code_Y2__c = 'A27'
            );
            Account storeELSE = new Account(
                name = 'storeELSE',
                cel_hierarchy_region__c = 'TUN',
                recordtypeid = storeRtID,
                cel_store_code_Y2__c = 'A28'
            );
            accountsStore.add(storeRESTGC);
            accountsStore.add(storeCHN);
            accountsStore.add(storeKOR);
            accountsStore.add(storeEMEA);
            accountsStore.add(storeJPN);
            accountsStore.add(storeOSEA);
            accountsStore.add(storeELSE);
            insert accountsStore;

            Account accountRESTGC = new Account(
                FirstName = 'test',
                LastName = 'RestGreatChina',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_nationality__c = 'TWN',
                cel_main_store__c = storeRESTGC.Id
            );

            Account accountEUR = new Account(
                FirstName = 'test',
                LastName = 'eur',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_nationality__c = 'FRA',
                cel_addr_1_country__c = 'FRA',
                cel_main_store__c = storeEMEA.Id
            );

            Account accountITA = new Account(
                FirstName = 'testITA',
                LastName = 'eurITA',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_nationality__c = 'ITA',
                cel_addr_1_country__c = 'ITA',
                cel_main_store__c = storeEMEA.Id
            );

            Account accountDNK = new Account(
                FirstName = 'testDNK',
                LastName = 'eurDNK',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_nationality__c = 'DNK',
                cel_addr_1_country__c = 'DNK',
                cel_main_store__c = storeEMEA.Id
            );

            Account accountDEU = new Account(
                FirstName = 'testDEU',
                LastName = 'eurDEU',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_nationality__c = 'DEU',
                cel_addr_1_country__c = 'DEU',
                cel_main_store__c = storeEMEA.Id
            );

            Account accountEUR2 = new Account(
                FirstName = 'test',
                LastName = 'eur2',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_nationality__c = 'MCO',
                cel_addr_1_country__c = 'MCO',
                cel_main_store__c = storeEMEA.Id
            );

            Account accountJPN = new Account(
                FirstName = 'test',
                LastName = 'jpn',
                cel_nationality__c = 'JPN',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeJPN.Id
            );

            Account accountCN = new Account(
                FirstName = 'test',
                LastName = 'cn',
                cel_nationality__c = 'CHN',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeCHN.Id
            );

            Account accountKOR = new Account(
                FirstName = 'test',
                LastName = 'kor',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeKOR.Id,
                cel_nationality__c = 'KOR',
                cel_addr_1_country__c = 'KOR'
            );

            Account accountTHA = new Account(
                FirstName = 'test',
                LastName = 'tha',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeOSEA.Id,
                cel_nationality__c = 'THA',
                cel_addr_1_country__c = 'THA'
            );

            Account accountESP = new Account(
                FirstName = 'test',
                LastName = 'esp',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeEMEA.Id,
                cel_nationality__c = 'ESP',
                cel_addr_1_country__c = 'ESP'
            );

            Account accountELSE = new Account(
                FirstName = 'test',
                LastName = 'else',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_main_store__c = storeELSE.Id
            );

            accounts.add(accountRESTGC);
            accounts.add(accountEUR);
            accounts.add(accountITA);
            accounts.add(accountDNK);
            accounts.add(accountDEU);
            accounts.add(accountEUR2);
            accounts.add(accountJPN);
            accounts.add(accountCN);
            accounts.add(accountKOR);
            accounts.add(accountTHA);
            accounts.add(accountESP);
            accounts.add(accountELSE);
            insert accounts;
        }
    }

    @isTest
    static void testPreferredLanguage() {
        Account accountRESTGC = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'RestGreatChina'
            LIMIT 1
        ];
        Account accountEUR = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'eur'
            LIMIT 1
        ];
        Account accountITA = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'testITA' AND lastName = 'eurITA'
            LIMIT 1
        ];
        Account accountDNK = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'testDNK' AND lastName = 'eurDNK'
            LIMIT 1
        ];
        Account accountDEU = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'testDEU' AND lastName = 'eurDEU'
            LIMIT 1
        ];
        Account accountEUR2 = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'eur2'
            LIMIT 1
        ];
        Account accountJPN = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'jpn'
            LIMIT 1
        ];
        Account accountCN = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'cn'
            LIMIT 1
        ];
        Account accountKOR = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'kor'
            LIMIT 1
        ];
        Account accountTHA = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'tha'
            LIMIT 1
        ];
        Account accountESP = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'esp'
            LIMIT 1
        ];
        Account accountELSE = [
            SELECT Id, cel_prefered_communication_language__c
            FROM Account
            WHERE firstName = 'test' AND lastName = 'else'
            LIMIT 1
        ];

        System.assertEquals('CHT', accountRESTGC.cel_prefered_communication_language__c, 'Preferred language should be CHT !!!');
        System.assertEquals('FR', accountEUR.cel_prefered_communication_language__c, 'Preferred language should be FR !!!');
        System.assertEquals('FR', accountEUR2.cel_prefered_communication_language__c, 'Preferred language should be FR !!!');
        System.assertEquals('IT', accountITA.cel_prefered_communication_language__c, 'Preferred language should be IT !!!');
        System.assertEquals('DA', accountDNK.cel_prefered_communication_language__c, 'Preferred language should be DA !!!');
        System.assertEquals('DE', accountDEU.cel_prefered_communication_language__c, 'Preferred language should be DE !!!');
        System.assertEquals('JP', accountJPN.cel_prefered_communication_language__c, 'Preferred language should be JP !!!');
        System.assertEquals('CHS', accountCN.cel_prefered_communication_language__c, 'Preferred language should be CHS !!!');
        System.assertEquals('KO', accountKOR.cel_prefered_communication_language__c, 'Preferred language should be KO !!!');
        System.assertEquals('TH', accountTHA.cel_prefered_communication_language__c, 'Preferred language should be TH !!!');
        System.assertEquals('ES', accountESP.cel_prefered_communication_language__c, 'Preferred language should be ES !!!');
        System.assertEquals('EN', accountELSE.cel_prefered_communication_language__c, 'Preferred language should be EN !!!');
    }
}