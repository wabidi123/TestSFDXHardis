/**
 * @File Name          : CEL_INV004_FOSequenceManagement.cls
 * @Description        : Invocable Class Allowing Flow To get FO Sequence
 * @Author             : Pape Babacar DIOUF
 * * @Created Date     : 07-09-2022
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 07-09-2022
 * Ver       Date            Author      		    Modification
 * 1.0    07/09/2022   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_INV004_FOSequenceManagement {
    @InvocableMethod(
        Label='FO Update sequence number'
        Description='Adds a sequence number to the fulfillment order'
        Category='Fulfillment Order Sequence Management'
    )
    public static List<Integer> updateSequenceNumber(List<Id> orderSummaryIds) {
        if (orderSummaryIds == null || orderSummaryIds.size() != 1) {
            throw new IllegalArgumentException('Missing fulfillment orders or invalid size. Parameter should be only a single fulfillment order.');
        }
        Id orderSummaryId = orderSummaryIds[0];

        AggregateResult result = CEL_DM003_FulfillmentOrder.getSequence(orderSummaryId);
        final Integer sequence = Integer.valueOf(result.get('max'));
        return new List<Integer>{ sequence == null ? 1 : sequence + 1 };
    }
}