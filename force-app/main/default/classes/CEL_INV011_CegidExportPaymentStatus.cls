/**
 * @description       : Export Payment Status to Talend Y2
 * @author            :
 * @group             :
 * @last modified on  : 20-11-2024
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 **/
public with sharing class CEL_INV011_CegidExportPaymentStatus {
    @InvocableMethod(
        label='CALLOUT_TALEND: Export Payment Status to Talend Y2  - SYNC'
        description='Callout Talend and Export Payment Status of One Fulfillment Order to Y2'
    )
    public static List<Boolean> CreateFO_Invocable(List<CEL_FlowExportFORequestInputs> foExportParams) {
        //Transaction Id
        String originalTransactionId = Nebula.Logger.getTransactionId();
        try {
            Nebula.Logger.info('####  Manual Payment Status Export - foExportParams : ' + foExportParams, foExportParams.get(0).fulfillmentOrderId);
            CEL_SRV004_PaymentStatusCegidNotif exportInterface = new CEL_SRV004_PaymentStatusCegidNotif(
                new List<String>{ foExportParams.get(0).orderSummaryId },
                new List<String>{ foExportParams.get(0).fulfillmentOrderId }
            );
            exportInterface.execute();

            Nebula.Logger.setParentLogTransactionId(originalTransactionId);
            Nebula.Logger.info('Finishing');
            Nebula.Logger.saveLog();

            return new List<Boolean>{ true };
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_EXPORT_PAYMENT_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                foExportParams.get(0).fulfillmentOrderId,
                foExportParams.get(0).orderSummaryId
            );
            insert processE;

            // End
            Nebula.Logger.setParentLogTransactionId(originalTransactionId);
            Nebula.Logger.info('Finishing');
            Nebula.Logger.saveLog();

            return new List<Boolean>{ false };
        }
    }

    //input details that comes to apex from flow
    public class CEL_FlowExportFORequestInputs {
        @InvocableVariable
        public String orderSummaryId;

        @InvocableVariable
        public String fulfillmentOrderId;
    }
}