public with sharing class CEL_OMS_OrderDeliveryGroupSummary {
    @AuraEnabled(cacheable=true)
    public static List<ODGSWrapper> getData(String recordId) {
        List<ODGSWrapper> response = new List<ODGSWrapper>();

        List<OrderDeliveryGroupSummary> odgsList = [
            SELECT
                Id,
                OrderDeliveryMethod.Name,
                OrderDeliveryMethod.cel_need_allocation__c,
                OrderDeliveryMethod.cel_delivery_type__c,
                DeliverToAddress,
                DeliverToName,
                EmailAddress,
                PhoneNumber,
                (
                    SELECT
                        Id,
                        Name,
                        cel_sku_id__c,
                        QuantityOrdered,
                        QuantityCanceled,
                        Quantity,
                        cel_status__c,
                        format(UnitPrice) UnitPrice,
                        format(cel_original_TotalAdjustmentAmount__c) cel_original_TotalAdjustmentAmount__c,
                        format(cel_original_TotalTaxAmount__c) cel_original_TotalTaxAmount__c,
                        format(cel_original_TotalAmtWithTax__c) cel_original_TotalAmtWithTax__c,
                        Product2.DisplayUrl,
                        OriginalOrderItemId
                    FROM OrderItemSummaries
                )
            FROM OrderDeliveryGroupSummary
            WHERE OrderSummaryId = :recordId
        ];
        System.debug('(odgsList)' + odgsList);

        Set<Id> orderItemIds = new Set<Id>();
        for (OrderDeliveryGroupSummary odgs : odgsList) {
            for (OrderItemSummary item : odgs.OrderItemSummaries) {
                orderItemIds.add(item.OriginalOrderItemId);
            }
        }
        Map<Id, OrderItem> orderItemMap = new Map<Id, OrderItem>(
            [
                SELECT Id,
                format(UnitPrice) UnitPrice
                FROM OrderItem
                WHERE Id IN :orderItemIds
            ]
        );        

        for (OrderDeliveryGroupSummary odgs : odgsList) {
            ODGSWrapper odgsWrapper = new ODGSWrapper();
            odgsWrapper.Id = odgs.Id;
            odgsWrapper.deliveryMethodName = odgs.OrderDeliveryMethod.Name;
            odgsWrapper.deliverToName = odgs.DeliverToName;
            odgsWrapper.deliverToPhone = odgs.PhoneNumber;
            odgsWrapper.deliverToEmail = odgs.EmailAddress;
            odgsWrapper.shippingAddress = odgs.DeliverToAddress;
            odgsWrapper.needAllocation = odgs.OrderDeliveryMethod.cel_need_allocation__c;
            odgsWrapper.deliveryType = odgs.OrderDeliveryMethod.cel_delivery_type__c;
            odgsWrapper.iconName = CEL_OMS_Delivery_Type__mdt.getInstance(odgsWrapper.deliveryType) != null
            ? CEL_OMS_Delivery_Type__mdt.getInstance(odgsWrapper.deliveryType).cel_delivery_icon__c
            : 'standard:store';
            odgsWrapper.deliveryTypeLabel=CEL_OMS_Utils.getPicklistLabel(OrderDeliveryMethod.SObjectType, 'cel_delivery_type__c', odgsWrapper.deliveryType);

            odgsWrapper.css_class = odgs.OrderDeliveryMethod.cel_need_allocation__c ? 'need-allocation' : 'no-allocation-needed';
            List<ODGSLineWrapper> items = new List<ODGSLineWrapper>();
            for (OrderItemSummary item : odgs.OrderItemSummaries) {
                ODGSLineWrapper line = new ODGSLineWrapper();
                line.Id = item.Id;
                line.url = '/' + item.Id;
                line.Name = item.Name;
                line.SKU = item.cel_sku_id__c;
                line.QuantityOrdered = item.QuantityOrdered;
                line.QuantityCanceled = item.QuantityCanceled;
                line.Status = item.cel_status__c;
                OrderItem originalItem = orderItemMap.get(item.OriginalOrderItemId);
                line.UnitPrice = originalItem.UnitPrice;
                line.originalTotalAdjustmentAmount = item.cel_original_TotalAdjustmentAmount__c;
                line.originalTotalTaxAmount = item.cel_original_TotalTaxAmount__c;
                line.originalTotalAmtWithTax = item.cel_original_TotalAmtWithTax__c;
                line.DisplayUrl = '<span><img src="' + item.Product2.DisplayUrl + '" alt="Picture" width="150" height="150" /></span>';
                items.add(line);
            }
            odgsWrapper.items = items;
            response.add(odgsWrapper);
        }

        return response;
    }

    public class ODGSWrapper {
        @AuraEnabled
        public Id Id { get; set; }
        @AuraEnabled
        public String deliveryMethodName { get; set; }
        @AuraEnabled
        public String deliverToName { get; set; }
        @AuraEnabled
        public String deliverToEmail { get; set; }
        @AuraEnabled
        public String deliverToPhone { get; set; }
        @AuraEnabled
        public Address shippingAddress { get; set; }
        @AuraEnabled
        public Boolean needAllocation { get; set; }
        @AuraEnabled
        public String deliveryType { get; set; }
        @AuraEnabled
        public String deliveryTypeLabel { get; set; }
        @AuraEnabled
        public String css_class { get; set; }
        @AuraEnabled
        public String iconName { get; set; }
        @AuraEnabled
        public List<ODGSLineWrapper> items { get; set; }
    }

    public class ODGSLineWrapper {
        @AuraEnabled
        public Id Id { get; set; }
        @AuraEnabled
        public String url { get; set; }
        @AuraEnabled
        public String Name { get; set; }
        @AuraEnabled
        public String SKU { get; set; }
        @AuraEnabled
        public Decimal QuantityOrdered { get; set; }
        @AuraEnabled
        public Decimal QuantityCanceled { get; set; }
        @AuraEnabled
        public String Status { get; set; }
        @AuraEnabled
        public Decimal UnitPrice { get; set; }
        @AuraEnabled
        public Decimal originalTotalAdjustmentAmount { get; set; }
        @AuraEnabled
        public Decimal originalTotalTaxAmount { get; set; }
        @AuraEnabled
        public Decimal originalTotalAmtWithTax { get; set; }
        @AuraEnabled
        public String DisplayUrl { get; set; }
    }
}