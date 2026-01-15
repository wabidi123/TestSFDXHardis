/**
 * @File Name          : CEL_INV001_AlgoAllocation.cls
 * @Description        : Invocable Class Allowing Flow To perform Callout for Algo Allocation
 * @Author             : Pape Babacar DIOUF
 * * @Created Date     : 22-08-2022
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 22-08-2022
 * Ver       Date            Author      		    Modification
 * 1.0    22/08/2022   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_INV001_AlgoAllocation {
    @InvocableMethod(label='CALLOUT_ALGO: Allocation and FO Creation  - ASYNC' description='Callout Algo and create Fulfillment Order')
    public static void allocAndCreateFO_Invocable(List<String> OrderSummaryIds) {
        try {
            CEL_SRV001_Algo.allocAndCreateFO_Future(OrderSummaryIds.get(0));
        } catch (Exception e) {
            System.debug('### Exception Message : ' + e.getMessage());
            System.debug('### Exception Trace : ' + e.getStackTraceString());
        }
    }
}