/**
 * @description       : Callout Talend and export Fulfillment Order to Y2
 * @author            :
 * @group             :
 * @last modified on  : 03-05-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 **/
public with sharing class CEL_INV003_CegidExport {
    @InvocableMethod(label='CALLOUT_TALEND: FO export to Talend Y2  - ASYNC' description='Callout Talend and export Fulfillment Order to Y2')
    public static void CreateFO_Invocable(List<String> OrderSummaryIds) {
        String methodName = 'allocAndCreateFO';
        //Transaction Id
        String originalTransactionId = Nebula.Logger.getTransactionId();
        try {
            if (Limits.getLimitQueueableJobs() > Limits.getQueueableJobs()) {
                Nebula.Logger.info('Export Talend>Cegid: ' + CEL_INV003_CegidExport.class + ' - ' + methodName);
                ID jobID = System.enqueueJob(new CEL_SRV002_TALEND(OrderSummaryIds));
                Nebula.Logger.setParentLogTransactionId(originalTransactionId);
                Nebula.Logger.info('Finishing');
                Nebula.Logger.saveLog();
            }
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                OrderSummaryIds.get(0),
                OrderSummaryIds.get(0)
            );
            insert processE;
        }
    }
}