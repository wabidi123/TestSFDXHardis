/**
 * @File Name          : CEL_INV007_CegidExportPaymentStatusFO.cls
 * @Description        : Invocable Class Allowing Flow To Update FO Payment Status into Y2
 * @Author             : Pape Babacar DIOUF
 * * @Created Date     : 18-01-2023
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 17-05-2024
 * Ver       Date            Author      		    Modification
 * 1.0    18-01-2023   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_INV007_CegidExportPaymentStatusFO {
    @InvocableMethod(
        label='CALLOUT_TALEND: FO Export Payment Status to Talend Y2  - SYNC'
        description='Callout Talend and Export Payment Status of One Fulfillment Order to Y2'
    )
    public static List<Boolean> CreateFO_Invocable(List<CEL_FlowExportFORequestInputs> foExportParams) {
        //Transaction Id
        String originalTransactionId = Nebula.Logger.getTransactionId();
        CEL_FlowExportFORequestInputs foExportParam = foExportParams.get(0);
        try {
            ID jobID = System.enqueueJob( new CEL_SRV004_PaymentStatusCegidNotif(
                new List<String>{ foExportParam.orderSummaryId },
                new List<String>{ foExportParam.fulfillmentOrderId }
            ) );

            return new List<Boolean>{ true };
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_EXPORT_PAYMENT_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                foExportParam.orderSummaryId,
                foExportParam.fulfillmentOrderId
            );
            insert processE;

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