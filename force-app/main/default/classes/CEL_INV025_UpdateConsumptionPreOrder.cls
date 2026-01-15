/**
 * @description       : Invocable method to count Active Order Items and update the consumption field in Pre Order Campaign.
 * @author            : Ahmed JOUINI
 * @last modified on  : 27-03-2025
 *  * @group             :
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   06-01-2025   Ahmed JOUINI   Initial Version
 * ticket: CELMOS-1909 [PRE ORDER] Ensure Consumption Calculation Service is Called for Each Configured SKU
 **/
public class CEL_INV025_UpdateConsumptionPreOrder {
    
    @InvocableMethod(
        label='Count Active Order Items and Update Campaign'
        description='Counts OrderItemSummary records with Active status for a given Campaign and updates the consumption field.'
    )
    public static void countAndUpdate(List<Requests> requestList) {
        if (requestList == null || requestList.isEmpty()) {
            Nebula.Logger.error('CEL_INV025_UpdateConsumptionPreOrder: No request data received.');
            return;
        }

        List<cel_pre_order_campaign__c> inputCollectionPreorder = new List<cel_pre_order_campaign__c>();
        for (Requests request : requestList) {
            if (request.campaignIdParams != null) {
                inputCollectionPreorder.addAll(request.campaignIdParams);
            }
        }

        if (inputCollectionPreorder.isEmpty()) {
            Nebula.Logger.error('CEL_INV025_UpdateConsumptionPreOrder: No valid campaigns provided.');
            return;
        }

        try {
            String logMessage = 'CEL_INV025_UpdateConsumptionPreOrder: Processing campaigns - ' + inputCollectionPreorder;
            Nebula.Logger.setScenario(logMessage);
            Nebula.Logger.info(logMessage);

            // Enqueueing the batch job
            ID jobID = System.enqueueJob(new CEL_SRV014_UpdatePreOrderConsumption(inputCollectionPreorder));
            Nebula.Logger.info('Job enqueued successfully with ID: ' + jobID);
        } catch (Exception e) {
            CEL_OMS_Utils.logError('CEL_INV025_UpdateConsumptionPreOrder: Exception occurred', e);
        } finally {
            Nebula.Logger.info('Finish CEL_INV025_UpdateConsumptionPreOrder');
            Nebula.Logger.saveLog();
        }
    }

    public class Requests {
        @InvocableVariable
        public List<cel_pre_order_campaign__c> campaignIdParams;
    }
}