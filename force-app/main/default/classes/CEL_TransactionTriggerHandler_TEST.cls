@isTest
public class CEL_TransactionTriggerHandler_TEST {
    @testSetup
    static void testSetup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<cel_Transaction__c> listTrans = new List<cel_Transaction__c>();
            ID storeRtID = CEL_Constants.storeRecordType;
            Account store = new Account(Name = 'Store', RecordTypeID = storeRtID, cel_store_code_Y2__c = 'CN025');
            insert store;
            List<Account> accounts = Cel_DataFactoryForTests.createAccounts(1);
            List<Account> accts2 = [SELECT id, cel_Last_interaction_Date__c, cel_store_code_Y2__c FROM Account WHERE name LIKE 'Store%'];
            List<Account> accts = [SELECT id, cel_store_code_Y2__c FROM Account WHERE NOT Name LIKE 'Store%'];
            Cel_Transaction__c transact = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_store__c = accts2.get(0).Id,
                cel_AccountId__c = accts.get(0).Id,
                cel_transaction_accounting_date__c = System.Today()
            );
            listTrans.add(transact);

            Cel_Transaction__c trans1 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_store__c = accts2.get(0).Id,
                cel_AccountId__c = accts.get(0).Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_zipcode__c = '75008',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_city__c = 'Paris',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA'
            );
            listTrans.add(trans1);

            Cel_Transaction__c trans2 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_store__c = accts2.get(0).Id,
                cel_AccountId__c = accts.get(0).Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_addr_shipping_line_1__c = '53 Av.',
                cel_addr_shipping_line_2__c = 'Montaigne',
                cel_addr_shipping_city__c = 'Paris',
                cel_addr_shipping_zipcode__c = '75000',
                cel_addr_shipping_country__c = 'FRA',
                cel_addr_billing_line_1__c = '53 Av.',
                cel_addr_billing_line_2__c = 'Montaigne',
                cel_addr_billing_city__c = 'Marseille',
                cel_addr_billing_zipcode__c = '75008',
                cel_addr_billing_country__c = 'FRA'
            );
            listTrans.add(trans2);
            insert listTrans;

            Cel_Transaction__c trans3 = new Cel_Transaction__c(
                cel_transaction_real_date__c = date.today(),
                cel_store__c = accts2.get(0).Id,
                cel_AccountId__c = accts.get(0).Id,
                cel_transaction_accounting_date__c = System.Today(),
                cel_reservation_sold__c = false,
            	cel_transaction_type__c = 'RRN'
            );
            insert trans3;
            
            Task task = new Task(
                Subject = 'Test Task1',
                cel_Customer_Task_Type__c = 'RE',
                Status = 'Open',
                cel_Activity_Status__c = 'TODO',
                cel_Transaction__c = trans3.Id
            );
            insert task;
        }
    }
    
    @isTest
    static void testUpdate() {
        String ccmConsent = CEL_Constants.consentPurpose.get('CCM');
        List<Cel_Transaction__c> trans = [
            SELECT id, cel_store__r.cel_store_code_Y2__c, cel_AccountId__c, cel_transaction_real_date__c
            FROM Cel_Transaction__c
            WHERE cel_store__c != NULL
        ];

        cel_Transaction__c trans1 = [
            SELECT Id, cel_reservation_sold__c 
            FROM cel_Transaction__c 
            WHERE cel_transaction_type__c = 'RRN' LIMIT 1
        ];
        Task task = [
            SELECT Id, cel_Customer_Task_Type__c, Status, cel_Activity_Status__c
            FROM Task 
            WHERE cel_Transaction__c =: trans1.Id LIMIT 1
        ];
        
        Individual ind = new Individual();
        ind.cel_consent_log__c = trans.get(0).cel_AccountId__c;
        ind.cel_consent_status__c = CEL_Constants.consentStatus.get('OFF');
        ind.LastName = ccmConsent;
        ind.cel_Purpose__c = ccmConsent;
        ind.cel_start_date_consentment__c = Date.newInstance(2002, 5, 1);
        insert ind;
        Test.startTest();
        trans1.cel_reservation_sold__c = true;
        update trans1;
        update trans.get(0);
        Test.stopTest();
        List<Individual> listExistingIndiv = new List<Individual>(
            [SELECT Id, cel_Consent_log__c, cel_consent_status__c, cel_purpose__c, cel_Type__c, cel_start_date_consentment__c FROM Individual]
        );
        System.assertEquals(listExistingIndiv.get(0).cel_consent_status__c, CEL_Constants.consentStatus.get('ON'), 'Individual Status must be True');

        Task updatedTask = [SELECT Id, Status, cel_Activity_Status__c FROM Task WHERE Id = :task.Id LIMIT 1];
        System.assertEquals('CLOSED', updatedTask.Status, 'Task status must be closed !!!');
        System.assertEquals('NOTD', updatedTask.cel_Activity_Status__c, 'Task activity status must be NOTD !!!');

    
    }
    @isTest
    static void testAfterInsert() {
        List<Cel_Transaction__c> trs = Cel_DataFactoryForTests.createTransactions(1);
        update trs;
        delete trs;
        undelete trs;
    }
}