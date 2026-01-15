@isTest
public class CompareMasterSlaveAccountsTest {
    
      @isTest
      Public static void SortMasterSlave() {
        
        List<account> SimilarAccounts = Cel_DataFactoryForTests.createAccountsForDuplicationTests(4);
        List<account> SimilarAccounts2 = Cel_DataFactoryForTests.createAccountsForDuplicationTests(4);
        account Master = new account();             
		CompareMasterSlaveAccounts[] AcctList = new List<CompareMasterSlaveAccounts>();
        CompareMasterSlaveAccounts[] AcctList2 = new List<CompareMasterSlaveAccounts>();
          
        SimilarAccounts[0].cel_ext_account_id__c = 'DIG012345';
        SimilarAccounts[1].cel_ext_account_id__c = 'DIG012346'; 

        SimilarAccounts2[0].cel_ext_account_id__c = 'ZDC001';
        SimilarAccounts2[1].cel_ext_account_id__c = 'ZDC002'; 
                 
        for (account acc : SimilarAccounts) {
            if (acc.cel_ext_account_id__c == null) {
                acc.cel_ext_account_id__c = ''; 
            }
            if (acc.cel_total_sales_12_months__c == null) {
                acc.cel_total_sales_12_months__c = 0; 
            }
            if (acc.cel_nb_transactions_12_months__c == null) {
                acc.cel_nb_transactions_12_months__c = 0; 
            }
            AcctList.add(new CompareMasterSlaveAccounts(acc));
        }
          
        for (account acc : SimilarAccounts2) {
            if (acc.cel_ext_account_id__c == null) {
                acc.cel_ext_account_id__c = ''; 
            }
            if (acc.cel_total_sales_12_months__c == null) {
                acc.cel_total_sales_12_months__c = 0; 
            }
            if (acc.cel_nb_transactions_12_months__c == null) {
                acc.cel_nb_transactions_12_months__c = 0; 
            }
            AcctList2.add(new CompareMasterSlaveAccounts(acc));
        }
          
        AcctList.sort();
        AcctList2.sort();
        // return  AcctList ;
    }
}