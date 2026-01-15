/**
 * @Description        : Manage SQL Query for Transfer Fulfillment Order records
 * @Author             : Salma HISTANE
 * @Group              :
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 28-05-2024
 * Ver       Date            Author      		    Modification
 * 1.0    18-08-2022   Salma HISTANE         Initial Version
 **/
public with sharing class CEL_DM007_TransferFulfillmentOrder {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'Name, ' +
        'cel_carrier_name__c, ' +
        'cel_expected_delivery_date__c, ' +
        'cel_expected_preparation_date__c, ' +
        'cel_order_summary__c, ' +
        'cel_original_order__c, ' +
        'cel_reason_code__c, ' +
        'cel_status__c, ' +
        'cel_tracking_url__c, ' +
        'cel_fulfilled_to_location__c, ' +
        'cel_fulfilled_from_location__c, ' +
        //Parent Fields :
        'cel_order_summary__r.cel_area__c, ' +
        'cel_order_summary__r.cel_purchase_store__c, ' +
        'cel_delivery_method__r.ReferenceNumber, ' +
        'cel_fulfilled_to_location__r.ExternalReference, ' +
        'cel_fulfilled_from_location__r.ExternalReference, ' +
        'cel_fulfilled_to_location__r.Name, ' +
        'cel_fulfilled_from_location__r.Name, ' +
        'cel_fulfilled_to_location__r.cel_email__c, ' +
        'cel_fulfilled_from_location__r.cel_email__c, ' +
        'cel_parent_fulfillment__r.Id, ' +
        'cel_parent_fulfillment__r.cel_fulfillment_order_external_id__c, ' +
        'cel_parent_fulfillment__r.Status, ' +
        //Child Fields :

        '(Select Id, cel_original_quantity__c, cel_product2_Id__r.cel_id_sku__c,cel_product2_Id__r.cel_color_gen_name__c, cel_quantity__c, cel_transfer_fulfillment_order__c, Name From Transfers_Fulfillment_Order_Line_Items__r) ';

    public static List<cel_transfer_fulfillment_order__c> getByIds(Set<Id> transferFulfillmentOrderIds) {
        List<cel_transfer_fulfillment_order__c> listTransferFulfillmentOrders;
        if (transferFulfillmentOrderIds != null && transferFulfillmentOrderIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + ' FROM cel_transfer_fulfillment_order__c WHERE Id IN :transferFulfillmentOrderIds';
            listTransferFulfillmentOrders = ((List<cel_transfer_fulfillment_order__c>) Database.query(soqlQuery));
            return listTransferFulfillmentOrders;
        }
        return null;
    }

    public static cel_transfer_fulfillment_order__c getById(Id transferFulfillmentOrderId) {
        List<cel_transfer_fulfillment_order__c> listTransferFulfillmentOrders = CEL_DM007_TransferFulfillmentOrder.getByIds(
            new Set<Id>{ transferFulfillmentOrderId }
        );
        if (listTransferFulfillmentOrders != null && listTransferFulfillmentOrders.size() > 0) {
            return listTransferFulfillmentOrders.get(0);
        }
        return null;
    }

    public static List<cel_transfer_fulfillment_order__c> getByFulfillmentOrderIdAndStatus(String fulfillmentOrderId, List<String> listStatusTFO) {
        List<cel_transfer_fulfillment_order__c> listTransferFulfillmentOrders = new List<cel_transfer_fulfillment_order__c>();
        if (fulfillmentOrderId != null) {
            String soqlQuery = soqlQueryTemplate + ' FROM cel_transfer_fulfillment_order__c WHERE cel_parent_fulfillment__c = :fulfillmentOrderId';
            if (listStatusTFO != null && !listStatusTFO.isEmpty())
                soqlQuery += ' AND cel_status__c IN :listStatusTFO';
            listTransferFulfillmentOrders = ((List<cel_transfer_fulfillment_order__c>) Database.query(soqlQuery));
        }
        return listTransferFulfillmentOrders;
    }

    public static AggregateResult getSequence(String orderSummaryId) {
        AggregateResult result = Database.query(
            'SELECT MAX(cel_transfer_sequence__c) max FROM cel_transfer_fulfillment_order__c WHERE cel_order_summary__c = :orderSummaryId'
        );
        return result;
    }
}