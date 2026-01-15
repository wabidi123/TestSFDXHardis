/**
 * @File Name          : CEL_INV005_CybersourceCapRecovery.cls
 * @Description        : Invocable Class to recover Capture status from cybersource
 * @Author             : Quentin Debaudringhien
 * * @Created Date     : 22-09-2022
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 22-09-2022
 * Ver       Date            Author      		    Modification
 * 1.0    22/09/2022   Quentin Debaudringhien          Initial Version
 **/
public with sharing class CEL_INV012_CybersourceCapRecovery {
    @InvocableMethod(label='CALLOUT_CYBERSOURCE: Capture recovery - ASYNC' description='Callout CyberSource to get transaction info')
    public static List<String> reverseAutorization_Invocable(List<CEL_FlowCaptureRecoveryInput> calloutInfo) {
        //Transaction Id
        String originalTransactionId = Nebula.Logger.getTransactionId();
        List<String> reponseCyber = new List<String>();
        try {
            Nebula.Logger.info('#### Payment Capture recovery - calloutInfo : ' + calloutInfo);
            reponseCyber.add(CEL_SRV003_CyberSourcePSP.transactionDetails(calloutInfo.get(0).fulfillmentOrderId, calloutInfo.get(0).transactionId));

            Nebula.Logger.setParentLogTransactionId(originalTransactionId);
            Nebula.Logger.info('Finishing');
            Nebula.Logger.saveLog();
            return reponseCyber;
        } catch (Exception e) {
            // End
            Nebula.Logger.setParentLogTransactionId(originalTransactionId);
            Nebula.Logger.info('Finishing');
            Nebula.Logger.saveLog();
            return reponseCyber;
        }
    }

    //input details that comes to apex from flow
    public class CEL_FlowCaptureRecoveryInput {
        @InvocableVariable
        public String fulfillmentOrderId;

        @InvocableVariable
        public String transactionId;
    }
}