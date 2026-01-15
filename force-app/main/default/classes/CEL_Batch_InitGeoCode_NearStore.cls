global class CEL_Batch_InitGeoCode_NearStore implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    DateTime endDate = Datetime.now();
    DateTime startDate = endDate.addDays(-1);

    public CEL_Batch_InitGeoCode_NearStore() {
    }
    public CEL_Batch_InitGeoCode_NearStore(DateTime startDateIn, DateTime endDateIn) {
        startDate = startDateIn;
        endDate = endDateIn;
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_InitGeoCode_NearStore(), 100);
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    id,
                    cel_nearest_store__c,
                    cel_addr_shipping__Latitude__s,
                    cel_addr_shipping__Longitude__s,
                    cel_distance_nearest_store__c,
                    cel_addr_shipping_line_1__c,
                    cel_addr_shipping_line_2__c,
                    cel_addr_shipping_line_3__c,
                    cel_addr_billing_line_1__c,
                    cel_addr_billing_line_2__c,
                    cel_addr_billing_line_3__c,
                    cel_addr_shipping_city__c,
                    cel_addr_billing_city__c,
                    cel_addr_shipping_country__c,
                    cel_addr_billing_country__c,
                    cel_addr_shipping_region__c,
                    cel_addr_billing_region__c,
                    cel_addr_shipping_zipcode__c,
                    cel_addr_billing_zipcode__c
                FROM cel_transaction__c
                WHERE
                    cel_nearest_store__c = NULL
                    AND cel_pickup_store__c = NULL
                    AND cel_transaction_type__c = 'SAM'
                    AND cel_store__r.cel_store_status__c = 'Open'
                    AND cel_transaction_real_date__c >= :startDate
                    AND cel_transaction_real_date__c <= :endDate
                    AND cel_is_gift__c = FALSE
                    AND (cel_addr_shipping__Latitude__s = NULL
                    OR cel_addr_shipping__Longitude__s = NULL)
                    //delete first condition after dep
                    AND (cel_store__r.cel_store_distribution_channel__c = 'EC' OR cel_store__r.cel_store_type_yext__c ='ECOM_DOMESTIC' OR cel_store__r.cel_store_type_yext__c = 'ECOM_X_BORDER')
                    ORDER BY cel_AccountId__c
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_transaction__c> items) {
        CEL_GeoCode_Utils.calculateGeoCodeFromBillingAddress(items);
        update items;
    }

    global void finish(Database.BatchableContext BC) {
        database.executeBatch(new CEL_Batch_Calculate_NearStore(startDate, endDate));
    }
}