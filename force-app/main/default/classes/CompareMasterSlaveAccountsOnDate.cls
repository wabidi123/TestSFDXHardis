public class CompareMasterSlaveAccountsOnDate implements Comparable {
    public Account account = new account();

    // Constructor
    public CompareMasterSlaveAccountsOnDate(Account ac) {
        Account = ac;
    }

    public Integer compareTo(Object compareTo) {
        CompareMasterSlaveAccountsOnDate comp = (CompareMasterSlaveAccountsOnDate) compareTo;

        Integer returnValue = 0;
        if (account.cel_last_interaction_date__c != null && comp.account.cel_last_interaction_date__c != null) {
            if (account.cel_last_interaction_date__c > comp.account.cel_last_interaction_date__c) {
                return 1;
            } else {
                return -1;
            }
        } else if (account.cel_creation_date__c != null && comp.account.cel_creation_date__c != null) {
            if (account.cel_creation_date__c > comp.account.cel_creation_date__c) {
                return 1;
            } else {
                return -1;
            }
        } else if (account.LastModifiedDate != null && comp.account.LastModifiedDate != null) {
            if (account.LastModifiedDate > comp.account.LastModifiedDate) {
                return 1;
            } else {
                return -1;
            }
        }

        return returnValue;
    }
}