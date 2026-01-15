public class ComparingMasterSlave implements Comparable {

    public Account Acct= new account();
    
    // Constructor
    public ComparingMasterSlave( Account ac) {
        Acct = ac;
    }
    
    // Compare accounts based on total sales, quantity and creationdate.
    Public Integer compareTo(Object compareTo) {
        // Cast argument to ComparingMasterSlave
        ComparingMasterSlave compareToOppy = (ComparingMasterSlave)compareTo;
        
        // The return value of 0 indicates that both elements are equal.
        Integer returnValue = 0;
        
        if( Acct.cel_ext_account_id__c.contains('DIG') && !compareToOppy.Acct.cel_ext_account_id__c.contains('DIG')  ) { returnValue = -1; }
        else if ( !Acct.cel_ext_account_id__c.contains('DIG') && compareToOppy.Acct.cel_ext_account_id__c.contains('DIG') ) { returnValue = 1; }
        
        else {
            
              if ( Acct.cel_total_sales_12_months__c  == compareToOppy.Acct.cel_total_sales_12_months__c  ) {
                    
                        if( Acct.cel_nb_transactions_12_months__c   == compareToOppy.Acct.cel_nb_transactions_12_months__c ){
                            
                            if( (date) Acct.cel_creation_date__c > (date) compareToOppy.Acct.cel_creation_date__c  ){
                                returnValue = -1;
                            }else if( (date) Acct.cel_creation_date__c  < (date) compareToOppy.Acct.cel_creation_date__c ){
                                returnValue = 1;
                            } else {
                                
                                if( (datetime) Acct.createddate  > (datetime) compareToOppy.Acct.createddate ) {
                                  	 	 returnValue = 1;
                               } else if ( (datetime) Acct.createddate  < (datetime) compareToOppy.Acct.createddate ){
                                         returnValue = -1;
                               } else { returnValue = 0; }
 
                            }
                            
                        } else if( Acct.cel_nb_transactions_12_months__c   < compareToOppy.Acct.cel_nb_transactions_12_months__c ){
                                returnValue = 1;
                        }else if ( Acct.cel_nb_transactions_12_months__c   > compareToOppy.Acct.cel_nb_transactions_12_months__c ){
                                returnValue = -1;
                        }
                   }
                   else if ( Acct.cel_total_sales_12_months__c  > compareToOppy.Acct.cel_total_sales_12_months__c ) {
                        // Set return value to a positive value.
                        returnValue = -1;
                    }
                    
                   else if (Acct.cel_total_sales_12_months__c  < compareToOppy.Acct.cel_total_sales_12_months__c ) {
                        // Set return value to a negative value.
                        returnValue = 1;
                    }
                
        }
        
        return returnValue;       
    }
}