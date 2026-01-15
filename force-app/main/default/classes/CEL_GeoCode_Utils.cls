public class CEL_GeoCode_Utils {
    /**
     * calculate Geo Code From Transaction's Shipping Address
     * @param {List<cel_Transaction__c>} listeTransactions
     */
    public static void calculateGeoCodeFromBillingAddress(List<cel_Transaction__c> listeTransactions) {
        if (!FeatureManagement.checkPermission('bypassCallGoogleApi')) {
            Nebula.Logger.setScenario('DTS geocoding calculation from transaction');
            for (cel_Transaction__c aTrans : listeTransactions) {
                //Call method convertAddress to convert our address to a string
                String geoAddress = CEL_NearStore_Helper.convertAddress(aTrans, 'billing');
                if (geoAddress == null) {
                    continue;
                }
                HttpResponse response = sendReqGeo(geoAddress);
                if (response != null && response.getStatusCode() == 200) {
                    cel_gps_coordinates geoCodes = getGeoCode(response);
                    if(geoCodes != null){
                        //geocoding is calculated from billing adresse
                        aTrans.cel_addr_shipping__Longitude__s  = geoCodes.longitude;
                        aTrans.cel_addr_shipping__Latitude__s = geoCodes.latitude;
                    }
                    else {
                         Nebula.Logger.error('Null longitude or latitude for transaction ' + aTrans.Id);
                    }
                }
                else {
                    Nebula.Logger.error('Error when recieving Google API Response : ' + response.getStatusCode());
                }
            }
            Nebula.Logger.saveLog();
        }
    }
    /**
     * calculate Geo Code From Client's Address
     * @param {List<Account>} listeAccounts
     */
    public static void calculateGeoCodeFromClientAddress(List<Account> listeAccounts) {
        if (!FeatureManagement.checkPermission('bypassCallGoogleApi')) {
            Nebula.Logger.setScenario('Clients geocoding calculation from accounts');
            for (Account account : listeAccounts) {
                //Call method convertAddress to convert our address
                String geoAddress = CEL_NearStore_Helper.convertAddress(account, '1');
                if (geoAddress == null) {
                    Nebula.Logger.error('Error caused by client empty address' + account.cel_ext_account_id__c);
                    continue;
                }
                HttpResponse response = sendReqGeo(geoAddress);
                if (response != null && response.getStatusCode() == 200) {
                    cel_gps_coordinates geoCodes = getGeoCode(response);
                    if(geoCodes != null){
                        account.cel_customer_geocoding__Longitude__s = geoCodes.longitude;
                        account.cel_customer_geocoding__Latitude__s = geoCodes.latitude;
                    }
                    else {
                        Nebula.Logger.error('Null longitude or latitude for client ' + account.cel_ext_account_id__c);
                   }
                }
                else {
                    Nebula.Logger.error('Error when recieving Google API Response : ' + response.getStatusCode());
                }
            }
            Nebula.Logger.saveLog();
        }
    }

    /**
     * parse HTTP Response and return address coordinates
     * @param {HttpResponse} response
     */
    public static cel_gps_coordinates getGeoCode(HttpResponse response) {
        cel_gps_coordinates result = new cel_gps_coordinates();
        JSONParser responseParser = JSON.createParser(response.getBody());
        while (responseParser.nextToken() != null) {
            if ((responseParser.getCurrentToken() == JSONToken.FIELD_NAME) && (responseParser.getText() == 'location')) {
                responseParser.nextToken();
                while (responseParser.nextToken() != JSONToken.END_OBJECT) {
                    String locationText = responseParser.getText();
                    responseParser.nextToken();
                    if (locationText == 'lat') {
                        result.latitude = responseParser.getDoubleValue();
                    } else if (locationText == 'lng') {
                        result.longitude = responseParser.getDoubleValue();
                    }
                }
            }
            if ((responseParser.getCurrentToken() == JSONToken.FIELD_NAME) && (responseParser.getText() == 'location_type')) {
                responseParser.nextToken();
                if (responseParser.getText() != 'ROOFTOP') {
                    result.latitude = null;
                    result.longitude = null;
                }
            }
            if (result.latitude != null && result.longitude != null) {
                return result;
            }
        }
            if (result.latitude == null && result.longitude == null){
                Nebula.Logger.error('Received address from Google API is : ' + responseParser.getCurrentToken() + 'which is not precise enough, e.g: ROOFTOP accuracy');
             }
        return null;
    }

    /**
     * Call google api to get longitude and latitude from address
     * @param {String} geoAddress
     */
    public static HttpResponse sendReqGeo(String geoAddress) {
        geoAddress = EncodingUtil.urlEncode(geoAddress, 'UTF-8');
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(
            CEL_Geocode_Conf__c.getInstance().cel_endpoint_url__c +
            geoAddress +
            '&key=' +
            CEL_Geocode_Conf__c.getInstance().cel_api_key__c +
            '&sensor=false'
        );

        request.setMethod('GET');
        request.setTimeout(120000);
        return http.send(request);
    }

    /**
     * Method is called from trigger to get client nearest store and distance to nearest store
     * @param {Set <Id>} accids
     */
    @future(callout=true)
    public static void geocode_nearstore(Set<Id> accids) {
        List<Account> AccoutToproceed = getAccounts(accids);
        calculateGeoCodeFromClientAddress(AccoutToproceed);
        List <Account> accountsToUpdate = CEL_NearStore_Helper.calculateNearStoreFromCustomerAddress(AccoutToproceed);
        if (accountsToUpdate.size() > 0){
            update accountsToUpdate;
        }
    }

    public static List<Account> getAccounts(Set<Id> ids) {
        return [
            SELECT
                id,
                cel_addr_1_line_1__c,
                cel_addr_1_line_2__c,
                cel_addr_1_line_3__c,
                cel_addr_1_line_4__c,
                cel_addr_1_country__c,
                cel_addr_1_city__c,
                cel_addr_1_region__c,
                cel_addr_1_zipcode__c,
                Salutation,
                cel_customer_geocoding__Latitude__s,
                cel_customer_geocoding__Longitude__s,
                cel_customer_distance_nearest_store__c,
                cel_customer_nearest_store__c,
                cel_ext_account_id__c
            FROM Account
            WHERE id IN :ids
        ];
    }

    public class cel_gps_coordinates {
        public cel_gps_coordinates() {
        }
        public Double latitude;
        public Double longitude;
    }
}