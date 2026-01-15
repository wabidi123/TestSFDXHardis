/**
 * @Description        : Manage SQL Query for Order Summary records
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 05-05-2025
 * Ver       Date            Author      		    Modification
 * 1.0    23/06/2022   Pape Babacar DIOUF          Initial Version
 * 1.1    15/05/2025   Ahmed JOUINI
 * Ticket CELOMS-2035 : [ROLLOUT][ECO] add field "Delivery time range" in CreateFO payload
 **/
public with sharing class CEL_DM001_OrderSummary {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'OriginalOrderId, ' +
        'cel_global_delivery_type__c, ' +
        'cel_stockpool_id__c, ' + // HD
        'cel_country_code__c, ' +
        'status, ' +
        'OrderNumber, ' +
        'CurrencyIsoCode, ' +
        'OrderedDate, ' +
        'cel_purchase_store__c, ' +
        'cel_purchase_sa__c,' +
        'GrandTotalAmount, ' +
        'cel_billing_company_name__c, ' +
        'BillingPhoneNumber, ' +
        'BillingStreet, ' +
        'BillingPostalCode, ' +
        'BillingState, ' +
        'BillingCity, ' +
        'BillingCountry, ' +
        'cel_billing_apt_floor__c, ' +
        'cel_billing_address_2__c, ' +
        'cel_sales_channel__c, ' +
        'cel_digital_store__c, ' +
        'cel_billing_title__c, ' +
        'cel_billing_first_name__c, ' +
        'cel_billing_last_name__c, ' +
        'cel_area__c, ' +
        'cel_merchant_reference__c, ' +
        'cel_is_order_with_deposit__c, ' +
        'AccountId, ' +
        'cel_is_multi_payment__c, ' +
        'cel_payment_journey__c, ' +
        'cel_order_locale__c , ' +
        'cel_email_disable__c, '+
        'cel_initial_expected_delivery_date__c, ' +
        'cel_delivery_time_range__c, ' +
        'cel_external_sales_reference__c, ' +
        'cel_excluded_location__c, ' +
        //Parent Fields :
        'SalesChannel.SalesChannelName, ' +
        'Account.cel_ext_account_id__c, ' +
        'Account.cel_customer_local_tax_ID__c, ' +
        'Account.PersonContactId, ' +
        'BillToContact.Salutation, ' +
        'BillToContact.FirstName, ' +
        'BillToContact.LastName, ' +
        //Child Fields :
        '(Select Id, OwnerId, AttachedToId, CaseId, Message, Category, ExternalReference, OrderSummaryId, Priority, Severity, Status, cel_type__c From ProcessExceptions), ' +
        '(Select Id, DeliverToStreet, DeliverToCity, DeliverToPostalCode, DeliverToCountry, DeliverToState, cel_delivery_point__c, OrderSummaryId, OrderDeliveryMethodId, OrderDeliveryMethod.ReferenceNumber, OrderDeliveryMethod.cel_delivery_type__c, cel_type__c From OrderDeliveryGroupSummaries WHERE OrderDeliveryMethod.cel_need_allocation__c = true), ' +
        '(Select Id, quantity, Product2Id, Product2.cel_id_sku__c, Product2.Family, OrderDeliveryGroupSummaryId  From OrderItemSummaries ), ' +
        '(Select Id, PaymentMethodId, PaymentMethod.ImplementorType From OrderPaymentSummaries ORDER BY CreatedDate ASC), ' +
        '(SELECT Id, cel_grand_total_amount__c, cel_order_summary__c, cel_reservation_date__c, cel_reservation_number__c, cel_reservation_status__c, CurrencyIsoCode, cel_retry_counter_export__c, cel_location__r.CurrencyIsoCode, cel_location__r.cel_store_external_reference__c, cel_location__r.ExternalReference, cel_order_summary__r.Status, cel_order_summary__r.OrderNumber, cel_order_summary__r.Account.cel_ext_account_id__c From Reservations__r WHERE cel_reservation_status__c = \'CREATED\'), ' +
        '(Select Id, cel_exported__c, cel_retry_counter_export__c, OrderSummaryId, cel_capture_status__c, cel_capture_status_exported__c, cel_y2_number__c, cel_y2_stump__c, cel_y2_type__c, cel_y2_stump_deposit__c, cel_y2_number_deposit__c, Status from FulfillmentOrders) ';

    public static List<OrderSummary> getByIds(Set<Id> orderSummaryIds) {
        List<OrderSummary> listOrderSummaries = new List<OrderSummary>();
        if (orderSummaryIds != null && orderSummaryIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM OrderSummary WHERE Id IN :orderSummaryIds';
            listOrderSummaries = ((List<OrderSummary>) Database.query(soqlQuery));
        }
        return listOrderSummaries;
    }

    public static OrderSummary getById(Id orderSummaryId) {
        List<OrderSummary> listOrderSummaries = CEL_DM001_OrderSummary.getByIds(new Set<Id>{ orderSummaryId });
        if (listOrderSummaries != null && listOrderSummaries.size() > 0) {
            return listOrderSummaries.get(0);
        }
        return null;
    }
}