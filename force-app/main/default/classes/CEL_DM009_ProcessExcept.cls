/**
 * @Description        : Manage SQL Query for Process Exception records
 * @Author             : Pape Babacar
 * @Group              :
 * @Last Modified By   : Ahmed Jouini
 * @Last Modified On   : 29-11-2024
 * Ver       Date            Author      		    Modification
 * 1.0    19-12-2022   Pape Babacar         Initial Version
 * Ticket : CELOMS-1827 [PRE ORDER][LOT 2] : create PE for PRE ORDER process
 **/
public with sharing class CEL_DM009_ProcessExcept {
    private static List<String> processExceptionAllocationTypes = CEL_OMS_Constants.PROCESS_EXCEPTION_ALLOCATION_TYPES;

    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'OwnerId, ' +
        'AttachedToId, ' +
        'CaseId, ' +
        'Message, ' +
        'Category, ' +
        'ExternalReference, ' +
        'OrderSummaryId, ' +
        'Priority, ' +
        'Severity, ' +
        'Status, ' +
        'Description, ' +
        'cel_type__c ';

    /**
    * @description : Generic method for fetching a list of Process Exceptions by type and RecordId
    * @author Ahmed JOUINI | 07-04-2025 
    * @param Id recordId 
    * @param String type 
    * @return List<ProcessException> 
    **/
    public static List<ProcessException> getOpenPE_ByIdsAndType(Id recordId, String type) {
            List<ProcessException> listPEs = new List<ProcessException>();
            if (recordId != null) {
                String soqlQuery = soqlQueryTemplate + 'FROM ProcessException WHERE AttachedToId = :recordId AND cel_type__c = :type';
                listPEs = ((List<ProcessException>) Database.query(soqlQuery));
            }
            return listPEs;
        }
        
    public static List<ProcessException> getByFulfillmentIds(Set<Id> fulfillmentOrderIds) {
        List<ProcessException> listPEs;
        if (fulfillmentOrderIds != null && fulfillmentOrderIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM ProcessException WHERE AttachedToId IN :fulfillmentOrderIds';
            listPEs = ((List<ProcessException>) Database.query(soqlQuery));
        }
        return listPEs;
    }

    public static List<ProcessException> getOpenPE_ByFulfillmentIdsAndType(List<String> fulfillmentOrderIds, String type) {
        List<ProcessException> listPEs = new List<ProcessException>();
        if (fulfillmentOrderIds != null && fulfillmentOrderIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM ProcessException WHERE AttachedToId IN :fulfillmentOrderIds AND cel_type__c = :type';
            listPEs = ((List<ProcessException>) Database.query(soqlQuery));
        }
        return listPEs;
    }

    public static List<ProcessException> getByReservations(List<cel_reservation__c> reservations) {
        List<ProcessException> listPEs;
        if (reservations != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM ProcessException WHERE AttachedToId IN :reservations';
            listPEs = ((List<ProcessException>) Database.query(soqlQuery));
        }
        return listPEs;
    }

    /**
     * Get allocation PEs who aren't resolved by OrderSummaryId or FulfillmentOrderId
     */
    public static List<ProcessException> getByFulfillmentIdAndOrderSummaryId(OrderSummary orderSum, FulfillmentOrder fulOrder) {
        String resolved = CEL_OMS_Constants.status_resolved;
        String finalQuery = soqlQueryTemplate;
        Id orderSummaryId = orderSum.Id;
        if (fulOrder != null) {
            Id fulOrderId = fulOrder.Id;
            finalQuery += 'FROM ProcessException WHERE AttachedToId = :fulOrderId AND OrderSummaryId = :orderSummaryId AND cel_type__c IN :processExceptionAllocationTypes AND StatusCategory != :resolved';
        } else {
            finalQuery += 'FROM ProcessException WHERE OrderSummaryId = :orderSummaryId AND cel_type__c IN :processExceptionAllocationTypes AND StatusCategory != :resolved';
        }
        return ((List<ProcessException>) Database.query(finalQuery));
    }

    /**
     * Count PEs who aren't resolved by OrderSummaryId And type
     */
    public static Integer countByOrderSummaryIdAndTypes(String orderSummaryId, List<String> types) {
        String resolved = CEL_OMS_Constants.status_resolved;
        String query = 'SELECT count() FROM ProcessException WHERE OrderSummaryId = :orderSummaryId AND cel_type__c IN :types AND StatusCategory != :resolved';
        Integer result = Database.countQuery(query);
        return result;
    }

    /**
     * Get PEs who aren't resolved by OrderSummaryID
     */
    public static List<ProcessException> getOpenPEByOrderSummaryIdAndTypes(String OrderSummaryId, List<String> types) {
        String resolved = CEL_OMS_Constants.status_resolved;
        String soqlQuery =
            soqlQueryTemplate +
            'FROM ProcessException WHERE AttachedToId = :OrderSummaryId AND cel_type__c IN :types AND StatusCategory != :resolved';
        return ((List<ProcessException>) Database.query(soqlQuery));
    }

    /**
     * Get PEs who aren't resolved by OrderSummaryID list
     */
    public static List<ProcessException> getOpenPEByOrderSummaryIdsAndTypes(Set<Id> orderSummaryIds, List<String> types) {
        String resolved = CEL_OMS_Constants.status_resolved;
        String soqlQuery =
            soqlQueryTemplate +
            'FROM ProcessException WHERE AttachedToId IN :orderSummaryIds AND cel_type__c IN :types AND StatusCategory != :resolved';
        return ((List<ProcessException>) Database.query(soqlQuery));
    }

    public static List<ProcessException> getPE_ByOrderSummaryIdAndType(Id orderSummaryId, String type) {
        List<ProcessException> listPEs = new List<ProcessException>();
        if (orderSummaryId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM ProcessException WHERE OrderSummaryId = :orderSummaryId AND cel_type__c = :type';
            listPEs = ((List<ProcessException>) Database.query(soqlQuery));
        }
        return listPEs;
    }
    /**
    * @description 
    * @author Ahmed JOUINI | 24-03-2025 
    * @param Id preOrderId 
    * @param String type 
    * @return List<ProcessException> 
    **/
    public static List<ProcessException> getPE_ByPreOrderIdAndType(Id preOrderId, String type) {
        List<ProcessException> listPEs = new List<ProcessException>();
        if (preOrderId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM ProcessException WHERE AttachedToId = :preOrderId AND cel_type__c = :type';
            listPEs = ((List<ProcessException>) Database.query(soqlQuery));
        }
        return listPEs;
    }
}