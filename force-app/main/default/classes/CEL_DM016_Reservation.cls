/**
 * @Description        : Manage SQL Query for Reservation records
 * @Author             : Ismail Mallek
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 27-11-2024
 * Ver       Date            Author      		    Modification
 * 1.0    24/11/2023       Ismail Mallek          Initial Version
 **/
public with sharing class CEL_DM016_Reservation {

    public static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'cel_grand_total_amount__c, ' +
        'cel_order_summary__c, ' +
        'cel_reservation_date__c, ' +
        'cel_reservation_number__c, ' +
        'cel_reservation_status__c, ' +
        'cel_algo_reservation_id__c, ' +
        'cel_Y2_reservation_number__c, ' +
        'cel_Y2_reservation_stump__c, ' +
        'cel_Y2_reservation_type__c, ' +
        'CurrencyIsoCode, ' +
        'cel_retry_counter_export__c, ' +
        'cel_location__c, ' +
        'cel_reservation_status_algo__c, ' +
        'cel_reservation_status_Y2__c, ' +
        'cel_type__c, ' +
        //Parent Fields :
        'cel_location__r.CurrencyIsoCode, ' +
        'cel_location__r.cel_store_external_reference__c, ' +
        'cel_location__r.ExternalReference, ' +
        'cel_order_summary__r.Status, ' +
        'cel_order_summary__r.OrderNumber, ' +
        'cel_order_summary__r.Account.cel_ext_account_id__c, ' +
        //Child Fields :
        '(Select Id, OwnerId, AttachedToId, CaseId, Message, Category, ExternalReference, OrderSummaryId, Priority, Severity, Status, cel_type__c From ProcessExceptions), ' +
        '(Select Id, cel_reservation_line_number__c, Name, cel_id_sku__c, cel_gross_unit_price__c, cel_quantity__c, cel_unit_price__c, cel_reservation__c, cel_total_tax_amount__c, cel_order_product_summary__c, cel_order_product_summary__r.cel_product_tax_class_id__c, cel_order_product_summary__r.Name' +
        ' From Reservation_Line_Items__r) ';

    public static List<cel_reservation__c> getByIds(Set<Id> reservationIds) {
        List<cel_reservation__c> listReservations;
        if (reservationIds != null && reservationIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM cel_reservation__c WHERE Id IN :reservationIds';
            listReservations = ((List<cel_reservation__c>) Database.query(soqlQuery));
        }
        return listReservations;
    }

    public static cel_reservation__c getById(Id reservationId) {
        List<cel_reservation__c> listReservations = CEL_DM016_Reservation.getByIds(new Set<Id>{ reservationId });
        if (listReservations != null && listReservations.size() > 0) {
            return listReservations.get(0);
        }
        return null;
    }

    public static List<cel_reservation__c> getByOrderSumAndReservStatus(string orderSummaryId, List<String> reservationStatus) {
        List<cel_reservation__c> listReservations;
        String soqlQuery =
            soqlQueryTemplate +
            'FROM cel_reservation__c WHERE cel_order_summary__c = :orderSummaryId AND cel_reservation_status__c IN :reservationStatus';
        listReservations = ((List<cel_reservation__c>) Database.query(soqlQuery));
        return listReservations;
    }

    public static List<cel_reservation__c> getByOrderSummaryId(string orderSummaryId) {
        List<cel_reservation__c> listReservations;
        String soqlQuery = soqlQueryTemplate + 'FROM cel_reservation__c WHERE cel_order_summary__c = :orderSummaryId';
        listReservations = ((List<cel_reservation__c>) Database.query(soqlQuery));
        return listReservations;
    }

     public static List<cel_reservation__c> getByOrderSummaryIds(Set<Id> orderSummaryIds) {
        List<cel_reservation__c> listReservations;
        String soqlQuery = soqlQueryTemplate + 'FROM cel_reservation__c WHERE cel_order_summary__c IN :orderSummaryIds';
        listReservations = ((List<cel_reservation__c>) Database.query(soqlQuery));
        return listReservations;
    }

    public static List<cel_reservation__c> getTAReservationByOrderSummaryIds(Set<Id> orderSummaryIds) {
        List<cel_reservation__c> listReservations;
        String typeResa = CEL_OMS_Constants.TYPE_TA;
        String soqlQuery = soqlQueryTemplate + 'FROM cel_reservation__c WHERE cel_order_summary__c IN :orderSummaryIds AND cel_type__c = :typeResa';
        listReservations = ((List<cel_reservation__c>) Database.query(soqlQuery));
        return listReservations;
    }
}