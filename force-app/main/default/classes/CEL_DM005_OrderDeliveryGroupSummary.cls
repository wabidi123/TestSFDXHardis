/**
 * @Description        : Manage SQL Query for DeliveryGroup records
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 24-06-2025
 * Ver       Date            Author      		    Modification
 * 1.0    27-07-2022   Quentin Debaudringhien         Initial Version
 * 1.1    28/08/2025   Ahmed JOUINI
 * Ticket CELOMS-2035 : [ROLLOUT][ECO] add field "Delivery time range" in CreateFO payload
 * Ticket : CELOMS-2095 [NOVA] [SalesCreation] Interface update to add Adyen Merchant Ref
 **/
public with sharing class CEL_DM005_OrderDeliveryGroupSummary {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'cel_deliver_to_company_name__c, ' +
        'cel_deliver_to_apt_floor__c, ' +
        'cel_deliver_to_address_2__c, ' +
        'cel_deliver_to_first_name__c, ' +
        'cel_deliver_to_last_name__c, ' +
        'cel_deliver_to_title__c, ' +
        'cel_delivery_point__c, ' +
        'IsGift, ' +
        'GiftMessage, ' +
        'DeliverToStreet, ' +
        'DeliverToCity, ' +
        'DeliverToPostalCode, ' +
        'DeliverToCountry, ' +
        'DeliverToState, ' +
        'OrderDeliveryMethodId, ' +
        'GrandTotalAmount, ' +
        'OrderDeliveryGroupSummaryNumber, ' +
        'OrderSummaryId, ' +
        'cel_export_sale_registration__c, ' +
        'cel_sale_retry_number__c, ' +
        'cel_y2_sales_stump__c, ' +
        'cel_y2_sales_number__c, ' +
        'cel_send_sales__c, ' +
        'cel_type__c, ' +
        'cel_deliver_to_first_name_kanji__c, ' +
        'cel_deliver_to_last_name_kanji__c, ' +
        //Parent Fields :
        'OrderDeliveryMethod.Carrier, ' +
        'OrderDeliveryMethod.ReferenceNumber, ' +
        'OrderDeliveryMethod.cel_delivery_type__c, ' +
        'OrderDeliveryMethod.cel_need_allocation__c, ' +
        'OrderDeliveryMethod.cel_ext_id__c, ' +
        'OrderSummary.Account.cel_ext_account_id__c, ' +
        'OrderSummary.cel_purchase_sa__c, ' +
        'OrderSummary.cel_purchase_store__c, ' +
        'OrderSummary.OrderNumber, ' +
        'OrderSummary.OriginalOrderId, ' +
        'OrderSummary.cel_global_delivery_type__c, ' +
        'OrderSummary.cel_country_code__c, ' +
        'OrderSummary.cel_payment_journey__c, ' +
        'OrderSummary.cel_merchant_reference__c, ' +
        'OrderSummary.cel_external_sales_reference__c, ' +
        'OrderSummary.cel_purchase_sa_id__r.Email, ' +
        'cel_delivery_point__r.cel_store_external_reference__c, ' +
        //Child Fields :
        '(Select Id, cel_sku_id__c,Name, quantity, QuantityAvailableToFulfill, UnitPrice, TotalAdjustmentAmount, GrossUnitPrice, TotalAdjustmentAmtWithTax, TotalTaxAmount, TotalAmtWithTax, Product2Id, Product2.cel_id_sku__c, Product2.Family, OrderDeliveryGroupSummaryId  From OrderItemSummaries where Product2.Family != \'Delivery\' )';

    public static List<OrderDeliveryGroupSummary> getByIds(Set<Id> orderDeliveryGroupSummaryIds) {
        List<OrderDeliveryGroupSummary> listOrderDeliveryGroupSummaries;
        if (orderDeliveryGroupSummaryIds != null && orderDeliveryGroupSummaryIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM OrderDeliveryGroupSummary WHERE Id IN :orderDeliveryGroupSummaryIds';
            listOrderDeliveryGroupSummaries = ((List<OrderDeliveryGroupSummary>) Database.query(soqlQuery));
        }

        return listOrderDeliveryGroupSummaries;
    }

    public static OrderDeliveryGroupSummary getById(Id orderDeliveryGroupSummaryId) {
        List<OrderDeliveryGroupSummary> listOrderDeliveryGroupSummaries;
        String soqlQuery = soqlQueryTemplate + 'FROM OrderDeliveryGroupSummary WHERE Id = :orderDeliveryGroupSummaryId';
        listOrderDeliveryGroupSummaries = ((List<OrderDeliveryGroupSummary>) Database.query(soqlQuery));
        if (listOrderDeliveryGroupSummaries != null && listOrderDeliveryGroupSummaries.size() > 0) {
            return listOrderDeliveryGroupSummaries.get(0);
        }
        return null;
    }

    /**
     * @author Quentin
     * @date 27/07/2022
     * @description This Methode Allow to get the deliverygroup associed with the fulfillmentOrder
     * @param
     **/
    public static Id getDeliveryGroupSummaryByFO(Id fulfillmentOrderId) {
        // find the order summary and related items
        FulfillmentOrder fulfillmentOrder = [
            SELECT OrderSummaryId, (SELECT OrderItemSummaryId FROM FulfillmentOrderLineItems)
            FROM FulfillmentOrder
            WHERE Id = :fulfillmentOrderId
        ];

        List<Id> itemSummaryIds = new List<Id>();
        for (FulfillmentOrderLineItem fulfillmentLineItem : fulfillmentOrder.FulfillmentOrderLineItems) {
            itemSummaryIds.add(fulfillmentLineItem.OrderItemSummaryId);
        }

        // query directy the order items and select the group ip
        OrderItemSummary orderItemSummary = [
            SELECT OrderDeliveryGroupSummaryId
            FROM OrderItemSummary
            WHERE OrderSummaryId = :fulfillmentOrder.OrderSummaryId AND Id IN :itemSummaryIds
            LIMIT 1
        ];

        return orderItemSummary.OrderDeliveryGroupSummaryId;
    }
    /**
     * @author Quentin
     * @date 13/09/2023
     * @description This Methode Allow to get the deliverygroup associed with the orderSummary
     * @param
     **/
    public static OrderDeliveryGroupSummary getDeliveryGroupSummaryByOS(Id OrderSumId) {
        List<OrderDeliveryGroupSummary> listOrderDeliveryGroupSummaries;
        String soqlQuery =
            soqlQueryTemplate +
            'FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :OrderSumId AND OrderDeliveryMethod.cel_need_allocation__c = TRUE';
        listOrderDeliveryGroupSummaries = ((List<OrderDeliveryGroupSummary>) Database.query(soqlQuery));
        return listOrderDeliveryGroupSummaries.get(0);
    }

    /**
     * @description
     * @author Ismail Mallek | 14-03-2024
     * @param Id OrderSumId
     * @return OrderDeliveryGroupSummary
     **/
    public static List<OrderDeliveryGroupSummary> getDeliveryGroupSummariesByOS(Id OrderSumId) {
        List<OrderDeliveryGroupSummary> listOrderDeliveryGroupSummaries;
        String soqlQuery = soqlQueryTemplate + 'FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :OrderSumId';
        listOrderDeliveryGroupSummaries = ((List<OrderDeliveryGroupSummary>) Database.query(soqlQuery));
        return listOrderDeliveryGroupSummaries;
    }

    /**
     * @description This Methode Allow to get the OrderDeliveryGroupSummaries associed with the orderSummary
     * @author Ismail Mallek | 05-02-2024
     * @param Id OrderSumId
     * @return OrderDeliveryGroupSummary
     **/
    public static OrderDeliveryGroupSummary getOdgsTakeAwayByOS(Id OrderSumId) {
        List<OrderDeliveryGroupSummary> listOrderDeliveryGroupSummaries;
        String deliveryTypeTA = CEL_OMS_Constants.DELIVERY_TA_SMALL;
        String soqlQuery =
            soqlQueryTemplate +
            'FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :OrderSumId AND OrderDeliveryMethod.cel_delivery_type__c = :deliveryTypeTA';
        listOrderDeliveryGroupSummaries = ((List<OrderDeliveryGroupSummary>) Database.query(soqlQuery));
        return listOrderDeliveryGroupSummaries.get(0);
    }

    /**
     * @description
     * @author Ismail Mallek | 29-03-2024
     * @param Id orderDeliveryGroupId
     * @return OrderDeliveryGroupSummary
     **/
    public static OrderDeliveryGroupSummary getOdgsByODGId(Id orderDeliveryGroupId) {
        List<OrderDeliveryGroupSummary> listOrderDeliveryGroupSummaries;
        String soqlQuery = soqlQueryTemplate + 'FROM OrderDeliveryGroupSummary WHERE OriginalOrderDeliveryGroupId = :orderDeliveryGroupId';
        listOrderDeliveryGroupSummaries = ((List<OrderDeliveryGroupSummary>) Database.query(soqlQuery));
        if (listOrderDeliveryGroupSummaries != null && listOrderDeliveryGroupSummaries.size() > 0) {
            return listOrderDeliveryGroupSummaries.get(0);
        }
        return null;
    }
}