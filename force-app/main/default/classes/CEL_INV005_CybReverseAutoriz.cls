/**
 * @File Name          : CEL_INV005_CybReverseAutoriz.cls
 * @Description        : Invocable Class Allowing Flow To reverse an Autorization
 * @Author             : Pape Babacar DIOUF
 * * @Created Date     : 22-09-2022
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 22-09-2022
 * Ver       Date            Author      		    Modification
 * 1.0    22/09/2022   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_INV005_CybReverseAutoriz {
    @InvocableMethod(label='CALLOUT_CYBERSOURCE: Autorization Reversal  - ASYNC' description='Callout CyberSource to reverse autorization')
    public static void reverseAutorization_Invocable(List<CEL_FlowReverseAutorizInputs> request) {
        try {
            CEL_SRV003_CyberSourcePSP.reverseAuthoriz_Future(request.get(0).OrderSummaryId, request.get(0).orderPaymentSummaryId);
        } catch (Exception e) {
            System.debug('### Exception Message : ' + e.getMessage());
            System.debug('### Exception Trace : ' + e.getStackTraceString());
            //createProcessException('Apex Exception : ' + e.getMessage(), e.getStackTraceString(), OrderSummaryIds.get(0), OrderSummaryIds.get(0));
        }
    }

    //input details that comes to apex from flow
    public class CEL_FlowReverseAutorizInputs {
        @InvocableVariable
        public String OrderSummaryId;

        @InvocableVariable
        public String orderPaymentSummaryId;
    }
}