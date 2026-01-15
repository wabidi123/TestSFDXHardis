/**
 * @File Name          : CEL_INV008_ElligibleFOsforManualRealloc.cls
 * @Description        : Checks the field cel_elligible_for_realloc__c for eligible FOs to reallocation.
 * @Author             : Amine KHARMACH
 * @Created Date       : 20-01-2023
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 26-06-2025
 * Ver       Date            Author      		    Modification
 * 1.0    20/01/2023      Amine KHARMACH          Initial Version
 **/
public with sharing class CEL_SRV005_CheckEligibleFOsForRealloc {
    public static void checkEligibleReallocField(List<FulfillmentOrder> listOfFulfilments) {       
        listOfFulfilments = getFoNotAllocated(listOfFulfilments);       
        // Calculating the number of the split shipments from the FO's
        // By getting the maximum number after the dash (-) in the original FO ref field
        Integer NbOfSplits = 0;
        for (FulfillmentOrder ful : listOfFulfilments) {
            Integer indexOfDash = ful.cel_fulfillment_order_external_id__c.indexOf('-');
            Integer splitNb = Integer.valueOf(ful.cel_fulfillment_order_external_id__c.substring(indexOfDash + 1, indexOfDash + 3));

            if (splitNb > NbOfSplits) {
                NbOfSplits = splitNb;
            }
        }

        Set<FulfillmentOrder> fOsWithMaxCounter = new Set<FulfillmentOrder>();
        for (Integer i = 1; i <= NbOfSplits; i++) {
            // Getting FO's by SplitShipment package
            List<FulfillmentOrder> tempFOs = new List<FulfillmentOrder>();
            String z = NbOfSplits < 10 ? '-0' : '-';
            Integer indexOfDash = listOfFulfilments.get(0).cel_fulfillment_order_external_id__c.indexOf('-');
            String oSToFind = listOfFulfilments.get(0).cel_fulfillment_order_external_id__c.substring(0, indexOfDash);
            String toBeContained = oSToFind + z + i;

            // Add all the FO's from the same shipment to a list to loop on
            for (FulfillmentOrder ful : listOfFulfilments) {
                if (ful.cel_fulfillment_order_external_id__c.contains(toBeContained)) {
                    tempFOs.add(ful);
                }
            }

            FulfillmentOrder fOwithmaxCounter;
            // In case there is no FO with rejected status in this split, then skip to i + 1
            if (tempFOs.size() == 0) {
                continue;
            } else if (tempFOs.size() == 1) {
                // If there is only one FO in this Split
                fOwithmaxCounter = tempFOs.get(0);
            } else {
                // Looping on the list of FO's
                // To determine the FO who has the max counter of reallocation by shipment
                Integer maxCounter = 0;

                for (FulfillmentOrder fulf : tempFOs) {
                    if (fulf.cel_retry_counter_allocation__c > maxCounter) {
                        maxCounter = Integer.valueOf(fulf.cel_retry_counter_allocation__c);
                        fOwithmaxCounter = fulf;
                    }
                }
            }

            fOwithmaxCounter.cel_elligible_for_realloc__c = true;
            fOsWithMaxCounter.add(fOwithmaxCounter);
        }

        update new List<FulfillmentOrder>(fOsWithMaxCounter);
    }

    private static List<FulfillmentOrder> getFoNotAllocated(List<FulfillmentOrder> listOfFulfilments) {
        // Getting the OrderSummaryId
        Id idOfTheOrderSummary = listOfFulfilments.get(0).OrderSummaryId;

        // Create map with FO ID / FulfillmentLineItem
        Map<Id, FulfillmentOrderLineItem> fulfillmentOrderItemsMap = new Map<Id, FulfillmentOrderLineItem>();

        // Query to retrieve associated FulfillmentOrderLineItems
        List<FulfillmentOrderLineItem> fulfillmentOrderLineItems = [
            SELECT FulfillmentOrderId, OrderItemSummary.QuantityAvailableToFulfill
            FROM FulfillmentOrderLineItem
            WHERE FulfillmentOrderId IN :listOfFulfilments
        ];

        // Fill the Map with FulfillmentOrderId as key
        for (FulfillmentOrderLineItem lineItem : fulfillmentOrderLineItems) {
            fulfillmentOrderItemsMap.put(lineItem.FulfillmentOrderId, lineItem);
        }

        // CHECK rejected FO is not already reallocated
        Set<String> rejectedFoRefs = new Set<String>();
        for (FulfillmentOrder ful : listOfFulfilments) {
            // Check if FO external id ends with _R followed by a digit (e.g., _R1, _R2, etc.)
            if (Pattern.matches('.*_R\\d+$', ful.cel_fulfillment_order_external_id__c)) {
                // Extract the base FO ref (before _R and digit)
                String baseFoRef = ful.cel_fulfillment_order_external_id__c.replaceAll('_R\\d+$', '');
                rejectedFoRefs.add(baseFoRef);
            }
        }

        // Query for FOs on the same OrderSummary with the same base ref and status 'Exported'
        List<FulfillmentOrder> alreadyReallocatedFOs = [
            SELECT Id, cel_fulfillment_order_external_id__c, Status
            FROM FulfillmentOrder
            WHERE
                OrderSummaryId = :idOfTheOrderSummary
                AND cel_fulfillment_order_external_id__c IN :rejectedFoRefs
                AND StatusCategory != :CEL_OMS_Constants.status_cancelled
        ];

        Set<String> alreadyReallocatedFoRefs = new Set<String>();
        for (FulfillmentOrder fo : alreadyReallocatedFOs) {
            alreadyReallocatedFoRefs.add(fo.cel_fulfillment_order_external_id__c);
        }

        // Remove from listOfFulfilments any rejected FO (_R1, _R2, etc.) that has already been reallocated
        List<Integer> indexesToRemove = new List<Integer>();
        for (Integer i = 0; i < listOfFulfilments.size(); i++) {
            FulfillmentOrder ful = listOfFulfilments[i];

            // Check if the FO is already reallocated
            if (
                Pattern.matches('.*_R\\d+$', ful.cel_fulfillment_order_external_id__c) &&
                alreadyReallocatedFoRefs.contains(ful.cel_fulfillment_order_external_id__c.replaceAll('_R\\d+$', ''))
            ) {
                indexesToRemove.add(i);
                continue;
            }

            // verify quantity available to fulfill
            if (
                !fulfillmentOrderItemsMap.containsKey(ful.Id) || fulfillmentOrderItemsMap.get(ful.Id).OrderItemSummary.QuantityAvailableToFulfill <= 0
            ) {
                indexesToRemove.add(i);
            }
        }

        // Remove from the end to avoid shifting indexes
        for (Integer i = indexesToRemove.size() - 1; i >= 0; i--) {
            listOfFulfilments.remove(indexesToRemove[i]);
        }

        return listOfFulfilments;
    }
}