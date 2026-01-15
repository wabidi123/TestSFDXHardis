/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 14-01-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   08-01-2025   Ahmed JOUINI   Initial Version
 **/
public with sharing class CEL_INV026_UpdateConsumptionAlgo {
    @InvocableMethod(
        label='CALLOUT_ALGO: Update Consumption - SYNC'
        description='Callout ALGO to update the consumption field on PreOrderCampaign based on active OrderItemSummary records'
    )
    public static void updateConsumption(List<CEL_FlowExportConsumptionInputs> requests) {
        try {
            Nebula.Logger.setScenario('CALLOUT_ALGO: CEL_INV026_UpdateConsumptionAlgo :Update Consumption' + requests);
            Nebula.Logger.info('CALLOUT_ALGO: Update Consumption' + requests);
            List<String> campaignIds = new List<String>();
            for (CEL_FlowExportConsumptionInputs request : requests) {
                if (request.preOrderCampaignId != null) {
                    campaignIds.add(request.preOrderCampaignId);
                }
            }
            if (!campaignIds.isEmpty()) {
                CEL_SRV014_PreOrder_Helper.algoUpdateConsumption(campaignIds);
            }
        } catch (Exception e) {
            CEL_OMS_Utils.logError('CALLOUT_ALGO: CEL_INV026_UpdateConsumptionAlgo :Update Consumption', e);
        } finally {
            Nebula.Logger.info('Finish CEL_INV026_UpdateConsumptionAlgo');
            Nebula.Logger.saveLog();
        }
    }

    public class CEL_FlowExportConsumptionInputs {
        @InvocableVariable
        public String preOrderCampaignId;
    }
}