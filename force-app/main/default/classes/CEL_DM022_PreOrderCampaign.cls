/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 08-01-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   08-01-2025   Ahmed JOUINI   Initial Version
  * Ticket : CELOMS-1827 [PRE ORDER][LOT 2] : create PE for PRE ORDER process.
 **/
public with sharing class CEL_DM022_PreOrderCampaign {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'Name, ' +
        'cel_external_reference_anaplan__c, ' +
        'cel_status__c, ' +
        'cel_collection__c, ' +
        'cel_start_date__c, ' +
        'cel_end_date__c, ' +
        'cel_delivery_date__c, ' +
        'cel_stock_zone__c, ' +
        'cel_quantity_consumption__c, ' +
        'cel_pre_order_quantity__c, ' +
        'cel_algo_quota_id__c, ' +
        'cel_default_stock_location__c, ' +
        'cel_algo_initialization_status__c, ' +
        '(Select Id, OwnerId, AttachedToId, CaseId, Message, Category, ExternalReference, OrderSummaryId, Priority, Severity, Status, cel_type__c From ProcessExceptions), ' +
        'cel_product__r.cel_id_sku__c ';

    public static cel_pre_order_campaign__c getById(Id preOrderCampaignId) {
        List<cel_pre_order_campaign__c> listPreOrderCampaign = new List<cel_pre_order_campaign__c>();
        if (preOrderCampaignId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM cel_pre_order_campaign__c WHERE Id = :preOrderCampaignId';
            listPreOrderCampaign = ((List<cel_pre_order_campaign__c>) Database.query(soqlQuery));
            if (listPreOrderCampaign != null && listPreOrderCampaign.size() > 0) {
                return listPreOrderCampaign.get(0);
            }
        }
        return null;
    }

    public static Map<Id, cel_pre_order_campaign__c> getByIds(List<Id> preOrderCampaignIds) {
        Map<Id, cel_pre_order_campaign__c> campaignMap = new Map<Id, cel_pre_order_campaign__c>();
    
        if (preOrderCampaignIds != null && !preOrderCampaignIds.isEmpty()) {
            String soqlQuery = soqlQueryTemplate + 'FROM cel_pre_order_campaign__c WHERE Id IN :preOrderCampaignIds';
            List<cel_pre_order_campaign__c> listPreOrderCampaigns = (List<cel_pre_order_campaign__c>) Database.query(soqlQuery);
            campaignMap.putAll(listPreOrderCampaigns);
        }
    
        return campaignMap;
    }  
}