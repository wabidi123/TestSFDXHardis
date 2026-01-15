/**
 * @File Name          : CEL_INV010_AdyenReverseAutoriz.cls
 * @Description        : Invocable Class Allowing Flow To reverse an Autorization
 * @Author             : Quentin Debaudringhien
 * * @Created Date     : 05/06/2023
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 05/06/2023
 * Ver       Date            Author      		    Modification
 * 1.0    05/06/2023   Quentin Debaudringhien         Initial Version
 **/
public with sharing class CEL_INV010_AdyenReverseAutoriz {
    @InvocableMethod(label='CALLOUT_ADYEN: Autorization Reversal  - ASYNC' description='Callout Adyen to reverse autorization')
    public static void reverseAutorization_Invocable(List<CEL_FlowReverseAutorizInputs> request) {
        try {
            CEL_SRV007_AdyenPSP.reverseAuthoriz_Future(request.get(0).OrderSummaryId, request.get(0).orderPaymentSummaryId);
        } catch (Exception e) {           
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