public with sharing class CEL_INV033_Format_Excluded_Location {
 @InvocableMethod(label='Get Formatted excluded Locations for global allocation' description='Returns the remaining locations after excluding selected ones')
    public static List<String> getRemainingLocationsFromObjects(List<RemainingLocationInput> inputs) {
        
        List<String> results = new List<String>();

    for (RemainingLocationInput input : inputs) {
            
            // Fill the full set of location excluded
            Set<String> fullSet = new Set<String>();
            for (Schema.Location loc : input.fullList) {
                fullSet.add(loc.ExternalReference); 
            }
            
            // Fill the Locations to reinclude
            Set<String> selectedSet = new Set<String>();
            if (input.selectedValues != null) {
                selectedSet.addAll(input.selectedValues.split(';'));
            }

            // Remove the selected values from the full set
            fullSet.removeAll(selectedSet);

            String remainingLocations = String.join(new List<String>(fullSet), '-');

            results.add(remainingLocations);
        }

        return results;
    }

    public class RemainingLocationInput {
        @InvocableVariable
        public List<Schema.Location> fullList;

        @InvocableVariable
        public String selectedValues;
    }
}