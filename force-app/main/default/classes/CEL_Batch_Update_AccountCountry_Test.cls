@isTest
private class CEL_Batch_Update_AccountCountry_Test {
    @TestSetup
    static void setup() {
        String masterRecordTypeId = CEL_Constants.peronAccountRtID;
        String storeRecordType = CEL_Constants.storeRecordType;

        Account mainStore1 = new Account(Name = 'Main Store 1', cel_addr_1_country__c = 'USA', RecordTypeId = storeRecordType);
        insert mainStore1;

        List<Account> accounts = new List<Account>();
        accounts.add(
            new Account(
                FirstName = 'Account 1',
                LastName = '1',
                RecordTypeId = masterRecordTypeId,
                cel_addr_1_country__c = '999',
                cel_kakao_id__c = 'Kakao123'
            )
        );
        accounts.add(
            new Account(
                FirstName = 'Account 2',
                LastName = '2',
                RecordTypeId = masterRecordTypeId,
                cel_nationality__c = 'FRA'
            )
        );
        accounts.add(
            new Account(
                FirstName = 'Account 3',
                LastName = '3',
                RecordTypeId = masterRecordTypeId,
                cel_nationality__c = '999',
                cel_main_store__c = mainStore1.id
            )
        );
        accounts.add(
            new Account(
                FirstName = 'Account 4',
                LastName = '4',
                RecordTypeId = masterRecordTypeId,
                cel_kakao_id__c = null,
                cel_nationality__c = '999'
            )
        );

        insert accounts;
    }

    @IsTest
    static void testBatchExecution() {
        Test.startTest();

        Database.executeBatch(new CEL_Batch_Update_AccountCountry(4));

        Test.stopTest();

        Account Account1 = [SELECT Name, cel_addr_1_country__c FROM Account WHERE RecordType.Name = 'Master' AND FirstName = 'Account 1'];
        Account Account2 = [SELECT Name, cel_addr_1_country__c FROM Account WHERE RecordType.Name = 'Master' AND FirstName = 'Account 2'];
        Account Account3 = [SELECT Name, cel_addr_1_country__c FROM Account WHERE RecordType.Name = 'Master' AND FirstName = 'Account 3'];
        Account Account4 = [SELECT Name, cel_addr_1_country__c FROM Account WHERE RecordType.Name = 'Master' AND FirstName = 'Account 4'];

        System.assertEquals('KOR', Account1.cel_addr_1_country__c, 'Account 1 should be updated to KOR.');
        System.assertEquals('FRA', Account2.cel_addr_1_country__c, 'Account 2 should be updated to FRA.');
        System.assertEquals('USA', Account3.cel_addr_1_country__c, 'Account 3 should inherit the main store country USA.');
        System.assertEquals(null, Account4.cel_addr_1_country__c, 'Account 4 should remain null since no valid data is present.');
    }
}