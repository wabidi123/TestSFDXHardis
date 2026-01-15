public with sharing class CEL_NearStore_Helper {
    static Id storeRtID = CEL_Constants.storeRtID;
    static list<Account> AllStoresOpen = [
        SELECT
            ID,
            Name,
            cel_store_code_Y2__c,
            cel_Store_Geocoding__c,
            cel_Store_Geocoding__Latitude__s,
            cel_Store_Geocoding__Longitude__s,
            cel_categories_men__c,
            cel_categories_women__c,
            cel_store_type_yext__c
        FROM Account
        WHERE
            RecordTypeId = :storeRtID
            //To delete X_NON_STORE after dep & backup datas from talend
            AND cel_store_type_yext__c	EXCLUDES ('X_NON_STORE','AIRPORT','POP-UP')
            AND cel_Store_Geocoding__Latitude__s != NULL
            AND cel_Store_Geocoding__Longitude__s != NULL
            AND cel_store_status__c = 'Open'
            //To delete first condition after dep & backup datas from talend
            AND (cel_store_distribution_channel__c = 'RE' OR cel_store_distribution_channel__c = 'DS' OR cel_store_distribution_channel__c = 'RETAIL' )
    ];
    /**
     * calculate Near Store From Transaction's Shipping Address
     * @param {List<cel_Transaction__c>} listeTransactions
     */
    public static void calculateNearStoreFromShippingAddress(List<cel_Transaction__c> listeTransactions) {
        for (cel_Transaction__c trans : listeTransactions) {
            String customerSalutation = trans.cel_AccountId__r.Salutation == null
                ? ';;'
                : ';' + trans.cel_AccountId__r.Salutation.toLowerCase() + ';';
            Location customerLocation = Location.newInstance(trans.cel_addr_shipping__Latitude__s, trans.cel_addr_shipping__Longitude__s);
            cel_near_store nearStore = calculateNearestStore(customerLocation, customerSalutation);
            if (nearStore != null) {
                trans.cel_distance_nearest_store__c = nearStore.distance;
                trans.cel_nearest_store__c = nearStore.storeId;
            }
        }
    }
    /**
     * calculate Near Store From Customer's Address
     * @param {List<Account>} listCustomers
     */
    public static List <Account> calculateNearStoreFromCustomerAddress(List<Account> listCustomers) {
        List <Account> accountsToUpdate = new List <Account>(); 
        for (Account acc : listCustomers) {
            String customerSalutation = acc.Salutation == null ? ';;' : ';' + acc.Salutation.toLowerCase() + ';';
            if (acc.cel_customer_geocoding__Latitude__s != null && acc.cel_customer_geocoding__Longitude__s != null){
                Location customerLocation = Location.newInstance(acc.cel_customer_geocoding__Latitude__s, acc.cel_customer_geocoding__Longitude__s);
                cel_near_store nearStore = calculateNearestStore(customerLocation, customerSalutation);
                if (nearStore != null && (acc.cel_customer_nearest_store__c != nearStore.storeId)) {
                    acc.cel_customer_distance_nearest_store__c = nearStore.distance;
                    acc.cel_customer_nearest_store__c = nearStore.storeId;
                    accountsToUpdate.add(acc);
                }
            }   
        }
        return accountsToUpdate;
    }

    /**
     * find Nearest Store
     * @param {Location} customerLocation
     * @param {String} salutation
     */
    public static cel_near_store calculateNearestStore(Location customerLocation, String salutation) {
        cel_near_store nearStore;
        for (Account aStore : AllStoresOpen) {
            if (
                System.Label.cel_cat_men.contains(salutation) &&
                ((aStore.cel_categories_men__c != null && aStore.cel_categories_women__c == null) ||
                (aStore.cel_categories_men__c != null &&
                aStore.cel_categories_women__c != null))
            ) {
                nearStore = checkStore(nearStore, aStore, customerLocation);
            } else if (
                System.Label.cel_cat_women.contains(salutation) &&
                ((aStore.cel_categories_men__c == null && aStore.cel_categories_women__c != null) ||
                (aStore.cel_categories_men__c != null &&
                aStore.cel_categories_women__c != null))
            ) {
                nearStore = checkStore(nearStore, aStore, customerLocation);
            } else if (
                !System.Label.cel_cat_men.contains(salutation) &&
                !System.Label.cel_cat_women.contains(salutation) &&
                aStore.cel_categories_men__c != null &&
                aStore.cel_categories_women__c != null
            ) {
                nearStore = checkStore(nearStore, aStore, customerLocation);
            }
        }
        return nearStore;
    }

    /**
     * calculate  Nearest Store
     * @param {cel_near_store} nearStore
     * @param {Account} aStore
     * @param {Location} customerLocation
     */
    public static cel_near_store checkStore(cel_near_store nearStore, Account aStore, Location customerLocation) {
        Location storeLocation = Location.newInstance(aStore.cel_Store_Geocoding__Latitude__s, aStore.cel_Store_Geocoding__Longitude__s);
        Double distance = Location.getDistance(customerLocation, storeLocation, 'km');

        if (nearStore == null) {
            nearStore = new cel_near_store();
            nearStore.distance = distance;
            nearStore.storeId = aStore.Id;
        } else if (nearStore.storeId == null || nearStore.distance > distance) {
            nearStore.distance = distance;
            nearStore.storeId = aStore.Id;
        }

        return nearStore;
    }

    /**
     * Convert address to a simple string either it's shipping, billing or customer's address
     * @param {SObject} source Object
     * @param {String} addressType
     */
    public static String convertAddress(SObject anObject, String addressType) {
        List<String> listAddr = new List<String>();
        if (anObject.get('cel_addr_' + addressType + '_line_1__c') != null) {
            listAddr.add((String) anObject.get('cel_addr_' + addressType + '_line_1__c'));
        }
        if (anObject.get('cel_addr_' + addressType + '_line_2__c') != null) {
            listAddr.add((String) anObject.get('cel_addr_' + addressType + '_line_2__c'));
        }
        if (anObject.get('cel_addr_' + addressType + '_line_3__c') != null) {
            listAddr.add((String) anObject.get('cel_addr_' + addressType + '_line_3__c'));
        }
        if (anObject.get('cel_addr_' + addressType + '_city__c') != null) {
            listAddr.add((String) anObject.get('cel_addr_' + addressType + '_city__c'));
        }
        if (anObject.get('cel_addr_' + addressType + '_region__c') != null) {
            listAddr.add((String) anObject.get('cel_addr_' + addressType + '_region__c'));
        }
        if (anObject.get('cel_addr_' + addressType + '_zipcode__c') != null) {
            listAddr.add((String) anObject.get('cel_addr_' + addressType + '_zipcode__c'));
        }
        if (anObject.get('cel_addr_' + addressType + '_country__c') != null) {
            listAddr.add((String) anObject.get('cel_addr_' + addressType + '_country__c'));
        }

        if (listAddr.isEmpty()) {
            return null;
        }

        return String.join(listAddr, ', ');
    }

    public class cel_near_store {
        public cel_near_store() {
        }
        public Double distance;
        public Id storeId;
    }
}