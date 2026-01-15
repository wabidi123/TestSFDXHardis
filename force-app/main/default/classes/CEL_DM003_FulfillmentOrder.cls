/**
 * @Description        : Manage SQL Query for Fulfillment Order records
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 18-02-2025
 * Ver       Date            Author      		    Modification
 * 1.0    22-07-2022   Quentin Debaudringhien         Initial Version
 **/
public with sharing class CEL_DM003_FulfillmentOrder {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'cel_fulfillment_order_external_id__c, ' +
        'FulfillmentOrderNumber, ' +
        'Type, ' +
        'cel_delivery_type__c, ' +
        'cel_expected_delivery_date__c, ' +
        'cel_expected_preparation_date__c, ' +
        'FulfilledFromLocationId, ' +
        'cel_gift_message__c, ' +
        'cel_carrier_name__c, ' +
        'FulfilledToPhone, ' +
        'FulfilledToCity, ' +
        'FulfilledToState, ' +
        'FulfilledToPostalCode, ' +
        'FulfilledToCountry, ' +
        'FulfilledToStreet, ' +
        'OrderSummaryId, ' +
        'GrandTotalAmount, ' +
        'cel_retry_counter_allocation__c, ' +
        'cel_elligible_for_realloc__c, ' +
        'cel_retry_limit_allocation__c, ' +
        'cel_retry_counter_export__c,' +
        'cel_retry_counter_Paiement_export__c, ' +
        'cel_excluded_stock_location_list__c, ' +
        'cel_fulfillment_sequence__c, ' +
        'cel_fo_original_ref__c, ' +
        'cel_exported__c, ' +
        'Status, ' +
        'cel_Y2_status__c, ' +
        'cel_capture_status__c, ' +
        'cel_capture_status_exported__c, ' +
        'cel_y2_number__c, ' +
        'cel_y2_stump__c, ' +
        'cel_y2_type__c, ' +
        'cel_y2_stump_deposit__c, ' +
        'cel_y2_number_deposit__c, ' +
        'cel_date_create__c, ' +
        'CurrencyIsoCode, ' +
        'InvoiceId, ' +
        'FulfilledToAddress, ' +
        'FulfilledToName, ' +
        'cel_pre_order_fulfillment__c, ' +
        'cel_pre_order_expected_release_date__c, ' +
        //Parent Fields :
        'OrderSummary.cel_allocation_done__c, ' +
        'DeliveryMethod.cel_delivery_type__c, ' +
        'OrderSummary.Status, ' +
        'OrderSummary.cel_area__c, ' +
        'OrderSummary.cel_purchase_store__c, ' +
        'OrderSummary.cel_sales_channel__c, ' +
        'DeliveryMethod.ReferenceNumber, ' +
        'cel_fulfilled_to_location__r.ExternalReference, ' +
        'cel_fulfilled_to_location__r.cel_store_external_reference__c, ' +
        'FulfilledFromLocation.ExternalReference, ' +
        'FulfilledFromLocation.cel_store_external_reference__c, ' +
        'FulfilledFromLocation.Name, ' +
        'FulfilledFromLocation.cel_email__c, ' +
        'Account.Name, ' +
        //Child Fields :
        '(Select Id, OwnerId, AttachedToId, CaseId, Message, Category, ExternalReference, OrderSummaryId, Priority, Severity, Status, cel_type__c From ProcessExceptions), ' +
        '(Select Id, cel_sku_id__c, cel_mto_spdm__c, Description,OrderItem.Id, OrderItem.Product2.cel_id_sku__c, OrderItem.Product2.cel_color_gen_name__c, OrderItem.Product2.Family, Quantity, ' +
        ' UnitPrice, GrossUnitPrice, TotalAdjustmentAmount, TotalAdjustmentAmountWithTax, TotalTaxAmount, TotalAdjustmentTaxAmount, ' +
        ' OrderItemSummary.cel_pre_order_campaign__c, OrderItemSummary.QuantityAvailableToFulfill, OrderItemSummary.cel_event_code__c,OrderItemSummary.cel_purchase_SA__c, OrderItemSummary.cel_product_tax_class_id__c, (SELECT Id, Amount, OrderItemTaxLineItemSummary.cel_TaxType__c from FulfillmentOrderItemTaxes) ' +
        ' From FulfillmentOrderLineItems), ' +
        '(Select Id, cel_transfer_fulfillment_external_id__c, cel_tfo_original_ref__c, cel_parent_fulfillment__c, cel_fulfilled_from_location__c,cel_fulfilled_from_location__r.ExternalReference, cel_fulfilled_to_location__c,cel_fulfilled_to_location__r.ExternalReference, cel_carrier_name__c, cel_expected_delivery_date__c  From Transfers_Fulfillment_Orders__r) ';

    public static List<FulfillmentOrder> getByIds(Set<Id> fulfillmentOrderIds) {
        List<FulfillmentOrder> listFulfillmentOrders;
        if (fulfillmentOrderIds != null && fulfillmentOrderIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM FulfillmentOrder WHERE Id IN :fulfillmentOrderIds';
            listFulfillmentOrders = ((List<FulfillmentOrder>) Database.query(soqlQuery));
        }

        return listFulfillmentOrders;
    }

    public static FulfillmentOrder getById(Id fulfillmentOrderId) {
        List<FulfillmentOrder> listFulfillmentOrders = CEL_DM003_FulfillmentOrder.getByIds(new Set<Id>{ fulfillmentOrderId });
        if (listFulfillmentOrders != null && listFulfillmentOrders.size() > 0) {
            return listFulfillmentOrders.get(0);
        }
        return null;
    }

    public static List<FulfillmentOrder> getByStatus(String fulfillmentOrderStatus) {
        String soqlQuery = soqlQueryTemplate + 'FROM FulfillmentOrder WHERE Status = :fulfillmentOrderStatus';
        List<FulfillmentOrder> listFulfillmentOrders = ((List<FulfillmentOrder>) Database.query(soqlQuery));
        return listFulfillmentOrders;
    }

    public static List<FulfillmentOrder> getFOForPaymentAlloc(String orderSummaryId) {
        String soqlQuery = soqlQueryTemplate + 'FROM FulfillmentOrder WHERE OrderSummaryId = :orderSummaryId AND Status NOT IN (\'Rejected\') order by FulfillmentOrderNumber Desc';
        List<FulfillmentOrder> listFulfillmentOrders = ((List<FulfillmentOrder>) Database.query(soqlQuery));
        return listFulfillmentOrders;
    }

    public static AggregateResult getSequence(String orderSummaryId) {
        AggregateResult result = Database.query(
            'SELECT MAX(cel_fulfillment_sequence__c) max FROM FulfillmentOrder WHERE OrderSummaryId = :orderSummaryId'
        );
        return result;
    }

    public static List<FulfillmentOrder> getByInvoiceId(Id invoiceId) {
        List<FulfillmentOrder> listFulfillmentOrders;
        if (!String.isBlank(invoiceId)) {
            String soqlQuery = soqlQueryTemplate + 'FROM FulfillmentOrder WHERE InvoiceId = :invoiceId';
            listFulfillmentOrders = ((List<FulfillmentOrder>) Database.query(soqlQuery));
        }

        return listFulfillmentOrders;
    }

    public static List<FulfillmentOrder> getByOrderId(Id orderId) {
        List<FulfillmentOrder> listFulfillmentOrders;
        if (!String.isBlank(orderId)) {
            String soqlQuery = soqlQueryTemplate + 'FROM FulfillmentOrder WHERE OrderId = :orderId';
            listFulfillmentOrders = ((List<FulfillmentOrder>) Database.query(soqlQuery));
        }

        return listFulfillmentOrders;
    }

    public static List<FulfillmentOrder> getByOrderSumId(Id orderSumId) {
        List<FulfillmentOrder> listFulfillmentOrders;
        if (!String.isBlank(orderSumId)) {
            String soqlQuery = soqlQueryTemplate + 'FROM FulfillmentOrder WHERE OrderSummaryId = :orderSumId';
            listFulfillmentOrders = ((List<FulfillmentOrder>) Database.query(soqlQuery));
        }

        return listFulfillmentOrders;
    }
}