/**
 * @Description        : Manage SQL Query for OrderItemSummary records
 * @Author             : Ismail Mallek
 * @Group              : OMS
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 24-06-2025
 * Ver       Date            Author      		    Modification
 * 1.0    22-01-2024      Ismail Mallek            Initial Version
 * Ticket : CELOMS-1843 [SOM x SEAMLESS][CA] Sales creation adaptation
 * 2.0    23-06-2024    : Ahmed Jouini
 * Ticket : CELOMS-2067 [PBL EXPIRED] : update flow to cancel item if pbl cancelled
 **/

public with sharing class CEL_DM012_OrderItemSummary {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'Name, ' +
        'cel_sku_id__c, ' +
        'quantity, ' +
        'QuantityAvailableToFulfill, ' +
        'Product2Id, ' +
        'OrderDeliveryGroupSummaryId, ' +
        'CurrencyIsoCode, ' +
        'UnitPrice, ' +
        'grossUnitPrice, ' +
        'cel_status__c, ' +
        'TotalPrice, ' +
        'TotalTaxAmount, ' +
        'totalAdjustmentAmount, ' +
        'TotalAdjustmentAmtWithTax, ' +
        'AdjustedLineAmtWithTax, ' +
        'cel_product_tax_class_id__c, ' +
        'cel_purchase_sa_id__c, ' +
        'cel_original_TotalAmtWithTax__c, ' +
        'cel_pre_order_campaign__c, ' +
        'cel_pre_order_item_status__c , ' +
        //Parent Fields :
        'Product2.cel_id_sku__c, ' +
        'Product2.Family, ' +
        'Product2.cel_ean_code__c, ' +
        //Child Fields :
        '(SELECT Id, Rate, Type, cel_TaxType__c, Amount from OrderItemTaxLineItemSummaries), ' +
        '(SELECT Amount, Name from OrderItemAdjustmentLineItemSummaries) ';

    public static List<OrderItemSummary> getByIds(Set<Id> OrderItemSummaryIds) {
        List<OrderItemSummary> listOrderItemSummaries;
        if (OrderItemSummaryIds != null && OrderItemSummaryIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM OrderItemSummary WHERE Id IN :OrderItemSummaryIds';
            listOrderItemSummaries = ((List<OrderItemSummary>) Database.query(soqlQuery));
        }

        return listOrderItemSummaries;
    }

    public static List<OrderItemSummary> getByOrderDeliveryGroupSummaryIds(Set<Id> odgsIds) {
        List<OrderItemSummary> listOrderItemSummaries;
        if (odgsIds != null && odgsIds.size() > 0) {
            String familyIsDelivery = CEL_OMS_Constants.productFamily_delivery;
            String soqlQuery =
                soqlQueryTemplate +
                'FROM OrderItemSummary WHERE OrderDeliveryGroupSummaryId IN :odgsIds AND orderItemSummary.Product2.Family != :familyIsDelivery and QuantityAvailableToFulfill > 0';
            listOrderItemSummaries = ((List<OrderItemSummary>) Database.query(soqlQuery));
        }

        return listOrderItemSummaries;
    }

    public static Integer getNumberActiveOrderItems(Id preOrderId) {
        if (preOrderId == null) {
            return 0;
        }

        // Requête SOQL avec COUNT()
        String soqlQuery =
            'SELECT COUNT() ' +
            'FROM OrderItemSummary ' +
            'WHERE cel_pre_order_campaign__c = :preOrderId ' +
            'AND cel_pre_order_item_status__c = \'Active\'';

        return Database.countQuery(soqlQuery);
    }

    /**
    * @description 
    * @author Ahmed JOUINI | 23-06-2025 
    * @param Id OrderSummaryId 
    * @return List<OrderItemSummary> 
    **/
    public static List<OrderItemSummary> getByOrderSummaryId(Id OrderSummaryId) {
        List<OrderItemSummary> listOrderItemSummaries;
        if (OrderSummaryId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM OrderItemSummary WHERE OrderSummaryId = :OrderSummaryId';
            listOrderItemSummaries = ((List<OrderItemSummary>) Database.query(soqlQuery));
        }

        return listOrderItemSummaries;
    }
    
}