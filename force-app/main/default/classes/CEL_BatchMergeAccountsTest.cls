@isTest
private class CEL_BatchMergeAccountsTest {
    static ID personAccountRtID = CEL_Constants.peronAccountRtID;
    static ID slavePersonAccountRtID = CEL_Constants.slavePersonAccountRtID;

    @testSetup
    static void setup() {

     Account a = new Account(
            FirstName = 'Test',
            LastName = 'Master',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2'
        );
        insert a ;
        Account b = new Account(
            FirstName = 'Test',
            LastName = 'Slave',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = null,
            cel_nb_transactions_12_months__c = 100,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr'
        );
        insert b;

        cel_merge_request__c mergeReq = new cel_merge_request__c(
            cel_account_master__c = a.Id,
            cel_account_slave__c = b.Id,
            cel_status__c = 'NEW'
        );
        insert mergeReq;

    }

    @isTest
    static void testBatch() {
        Test.startTest();
        CEL_BatchMergeAccounts batch = new CEL_BatchMergeAccounts();
        Database.executeBatch(batch, 1);
        Test.stopTest();

        cel_merge_request__c mergeReq = [SELECT Id, cel_status__c, cel_date_merge__c FROM cel_merge_request__c limit 1];
        System.assertEquals('MERGED', mergeReq.cel_status__c, 'Merge request should be marked as MERGED');
        System.assertEquals(date.today(), mergeReq.cel_date_merge__c, 'the date must be today');


        Account accMaster = [SELECT Id , RecordTypeId
            FROM Account where Lastname = 'Master'
        ];

        System.assertEquals(personAccountRtID, accMaster.RecordTypeId, 'the account must be slave ');

        Account accSlave = [SELECT Id, RecordTypeId
            FROM Account where  Lastname = 'Slave'
        ];
        
        System.assertEquals(accSlave.RecordTypeId, slavePersonAccountRtID , 'the account must be slave ');


    }
}