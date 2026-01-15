global class CEL_Batch_Copy_Account_Fields implements Database.Batchable<sObject> {
    String mainStore;
    public List<String> mainStoreList;
    public Integer index;
    static String fieldsToQuery = getFieldsToQuery(Account.SObjectType);
    private String query =
        'SELECT' +
        '    id,' +
        fieldsToQuery +
        '  FROM Account' +
        '  WHERE' +
        '        RecordTypeId != \'' +
        CEL_Constants.storeRtID +
        '\'' +
        '        AND cel_previous_cegid_id__c != null';

    public CEL_Batch_Copy_Account_Fields() {
    }
    global CEL_Batch_Copy_Account_Fields(List<String> mainStoreList) {
        if (mainStoreList != null) {
            this(mainStoreList, 0);
        }
    }
    global CEL_Batch_Copy_Account_Fields(List<String> mainStoreList, Integer index) {
        this.mainStoreList = mainStoreList;
        this.index = index;
        mainStore = mainStoreList?.get(index);
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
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
    global void execute(Database.BatchableContext BC, List<Account> scope) {
        Set<String> previousCegids = new Set<String>();
        Map<String, Account> mapOldAccounts = new Map<String, Account>();
        List<Account> accountsToUpdate = new List<Account>();
        for (Account anAccount : scope) {
        previousCegids.add(anAccount.cel_previous_cegid_id__c);
        }
        String query = 'SELECT id,' + fieldsToQuery + ' FROM Account WHERE cel_ext_account_id__c IN: previousCegids';
        List<Account> oldAccounts = Database.Query(query);
        for (Account anAccount : oldAccounts) {
            mapOldAccounts.put(anAccount.cel_ext_account_id__c, anAccount);
        }
        for (Account newAccount : scope) {
            if (mapOldAccounts.containsKey(newAccount.cel_previous_cegid_id__c)) {
                Account oldAccount = mapOldAccounts.get(newAccount.cel_previous_cegid_id__c);
                for (String fieldName : fieldsToQuery.split(',')) {
                    Object oldValue = oldAccount.get(fieldName);             
                    Object newValue = newAccount.get(fieldName);
                    if (oldValue instanceof Boolean && (Boolean)oldValue && !((Boolean) newValue)) {            
                        newAccount.put(fieldName, oldValue);             
                    } else if ((oldValue instanceof Integer || oldValue instanceof Double) && (Double)oldValue > 0 && (Double)newValue == 0) {               
                        newAccount.put(fieldName, oldValue); } 
                    else if (newAccount.get(fieldName) == null) {
                        newAccount.put(fieldName, oldAccount.get(fieldName));
                    }
                }
                accountsToUpdate.add(newAccount);
                if (oldAccount.cel_wechat_id__c != null || oldAccount.cel_customer_union_ID__c != null || oldAccount.cel_customer_open_ID__c != null){
                    oldAccount.cel_wechat_id__c = null;
                    oldAccount.cel_customer_union_ID__c = null;
                    oldAccount.cel_customer_open_ID__c = null;
                    accountsToUpdate.add(oldAccount);
                }
            }
        }
        if (accountsToUpdate.size() > 0) {
            Database.update(accountsToUpdate, false);
        }
    }

    global void finish(Database.BatchableContext BC) {
        if (mainStoreList != null && index != null && index < mainStoreList.size() - 1 && mainStoreList.get(index) != null) {
            CEL_Batch_Copy_Account_Fields nextBatch = new CEL_Batch_Copy_Account_Fields(mainStoreList, index + 1);
            Database.executeBatch(nextBatch, 2000);
        }
    }
    public static String getFieldsToQuery(SObjectType sType) {
        List<String> fieldsToQuery = new List<String>();
        Map<String, Schema.SObjectField> sObjectFieldsMap = sType.getDescribe().fields.getMap();

        for (String fieldName : sObjectFieldsMap.keySet()) {
            Schema.DescribeFieldResult fieldDescribe = sObjectFieldsMap.get(fieldName).getDescribe();
            if (
                fieldDescribe.getType() != Schema.DisplayType.Reference &&
                fieldDescribe.isAccessible() &&
                fieldDescribe.isUpdateable() &&
                !fieldDescribe.isCalculated() &&
                fieldName != 'Name'
            ) {
                fieldsToQuery.add(fieldName);
            }
        }

        return String.join(fieldsToQuery, ',');
    }
}