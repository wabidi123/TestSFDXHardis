public class CompareMasterSlaveAccounts implements Comparable {
    
    public Account account = new Account();
    
    public CompareMasterSlaveAccounts (Account acc) {
        Account = acc;
    }
    
    public Integer compareTo (Object objToCompare) {
        
        CompareMasterSlaveAccounts comp = (CompareMasterSlaveAccounts) objToCompare;
        Integer returnVal = 0;
        // Sort by excternal account id 'DIG'
        if (account.cel_ext_account_id__c.contains('DIG')
            && comp.account.cel_ext_account_id__c.contains('DIG')) {
                // comparing to 2 DIG -> order asc
                if (account.cel_ext_account_id__c > comp.account.cel_ext_account_id__c) {
                    return 1;
                } else if (account.cel_ext_account_id__c < comp.account.cel_ext_account_id__c) {
                    return -1;
                }
            } else
        // prioritizing external account DIG
        if (account.cel_ext_account_id__c.contains('DIG')
            && !comp.account.cel_ext_account_id__c.contains('DIG')) {
                return -1;
            } else if (!account.cel_ext_account_id__c.contains('DIG') && comp.account.cel_ext_account_id__c.contains('DIG')) {
                return 1;
            } else {
                // compare total sales on the last 18 months
                if ( account.cel_total_sales_12_months__c  > comp.account.cel_total_sales_12_months__c ) {
                    returnVal = -1;
                } else if (account.cel_total_sales_12_months__c  < comp.account.cel_total_sales_12_months__c ) {
                    returnVal = 1;
                    // if the total sales on the last 18 months are equals
                } else if (account.cel_total_sales_12_months__c == comp.account.cel_total_sales_12_months__c) {
                    // compare the number of transactions on the last 18 months 
                    if (account.cel_nb_transactions_12_months__c > comp.account.cel_nb_transactions_12_months__c) {
                        returnVal = -1;
                    } else if (account.cel_nb_transactions_12_months__c < comp.account.cel_nb_transactions_12_months__c) {
                        returnVal = 1;
                    // if the number of transaction on the last 18 months are equals
                    } else if (account.cel_nb_transactions_12_months__c == comp.account.cel_nb_transactions_12_months__c ) {
                        // Compare external account which are not DIG
                        if (account.cel_ext_account_id__c.contains('ZDC') && comp.account.cel_ext_account_id__c.contains('ZDC')) {
                            // comparing 2 ZDC -> order asc
                            if (account.cel_ext_account_id__c > comp.account.cel_ext_account_id__c) {
                                returnVal = 1;
                            } else if (account.cel_ext_account_id__c > comp.account.cel_ext_account_id__c) {
                                returnVal = -1;
                            }
                        // Prioritizing external account ZDC    
                        } else if (account.cel_ext_account_id__c.contains('ZDC') && !comp.account.cel_ext_account_id__c.contains('ZDC')) {
                            return -1;
                        } else if (!account.cel_ext_account_id__c.contains('ZDC')&& comp.account.cel_ext_account_id__c.contains('ZDC')) {
                            return 1;
                        } else {
                            // compare creation date 
                            if (account.cel_creation_date__c > comp.account.cel_creation_date__c) {
                                returnVal = -1;
                            }else if (account.cel_creation_date__c  < comp.account.cel_creation_date__c) {
                                returnVal = 1;
                            } else {
                                // compare createddate date
                                if (account.createddate > comp.account.createddate) {
                                    returnVal = 1;
                                } else if (account.createddate < comp.account.createddate) {
                                    returnVal = -1;
                                } else { 
                                    returnVal = 0; 
                                }
                            }

                        }
                    }
                }
            }
        
        return returnVal;   
    }   
}