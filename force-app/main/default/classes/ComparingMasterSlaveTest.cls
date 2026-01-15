@isTest
public class ComparingMasterSlaveTest {

    
      @isTest
      Public static List<ComparingMasterSlave> SortMasterSlave(  ) {
        
        List<account> SimilarAccounts =  Cel_DataFactoryForTests.createAccountsForDuplicationTests(4);
        account Master = new account();             
		ComparingMasterSlave[] AcctList = new List<ComparingMasterSlave>();
       
        for( account acc : SimilarAccounts ){
           
            if( acc.cel_ext_account_id__c == null) { acc.cel_ext_account_id__c = ''; }
            if( acc.cel_total_sales_12_months__c == null) { acc.cel_total_sales_12_months__c = 0; }
            if( acc.cel_nb_transactions_12_months__c == null) { acc.cel_nb_transactions_12_months__c = 0; }
            AcctList.add( new ComparingMasterSlave( acc )  ) ;
            
        }
        AcctList.sort();
        return  AcctList ;
    }
}