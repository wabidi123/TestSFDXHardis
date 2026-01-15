public with sharing class CEL_INV032_Get_Excluded_Location {
    @InvocableMethod(label='Get Excluded Locations' description='Returns all excluded locations as a list of lists of strings')
    public static List<List<String>> getExcludedLocation(List<ExcludedLocationInput> inputs) {        
        List<List<String>> result = new List<List<String>>();

        // Process each input to extract excluded locations
        for (ExcludedLocationInput input : inputs) {
            Set<String> excludedLocations = new Set<String>();
            Set<Id> listIdFO = new Set<Id>();

           
            for (FulfillmentOrder fo : input.listFOEligible) {
                listIdFO.add(fo.Id);
            }

            // Retrieve Full FO
            List<FulfillmentOrder> listFOEligible = CEL_DM003_FulfillmentOrder.getByIds(listIdFO);

            // Extract excluded locations from FOs
            for (FulfillmentOrder fo : listFOEligible) {
                if (fo.cel_excluded_stock_location_list__c != null) {
                    List<String> codes = fo.cel_excluded_stock_location_list__c.split('-');
                    for (String code : codes) {
                        excludedLocations.add(code.trim());
                    }
                }
                // Take FO location or TFO if exist
                List<cel_transfer_fulfillment_order__c> TFO = fo.Transfers_Fulfillment_Orders__r;
                String LocExternalref = (TFO != null && !TFO.isEmpty())
                    ? TFO.get(0).cel_fulfilled_from_location__r.ExternalReference.left(6)
                    : fo.FulfilledFromLocation.ExternalReference.left(6);
                if (LocExternalref != null) {
                    excludedLocations.add(LocExternalref);
                }
            }

            // Convert the Set to a List
            List<String> groupement = new List<String>();
            groupement.addAll(excludedLocations);

            result.add(groupement);
        }

        return result;
    }

    public class ExcludedLocationInput {
        @InvocableVariable
        public List<FulfillmentOrder> listFOEligible;
    }
}