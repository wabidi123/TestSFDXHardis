/**
 * @description       : Givin order summry, this class will return the rejected fulfillments to cancel (manage reallocation usecase)
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 13-02-2025
 * @last modified by  : Foued ELGUENBRI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   13-02-2025   Foued ELGUENBRI   Initial Version
 **/
public with sharing class CEL_INV027_GetFulfillmentsToCancel {
    @InvocableMethod(
        label='CELINE OMS - Parcial Order Cancellation: Get Rejected Fulfillments to Cancel'
        description='Givin order summry, return the rejected fulfillments to cancel (manage reallocation and split usecase)'
    )
    public static List<List<Id>> getFulfillmentsToCancel(List<CEL_INV027_FlowInputs> requests) {
        Nebula.Logger.setScenario('Parcial Order Cancellation: Get Rejected Fulfillments to Cancel');
        List<List<Id>> result = new List<List<Id>>();
        try {
            for (CEL_INV027_FlowInputs inputs : requests) {
                Nebula.Logger.info('Parcial Order Cancellation: Get Rejected Fulfillments to Cancel for Order Summary' + inputs.OrderSummaryId);
                List<Id> foList = new List<Id>();
                for (FulfillmentOrder fo : [
                    SELECT
                        id,
                        (SELECT id FROM Fulfillment_Orders__r),
                        (SELECT id, OrderItemSummary.Status FROM FulfillmentOrderLineItems)
                    FROM FulfillmentOrder
                    WHERE OrderSummaryId = :inputs.OrderSummaryId AND Status = 'Rejected'
                ]) {
                    if (fo.Fulfillment_Orders__r.size() == 0) {
                        if (!checkFOCancelled(fo)) {
                            foList.add(fo.Id);
                        }
                    }
                }
                result.add(foList);
            }
        } catch (Exception e) {
            Nebula.Logger.error('ERROR CONTEXT: Parcial Order Cancellation Issue');
            Nebula.Logger.error('ERROR MESSAGE: ' + e.getMessage());
            Nebula.Logger.error('ERROR STACKTRACE: ' + e.getStackTraceString());
        } finally {
            Nebula.Logger.info(' Finish CEL_INV027_GetFulfillmentsToCancel');
            Nebula.Logger.saveLog();
        }
        return result;
    }

    public static Boolean checkFOCancelled(FulfillmentOrder fo) {
        for (FulfillmentOrderLineItem fulfillment : fo.FulfillmentOrderLineItems) {
            if (fulfillment.OrderItemSummary.Status == 'CANCELED') {
                return true; 
            }
        }
        return false;
    }

    public class CEL_INV027_FlowInputs {
        @InvocableVariable
        public String OrderSummaryId;
    }
}