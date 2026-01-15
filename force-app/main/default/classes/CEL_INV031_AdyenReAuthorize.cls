/**
 * @description       : Invocable Class Allowing Flow To re-authorization
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 06-10-2025
 * @last modified by  : Foued ELGUENBRI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   06-10-2025   Foued ELGUENBRI   Initial Version
 **/
public with sharing class CEL_INV031_AdyenReAuthorize {
    /**
     * @description     : Invocable Class Allowing Flow To re-authorization
     * @author Foued ELGUENBRI | 06-10-2025
     * @param List<CEL_FlowReAuthorizationInputs> request
     **/
    @InvocableMethod(label='CALLOUT_ADYEN: Re-Authorization  - ASYNC' description='Callout Adyen to re-authorization')
    public static void reAuthorization_Invocable(List<CEL_FlowReAuthorizationInputs> request) {
        Nebula.Logger.setScenario('CEL_INV031_AdyenReAuthorize - reAuthorization_Invocable');
        Nebula.Logger.info(
            'Start re-authorization process for OrderSummaryId : ' +
                request.get(0).orderSummaryId +
                ' and orderPaymentSummaryId : ' +
                request.get(0).orderPaymentSummaryId,
            request.get(0).orderSummaryId
        );
        try {
            CEL_SRV007_AdyenPSP.reAuthorization_Future(request.get(0).orderSummaryId, request.get(0).orderPaymentSummaryId);
        } catch (Exception e) {
            Nebula.Logger.error('Error Message : ' + e.getMessage());
            Nebula.Logger.error('Error StackTrace : ' + e.getStackTraceString());
        }
        Nebula.Logger.saveLog();
    }

    //input details that comes to apex from flow
    public class CEL_FlowReAuthorizationInputs {
        @InvocableVariable
        public String orderSummaryId;

        @InvocableVariable
        public String orderPaymentSummaryId;
    }
}