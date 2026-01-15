/**
 * @File Name          : CEL_INV014_CreateReservation.cls
 * @Description        : Invocable Class Allowing Flow To perform Callout for Algo Allocation and create reservation
 * @Author             : Ismail MALLEK
 * * @Created Date     : 26-09-2023
 * @Last Modified By   : Ismail MALLEK
 * @Last Modified On   : 26-09-2023
 * Ver       Date            Author      		    Modification
 * 1.0    26-09-2023   Ismail MALLEK          Initial Version
 **/
public with sharing class CEL_INV014_CreateReservation {
    @InvocableMethod(label='CALLOUT_ALGO: Allocation and create reservation  - ASYNC' description='Callout Algo and create Reservation')
    public static void allocAndCreateReservation_Invocable(List<String> OrderSummaryIds) {
        try {
            CEL_SRV001_Algo.allocAndCreateReservation_Future(OrderSummaryIds.get(0));
        } catch (Exception e) {
            Nebula.Logger.error('Create reservation Exception - Message : ' + e.getMessage());
            Nebula.Logger.error('Create reservation Exception - StackTrace : ' + e.getStackTraceString());
        }
    }
}