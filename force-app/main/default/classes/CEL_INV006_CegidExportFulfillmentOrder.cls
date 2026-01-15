/**
 * @description       : Callout Talend and export One Fulfillment Order to Y2
 * @author            :
 * @group             :
 * @last modified on  : 17-05-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 **/
public with sharing class CEL_INV006_CegidExportFulfillmentOrder {
    @InvocableMethod(label='CALLOUT_TALEND: One FO export to Talend Y2  - SYNC' description='Callout Talend and export One Fulfillment Order to Y2')
    public static List<Boolean> CreateFO_Invocable(List<CEL_FlowExportFORequestInputs> foExportParams) {
        //Transaction Id
        String originalTransactionId = Nebula.Logger.getTransactionId();
        CEL_FlowExportFORequestInputs foExportParam = foExportParams.get(0);
        try {
            Nebula.Logger.info('####  Manual Export - foExportParams : ' + foExportParams);
            CEL_SRV002_TALEND exportInterface = new CEL_SRV002_TALEND(
                new List<String>{ foExportParam.orderSummaryId },
                new List<String>{ foExportParam.fulfillmentOrderId }
            );
            exportInterface.execute();

            Nebula.Logger.setParentLogTransactionId(originalTransactionId);
            Nebula.Logger.info('Finishing');
            Nebula.Logger.saveLog();

            return new List<Boolean>{ true };
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                foExportParam.orderSummaryId,
                foExportParam.fulfillmentOrderId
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