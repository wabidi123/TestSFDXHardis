global class CEL_Batch_Optin_SFMC_Recovery implements Database.Batchable<sObject> {
    public List<String> mainStoreList;
    public Integer index;
    String mainStore;
    private String query =
        'SELECT' +
        '    id,' +
        '    cel_segmentation__c,' +
        '    cel_segmentation_best__c,' +
        '    PersonEmail,' +
        '    PersonDoNotCall,' +
        '    cel_optin_sms__c,' +
        '    cel_creation_date__c,' +
        '    recordtypeId,' +
        '    cel_store_status__c,' +
        '    cel_is_sfmc_optin__c,' +
        '    cel_is_sfmc_optin__pc,' +
        '    cel_last_tracking_line_creation_date__c,' +
        '    cel_sync_with_sfmc_exp_limit_date__c' +
        '  FROM Account' +
        '  WHERE' +
        '  RecordTypeId = \'' +CEL_Constants.peronAccountRtID + '\'';

    global CEL_Batch_Optin_SFMC_Recovery() {
    }

    global CEL_Batch_Optin_SFMC_Recovery(List<String> mainStoreList) {
        if (mainStoreList != null) {
            this(mainStoreList, 0);
        }
    }

    global CEL_Batch_Optin_SFMC_Recovery(List<String> mainStoreList, Integer index) {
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


    public void execute(Database.BatchableContext BC, List<Account> items) {
        for (Account anAccount : items){
            CEL_SFMCSyncFlag_Helper.CalculateSFMCSyncFlag(anAccount);
        }
        update items;
    }

    global void finish(Database.BatchableContext BC) {
        if (mainStoreList != null && index != null && index < mainStoreList.size() - 1 && mainStoreList.get(index) != null) {
            CEL_Batch_Optin_SFMC_Recovery nextBatch = new CEL_Batch_Optin_SFMC_Recovery(mainStoreList, index + 1);
            Database.executeBatch(nextBatch, 2000);
        }
    }
}