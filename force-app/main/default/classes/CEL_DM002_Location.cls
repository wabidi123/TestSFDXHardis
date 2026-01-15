/**
 * @Description        : Manage SQL Query for Order Summary records
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 23-06-2022
 * Ver       Date            Author      		    Modification
 * 1.0    23/06/2022   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_DM002_Location {
    public static List<sObject> getByIds(Set<Id> locationIds) {
        List<sObject> listLocations;
        if (locationIds != null && locationIds.size() > 0) {
            listLocations = (List<sObject>) [
                SELECT
                    Id,
                    Name,
                    LocationType,
                    ExternalReference,
                    cel_store_external_reference__c,
                    cel_store_status__c,
                    Description,
                    RootLocationId,
                    VisitorAddressId
                FROM Location
                WHERE Id IN :locationIds
            ];
        }
        return listLocations;
    }

    public static List<sObject> getByExternalIds(Set<String> locationExtIds) {
        List<sObject> listLocations;
        if (locationExtIds != null && locationExtIds.size() > 0) {
            listLocations = [
                SELECT
                    Id,
                    Name,
                    LocationType,
                    ExternalReference,
                    cel_store_external_reference__c,
                    cel_store_status__c,
                    Description,
                    RootLocationId,
                    VisitorAddressId
                FROM Location
                WHERE cel_store_external_reference__c IN :locationExtIds
            ];
        }
        return listLocations;
    }

    public static sObject getByExternalId(String locationExtId) {
        List<sObject> listLocations = CEL_DM002_Location.getByExternalIds(new Set<String>{ locationExtId });
        if (listLocations != null && listLocations.size() > 0) {
            return listLocations.get(0);
        }
        return null;
    }

    public static Map<String, sObject> getMapByExternalIds(Set<String> locationExtIds) {
        Map<String, sObject> locationsMap = new Map<String, sObject>();
        List<sObject> listLocations;
        if (locationExtIds != null && locationExtIds.size() > 0) {
            listLocations = [
                SELECT
                    Id,
                    Name,
                    LocationType,
                    ExternalReference,
                    cel_store_external_reference__c,
                    cel_store_status__c,
                    Description,
                    RootLocationId,
                    VisitorAddressId
                FROM Location
                WHERE cel_store_external_reference__c IN :locationExtIds
            ];
        }
        for (sObject o : listLocations) {
            locationsMap.put((String) o.get('cel_store_external_reference__c'), o);
        }
        return locationsMap;
    }

    public static Schema.Location getById(Id locationId) {
        Schema.Location locNeeded;
        if (locationId != null) {
            locNeeded = [
                SELECT
                    Id,
                    Name,
                    LocationType,
                    ExternalReference,
                    cel_store_external_reference__c,
                    cel_store_status__c,
                    Description,
                    RootLocationId,
                    VisitorAddressId
                FROM Location
                WHERE Id = :LocationId
            ];
        }
        return locNeeded;
    }
}