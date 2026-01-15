@isTest
public class CEL_TransactionTrigger_TEST {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Account> getAccountsWithTransacs = Cel_DataFactoryForTests.createAccountsWithTrasactions(10, 3);
        }
    }

    @isTest
    static void testingTransactionInsert() {
        Map<ID, Account> mapAccounts = new Map<ID, Account>([SELECT ID FROM Account]);

        Map<ID, cel_transaction__c> insertedTrans = new Map<ID, cel_transaction__c>(
            [SELECT id, cel_transaction_accounting_date__c FROM cel_transaction__c WHERE cel_AccountId__c IN :mapAccounts.keySet()]
        );

        List<individual> ListIndivuals = new List<individual>(
            [SELECT Id, cel_start_date_consentment__c FROM individual WHERE Cel_transaction__c IN :insertedTrans.keySet()]
        );
        for (cel_Transaction__c trans : insertedTrans.values()) {
            for (individual ind : ListIndivuals) {
                System.assertEquals(trans.cel_transaction_accounting_date__c, ind.cel_start_date_consentment__c);
            }
        }
    }

    /*   @isTest 
   Static void testingTransactionUpdate() {
   
        Map<ID, Account> mapAccounts= new Map<ID,Account>([Select ID from Account where lastName like '%Account%']);  
        // Get inserted Transactions from Data initialisation 
        Map<ID,cel_transaction__c> insertedTrans = new  Map<ID,cel_transaction__c> ([Select id, cel_sale_date__c from cel_transaction__c where cel_AccountId__c in : mapAccounts.keySet()]) ;     
             
        Test.startTest();  
           // Perform test                   
          
            for(cel_transaction__c trans : insertedTrans.values() ){
               trans.cel_sale_date__c = date.newInstance(2018, 07, 05);   
            }   
                    
           update insertedTrans.values();   
         
        // Get inserted individuals from Transactions Trigger
        List<individual> ListIndivuals = new List<individual> ([ Select Id, cel_start_date_consentment__c from individual where Cel_transaction__c in : insertedTrans.keySet() ]) ; 
         
                  
        Test.stopTest();    
           
           
            for(cel_Transaction__c trans : insertedTrans.values()){
                for(individual ind : ListIndivuals) {
                    System.assertEquals(trans.cel_sale_date__c ,ind.cel_start_date_consentment__c);
                }     
             }

    }   
*/
}