/**
 * @File Name          : CEL_INV002_AlgoReAllocation.cls
 * @Description        : Invocable Class Allowing Flow To perform Callout for Algo ReAllocation
 * @Author             : Pape Babacar DIOUF
 * * @Created Date     : 22-08-2022
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 22-08-2022
 * Ver       Date            Author      		    Modification
 * 1.0    22/08/2022   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_INV002_AlgoReAllocation {
    @InvocableMethod(label='CALLOUT_ALGO: ReAllocation and FO Creation  - ASYNC' description='Callout Algo ReAlloc and create Fulfillment Order')
    public static void allocAndCreateFO_Invocable(List<CEL_FlowReAllocInputs> request) {
        try {
            CEL_SRV001_Algo.reAllocAndCreateFO_Future(request.get(0).OrderSummaryId, request.get(0).FulfillmentOrderId);
        } catch (Exception e) {
            System.debug('### Exception Message : ' + e.getMessage());
            System.debug('### Exception Trace : ' + e.getStackTraceString());
        }
    }

    //input details that comes to apex from flow
    public class CEL_FlowReAllocInputs {
        @InvocableVariable
        public String OrderSummaryId;

        @InvocableVariable
        public String FulfillmentOrderId;
    }
}