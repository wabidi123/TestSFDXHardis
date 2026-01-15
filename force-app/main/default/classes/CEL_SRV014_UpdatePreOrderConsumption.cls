/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 06-01-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   06-01-2025   Ahmed JOUINI   Initial Version
 * 1.1   27-02-2025   Ahmed JOUINI   CELOMS-1785 [PRE ORDER] : Update Seamless PRE order tracking line with quantity
 **/
public with sharing class CEL_SRV014_UpdatePreOrderConsumption implements Queueable {
    private List<cel_pre_order_campaign__c> preOrderCampaignList;

    public CEL_SRV014_UpdatePreOrderConsumption(List<cel_pre_order_campaign__c> campaignIds) {
        this.preOrderCampaignList = campaignIds;
    }
    public void execute(QueueableContext context) {
        Nebula.Logger.setScenario('Update PreOrder Consumption');
        Nebula.Logger.info('Update PreOrder Consumption Queable to update pre-order Size '+preOrderCampaignList.size());
        List<cel_pre_order_campaign__c> campaignsToUpdate = new List<cel_pre_order_campaign__c>();
        for (cel_pre_order_campaign__c campaign : preOrderCampaignList) {
            try {
                String preOrderId = campaign.Id;
                Integer activeOrderItemSummary = CEL_DM012_OrderItemSummary.getNumberActiveOrderItems(preOrderId);
                campaignsToUpdate.add(new cel_pre_order_campaign__c(
                    Id = preOrderId,
                    cel_quantity_consumption__c = activeOrderItemSummary
                ));
            } catch (Exception e) {
                CEL_OMS_Utils.logError('ERROR Queable to update pre-order', e);
            }
        }

        if (!campaignsToUpdate.isEmpty()) {
            try {
                Nebula.Logger.info('Updating ' + campaignsToUpdate.size() + ' pre-order campaigns.');
                update campaignsToUpdate;
            } catch (DmlException e) {
                CEL_OMS_Utils.logError('Failed to update pre-order campaigns', e);
            }
        }

        for (cel_pre_order_campaign__c campaign : preOrderCampaignList) {
            try {
                CEL_SRV014_PreOrder_Helper.updateTrackingLines(campaign.Id);
            } catch (Exception e) {
                CEL_OMS_Utils.logError('Error updating tracking lines for campaign ' + campaign.Id, e);
            }
        }

        Nebula.Logger.info('Finish CEL_SRV014_UpdatePreOrderConsumption');
        Nebula.Logger.saveLog();
    }
}