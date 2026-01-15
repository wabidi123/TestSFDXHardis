/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 22-04-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   08-01-2025   Ahmed JOUINI   Initial Version
 * Ticket : CELOMS-1827 [PRE ORDER][LOT 2] : create PE for PRE ORDER process
 * Ticket : CELOMS-1985 : [PREORDER] [SOM->ALGO] Order multi fulfillment-Campaign  consumption is made with just one SKU in ALGO
 **/
public with sharing class CEL_SRV014_PreOrder_Helper {
    static Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
    static CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.ALGO_UPDATE_CONSUMTION);

    public static void algoUpdateConsumption(List<String> preOrderCampaignIds) {
        Nebula.Logger.setScenario('CALLOUT_ALGO:CEL_SRV014_PreOrder_Helper : Batch Update Consumption');
        Map<Id, cel_pre_order_campaign__c> campaignMap = CEL_DM022_PreOrderCampaign.getByIds(preOrderCampaignIds);
        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        List<ProcessException> listPEToCreate = new List<ProcessException>();


        for (String campaignId : preOrderCampaignIds) {
            try {
                Nebula.Logger.info('Processing Campaign ID: ' + campaignId);
                cel_pre_order_campaign__c campaign = campaignMap.get(campaignId);

                if (campaign.ProcessExceptions != null) {
                    listPEsToUpdate.addAll(
                        CEL_OMS_Utils.resolveProcessExceptions(
                            campaign.ProcessExceptions,
                            CEL_OMS_Constants.PREORDER_CAMPAIGN_UPDATE_ALGO_CONSUMPTION
                        )
                    );
                }
                HttpResponse httpResponse = updateConsumption(campaign);

                if (httpResponse != null && httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                    Nebula.Logger.info('ALGO: Update Consumption SUCCESS - Status Code: ' + httpResponse.getStatusCode());
                } else {
                    ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                        CEL_OMS_Constants.PREORDER_CAMPAIGN_UPDATE_ALGO_CONSUMPTION,
                        httpResponse.getBody(),
                        campaignId,
                        null
                    );
                    listPEToCreate.add(processE);
                    Nebula.Logger.error('ALGO: Update Consumption ERROR ' + httpResponse.getStatusCode());
                }
            } catch (Exception e) {
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PREORDER_CAMPAIGN_UPDATE_ALGO_CONSUMPTION,
                    'Apex Exception : ' + e.getMessage(),
                    e.getStackTraceString(),
                    campaignId,
                    null
                );
                listPEToCreate.add(processE);
                CEL_OMS_Utils.logError('CALLOUT_ALGO:CEL_SRV014_PreOrder_Helper : Update Consumption', e);
            }
        }

        // DML Update PE
        if (!listPEsToUpdate.isEmpty()) {
            update listPEsToUpdate;
        }
        // DML Create PE
        if (!listPEToCreate.isEmpty()) {
            insert listPEToCreate;
        }

        Nebula.Logger.info('Finished batch update for all PreOrderCampaigns.');
        Nebula.Logger.saveLog();
    }

    public static HttpResponse updateConsumption(cel_pre_order_campaign__c campaign) {
        String jsonBody = '{}';
        String quotaId = campaign.cel_product__r.cel_id_sku__c;
        Decimal groupId = campaign.cel_algo_quota_id__c;
        Decimal consumption = campaign.cel_quantity_consumption__c;

        String endpoint = String.format(param.CEL_Endpoint__c, new List<Object>{ groupId, quotaId, consumption });

        Nebula.Logger.info('Calling ALGO Endpoint: ' + endpoint);
        Nebula.Logger.info('Details - Quota ID: ' + quotaId + ', Group ID: ' + groupId + ', Consumption: ' + consumption);

        return CEL_HTTP_Utils.calloutPut(endpoint, null, jsonBody, (Integer) param.CEL_TimeOut__c, param.CEL_is_Save_Log_Mode__c);
    }

    /**
     * @description
     * @author Ahmed JOUINI | 14-02-2025
     * @param List<cel_tracking_line__c> newList
     **/
     public static  void linkTrackingListToPreOrdrCampaign(List<cel_tracking_line__c> newList) {
        // Variables locales
        Set<String> skus = new Set<String>();
        Set<String> storeCodes = new Set<String>();
    
        for (cel_tracking_line__c tracking : newList) {
            if (tracking.cel_sku__c != null && tracking.cel_store_code__c != null && tracking.cel_channel__c == 'SPO') {
                skus.add(tracking.cel_sku__c);
                storeCodes.add(tracking.cel_store_code__c);
            }
        }
    
        Map<String, Account> storeCodeToAccountId = getStoreFromStoreCode(storeCodes);
    
        Map<String, cel_pre_order_campaign__c> skuToCampaign = getCampaignFromSKU(skus);
    
        List<cel_tracking_line__c> updaTestrackingsLines = new List<cel_tracking_line__c>();
    
        for (cel_tracking_line__c tracking : newList) {
            if (tracking.cel_channel__c == 'SPO') {
                Account store = storeCodeToAccountId.get(tracking.cel_store_code__c);    
                if (store != null && store.cel_hierarchy_region__c != null) {
                    String key = String.join(new List<String>{tracking.cel_sku__c, store.cel_hierarchy_region__c.toLowerCase()}, '_');
                    cel_pre_order_campaign__c campaign = skuToCampaign.get(key);
    
                    if (campaign != null) {
                        tracking.cel_pre_order_campaign__c = campaign.Id;
                    }
                }
            }
        }
    }

    /**
     * @description : Method to create a Process Exception if the Tracking Line is not linked to a Pre-Order Campaign
     * @author Ahmed JOUINI | 07-04-2025
     * @param List<cel_tracking_line__c> newList
     **/
    public static void checkPreOrderCampaign(List<cel_tracking_line__c> newList) {
        List<ProcessException> listPEs = new List<ProcessException>();
        for (cel_tracking_line__c tracking : newList) {
            if (tracking.cel_channel__c == 'SPO' && tracking.cel_pre_order_campaign__c == null) {
                listPEs.add(CEL_OMS_Utils.createProcessExceptionFromType(CEL_OMS_Constants.PREORDER_CAMPAIGN_LINK_TRACKINGLINE, tracking.Id, null));
            }
        }

        if (!listPEs.isEmpty()) {
            insert listPEs;
        }
    }

    /**
    * @description 
    * @author Ahmed JOUINI | 14-02-2025 
    * @param Set<String> storeCodes 
    * @return Map<String, Account> 
    **/
    public static Map<String, Account> getStoreFromStoreCode(Set<String> storeCodes) {
        Map<String, Account> storeCodeToAccount = new Map<String, Account>();
    
        if (!storeCodes.isEmpty()) {
            List<Account> accounts = [
                SELECT Id, cel_store_code_Y2__c, cel_hierarchy_region__c
                FROM Account
                WHERE cel_store_code_Y2__c IN :storeCodes
            ];
            for (Account acc : accounts) {
                storeCodeToAccount.put(acc.cel_store_code_Y2__c, acc);
            }
        }
    
        return storeCodeToAccount;
    }
    

    /**
    * @description 
    * @author Ahmed JOUINI | 14-02-2025 
    * @param Set<String> skus 
    * @return Map<String, cel_pre_order_campaign__c> 
    **/
    public static Map<String, cel_pre_order_campaign__c> getCampaignFromSKU(Set<String> skus) {
        Map<String, cel_pre_order_campaign__c> skuToCampaign = new Map<String, cel_pre_order_campaign__c>();
    
        if (!skus.isEmpty()) {
            List<cel_pre_order_campaign__c> campaigns = [
                SELECT Id, cel_product__r.cel_id_sku__c, cel_region__c, cel_status__c, cel_algo_initialization_status__c
                FROM cel_pre_order_campaign__c
                WHERE cel_product__r.cel_id_sku__c IN :skus AND cel_status__c != 'ClOSED' AND cel_algo_initialization_status__c != 'COMPLETED'
            ];
            for (cel_pre_order_campaign__c campaign : campaigns) {
                if (campaign.cel_product__r != null && campaign.cel_product__r.cel_id_sku__c != null && campaign.cel_region__c != null) {
                    String key = String.join(new List<String>{campaign.cel_product__r.cel_id_sku__c, campaign.cel_region__c.toLowerCase()}, '_');
                    skuToCampaign.put(key, campaign);
                }
            }
        }
    
        return skuToCampaign;
    }
    /**
    * @description 
    * @author Ahmed JOUINI | 05-03-2025 
    * @param Id preOrderId 
    **/
    @future
    public static void updateTrackingLines(Id preOrderId) {
        try {
            Nebula.Logger.setScenario('TRACKING_LINE_UPDATE_QUANTITY: updateTrackingLines - PreOrderCampaign: ' + preOrderId);
            Nebula.Logger.info('TRACKING_LINE_UPDATE_QUANTITY: Start updating tracking lines for Pre-Order Campaign: ' + preOrderId);
    
            List<cel_tracking_line__c> trackingLines = [
                SELECT Id, Name, cel_sku__c, cel_quantity__c, 
                       cel_pre_order_campaign__r.cel_quantity_consumption__c, 
                       cel_pre_order_campaign__r.cel_pre_order_quantity__c 
                FROM cel_tracking_line__c
                WHERE
                    cel_channel__c = :CEL_OMS_Constants.TRACKING_LIGNE_SEAMLESS_PRE_ORDER
                    AND cel_pre_order_campaign__c = :preOrderId
                    AND (cel_tracking_status__c = :CEL_OMS_Constants.TRACKING_LINE_STATUS_ALERT
                    OR cel_tracking_status__c = :CEL_OMS_Constants.TRACKING_LINE_STATUS_ACTIVE)
            ];
    
            if (trackingLines.isEmpty()) {
                Nebula.Logger.info('TRACKING_LINE_UPDATE_QUANTITY: No tracking lines found for Pre-Order Campaign: ' + preOrderId);
                return;
            }
    
            List<cel_tracking_line__c> trackingLinesToUpdate = new List<cel_tracking_line__c>();
    
            for (cel_tracking_line__c trackingLine : trackingLines) {
                Decimal availableQuantity = trackingLine.cel_pre_order_campaign__r.cel_pre_order_quantity__c - 
                                            trackingLine.cel_pre_order_campaign__r.cel_quantity_consumption__c;
    
                if ((trackingLine.cel_quantity__c == 0 && availableQuantity != 0) || 
                    (availableQuantity == 0 && trackingLine.cel_quantity__c != 0)) {
                    
                    trackingLine.cel_quantity__c = availableQuantity;
                    trackingLinesToUpdate.add(trackingLine);
    
                    Nebula.Logger.debug(
                        'TRACKING_LINE_UPDATE_QUANTITY: Tracking Line to update: Name=' + trackingLine.Name +
                        ', SKU=' + trackingLine.cel_sku__c +
                        ', Previous Quantity=' + trackingLine.cel_quantity__c +
                        ', New Available Quantity=' + availableQuantity
                    );
                }
            }
    
            if (!trackingLinesToUpdate.isEmpty()) {
                update trackingLinesToUpdate;
    
                for (cel_tracking_line__c updatedTrackingLine : trackingLinesToUpdate) {
                    Nebula.Logger.info(
                        'TRACKING_LINE_UPDATE_QUANTITY: Updated tracking line: Name=' +
                            updatedTrackingLine.Name +
                            ', SKU=' +
                            updatedTrackingLine.cel_sku__c +
                            ', Available Quantity=' +
                            updatedTrackingLine.cel_quantity__c
                    );
                }
            } else {
                Nebula.Logger.info('TRACKING_LINE_UPDATE_QUANTITY: No tracking lines needed updating for Pre-Order Campaign: ' + preOrderId);
            }
    
        } catch (DmlException e) {
            CEL_OMS_Utils.logError('TRACKING_LINE_UPDATE_QUANTITY: Error updating tracking lines for Pre-Order Campaign: ' + preOrderId, e);
        } finally {
            Nebula.Logger.info('TRACKING_LINE_UPDATE_QUANTITY: Finish updateTrackingLines for Pre-Order Campaign: ' + preOrderId);
            Nebula.Logger.saveLog();
        }
    }    

}