global class CEL_Batch_NearestStore_Recovery implements Database.Batchable<sObject>, Database.AllowsCallouts {
    private String query =
        'SELECT' +
        '    id,' +
        '    cel_addr_1_line_1__c,' +
        '    cel_addr_1_line_2__c,' +
        '    cel_addr_1_line_3__c,' +
        '    cel_addr_1_line_4__c,' +
        '    cel_addr_1_country__c,' +
        '    cel_addr_1_city__c,' +
        '    cel_addr_1_region__c,' +
        '    cel_addr_1_zipcode__c,' +
        '    Salutation,' +
        '    cel_geo_addr_validity__c,' +
        '    cel_customer_geocoding__Latitude__s,' +
        '    cel_customer_geocoding__Longitude__s,' +
        '    cel_customer_distance_nearest_store__c,' +
        '    cel_customer_nearest_store__c' +
        '  FROM Account' +
        '  WHERE' +
        '    cel_customer_nearest_store__c = NULL' +
        '    AND cel_geo_addr_validity__c = TRUE' +
        '    AND RecordTypeId = \'' +
        CEL_Constants.peronAccountRtID +
        '\'';

    public List<String> mainStoreList;
    public Integer index;
    String mainStore;

    global CEL_Batch_NearestStore_Recovery() {
    }

    global CEL_Batch_NearestStore_Recovery(List<String> mainStoreList) {
        if (mainStoreList != null) {
            this(mainStoreList, 0);
        }
    }

    global CEL_Batch_NearestStore_Recovery(List<String> mainStoreList, Integer index) {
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

    global void execute(Database.BatchableContext BC, List<Account> items) {
        CEL_GeoCode_Utils.calculateGeoCodeFromClientAddress(items);
        CEL_NearStore_Helper.calculateNearStoreFromCustomerAddress(items);
        update (items);
    }

    global void finish(Database.BatchableContext BC) {
        if (mainStoreList != null && index != null && index < mainStoreList.size() - 1 && mainStoreList.get(index) != null) {
            CEL_Batch_NearestStore_Recovery nextBatch = new CEL_Batch_NearestStore_Recovery(mainStoreList, index + 1);
            Database.executeBatch(nextBatch, 100);
        }
    }
}