global class CEL_BatchLastOutreachDate implements Database.Batchable<sObject> {
    private static String query =
        'SELECT Id, CreatedDate, cel_creation_date__c, cel_last_outreach_date__c FROM Account WHERE recordtypeId = \'' +
        CEL_Constants.peronAccountRtID +
        '\' ';
    public List<String> mainStoreList;
    public Integer index;
    String mainStore;

    global CEL_BatchLastOutreachDate() {
    }

    global CEL_BatchLastOutreachDate(List<String> mainStoreList) {
        if (mainStoreList != null) {
            this(mainStoreList, 0);
        }
    }

    global CEL_BatchLastOutreachDate(List<String> mainStoreList, Integer index) {
        this.mainStoreList = mainStoreList;
        this.index = index;
        mainStore = mainStoreList?.get(index);
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        if (!FeatureManagement.checkPermission('AccountTriggerByPassUpdate') && !Test.isRunningTest()) {
            throw new BatchException('Needs to have AccountTriggerByPassUpdate to run this batch!!');
        }

        if (!String.isEmpty(mainStore)) {
            updateQuery('cel_customer_main_store__c = \'' + mainStore + '\'', ' AND ');
        } else {
            updateQuery('cel_customer_main_store__c = null', ' AND ');
        }
        return Database.getQueryLocator(query);
    }
    public void updateQuery(String condition, String operator) {
        query = String.join(new List<String>{ query, condition }, operator);
    }

    global void execute(Database.BatchableContext BC, List<Account> items) {
        List<Account> accountToUpdate = new List<Account>();
        Set<Id> accountIds = new Set<Id>();

        for (Account account : items) {
            accountIds.add(account.Id);
        }

        Map<Id, Date> caseMap = getLastCaseForAccounts(accountIds);
        Map<Id, Date> taskMap = getLastTaskForAccounts(accountIds);
        Map<Id, Date> enventMap = getLastEventForAccounts(accountIds);
        Map<Id, Date> wishlistSharedMap = getLastWishlistSharedForAccounts(accountIds);

        for (Account account : items) {
            Date originLastOutreachDate = account.cel_last_outreach_date__c;
            //Check Case Creation Date
            if (caseMap.containsKey(account.Id)) {
                Date aCaseDate = caseMap.get(account.Id);
                if (aCaseDate != null && (aCaseDate > account.cel_last_outreach_date__c || account.cel_last_outreach_date__c == null)) {
                    account.cel_last_outreach_date__c = aCaseDate;
                }
            }
            //Check Task Completion Date
            if (taskMap.containsKey(account.Id)) {
                Date aTaskDate = taskMap.get(account.Id);
                if (aTaskDate != null && (aTaskDate > account.cel_last_outreach_date__c || account.cel_last_outreach_date__c == null)) {
                    account.cel_last_outreach_date__c = aTaskDate;
                }
            }
            //Check Event End Date
            if (enventMap.containsKey(account.Id)) {
                Date aEventDate = enventMap.get(account.Id);
                if (aEventDate != null && (aEventDate > account.cel_last_outreach_date__c || account.cel_last_outreach_date__c == null)) {
                    account.cel_last_outreach_date__c = aEventDate;
                }
            }
            //Check Whishlist Shared Date
            if (wishlistSharedMap.containsKey(account.Id)) {
                Date wishlistSharedDate = wishlistSharedMap.get(account.Id);
                if (
                    wishlistSharedDate != null &&
                    (wishlistSharedDate > account.cel_last_outreach_date__c ||
                    account.cel_last_outreach_date__c == null)
                ) {
                    account.cel_last_outreach_date__c = wishlistSharedDate;
                }
            }
            if (originLastOutreachDate != account.cel_last_outreach_date__c) {
                accountToUpdate.add(account);
            }
        }
        if (accountToUpdate.size() > 0) {
            update accountToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
        if (mainStoreList != null && index != null && index < mainStoreList.size() - 1 && mainStoreList.get(index) != null) {
            CEL_BatchLastOutreachDate nextBatch = new CEL_BatchLastOutreachDate(mainStoreList, index + 1);
            Database.executeBatch(nextBatch, 2000);
        }
    }

    /**
     * getLastCaseForAccounts
     * @param {Set<Id>} accountIds
     */
    private Map<Id, Date> getLastCaseForAccounts(Set<Id> accountIds) {
        Map<Id, Date> resultMap = new Map<Id, Date>();
        for (AggregateResult ar : [
            SELECT AccountId, Max(CreatedDate) lastDate
            FROM Case
            WHERE cel_SubType__c = :'Clienteling' AND RecordtypeId = :CEL_Constants.caseCSCId AND AccountId IN :accountIds
            GROUP BY AccountId
        ]) {
            Id accountId = (Id) ar.get('AccountId');
            Date lastDate = ((DateTime) ar.get('lastDate')).date();
            resultMap.put(accountId, lastDate);
        }
        return resultMap;
    }

    /**
     * getLastTaskForAccounts
     * @param {Set<Id>} accountIds
     */
    private Map<Id, Date> getLastTaskForAccounts(Set<Id> accountIds) {
        Map<Id, Date> resultMap = new Map<Id, Date>();
        for (AggregateResult ar : [
            SELECT AccountId, Max(cel_task_completion_date__c) lastDate
            FROM Task
            WHERE
                AccountId IN :accountIds
                AND cel_task_completion_date__c != NULL
                AND cel_Activity_Status__c = 'DONE'
                AND cel_customer_task_type__c != 'OMN'
                AND cel_customer_task_type__c != 'PSN'
                AND cel_customer_task_type__c != 'RE'
            GROUP BY AccountId
        ]) {
            Id accountId = (Id) ar.get('AccountId');
            Date lastDate = ((Date) ar.get('lastDate'));
            resultMap.put(accountId, lastDate);
        }
        return resultMap;
    }
    /**
     * getLastEventForAccounts
     * @param {Set<Id>} accountIds
     */
    private Map<Id, Date> getLastEventForAccounts(Set<Id> accountIds) {
        Map<Id, Date> resultMap = new Map<Id, Date>();
        for (AggregateResult ar : [
            SELECT AccountId, Max(EndDateTime) lastDate
            FROM Event
            WHERE AccountId IN :accountIds AND EndDateTime != NULL AND cel_Activity_Status__c = 'DONE'
            GROUP BY AccountId
        ]) {
            Id accountId = (Id) ar.get('AccountId');
            Date lastDate = ((DateTime) ar.get('lastDate')).date();
            resultMap.put(accountId, lastDate);
        }
        return resultMap;
    }
    /**
     * getLastWishlistSharedForAccounts
     * @param {Set<Id>} accountIds
     */
    private Map<Id, Date> getLastWishlistSharedForAccounts(Set<Id> accountIds) {
        Map<Id, Date> resultMap = new Map<Id, Date>();
        for (AggregateResult ar : [
            SELECT cel_customer__c, Max(cel_shared_date__c) lastDate
            FROM cel_wishlist__c
            WHERE cel_customer__c IN :accountIds AND cel_shared_date__c != NULL AND cel_shared__c = TRUE 
            GROUP BY cel_customer__c
        ]) {
            Id accountId = (Id) ar.get('cel_customer__c');
            Date lastDate = ((Date) ar.get('lastDate'));
            resultMap.put(accountId, lastDate);
        }
        return resultMap;
    }
    // exception class
    public class BatchException extends Exception {
    }
}