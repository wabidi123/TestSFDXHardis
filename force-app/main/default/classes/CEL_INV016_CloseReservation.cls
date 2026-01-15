/**
 * @File Name          : CEL_INV015_ExportReservation.cls
 * @Description        : Invocable Class Allowing Flow To perform Callout to TALEND for Close reservation
 * @Author             : Quentin Debaudringhien
 * @Created Date       : 08-12-2023
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 24-01-2024
 * Ver       Date            Author      		    Modification
 * 1.0    08-12-2023      Quentin Debaudringhien          Initial Version
 **/
public class CEL_INV016_CloseReservation {
    @InvocableMethod(label='CALLOUT_TALEND: export Close reservation  - ASYNC' description='Callout Talend and close Reservation to Y2 & ALGO')
    public static void exportReservation_Invocable(List<CEL_FlowCloseReservationInputs> closeReservationParams) {
        CEL_FlowCloseReservationInputs closeReservationParam = closeReservationParams[0];
        try {
            if (closeReservationParam.reservationId != null) {
                Nebula.Logger.setScenario('Close Reservation');
                List<cel_reservation__c> reservations = CEL_DM016_Reservation.getByIds(new Set<Id> {closeReservationParam.reservationId});
                CEL_SRV008_Reservation_Helper.talendCloseReservation(reservations);
                Nebula.Logger.saveLog();
            } else {
                if (Limits.getLimitQueueableJobs() > Limits.getQueueableJobs()) {
                    ID jobID = System.enqueueJob(new CEL_SRV009_CloseReservation(closeReservationParam.orderSummaryId));
                }
            }
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_LOG_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                closeReservationParam.reservationId != null ? closeReservationParam.reservationId : closeReservationParam.orderSummaryId,
                closeReservationParam.orderSummaryId
            );
            insert processE;
        }
    }

    //input details that comes to apex from flow
    public class CEL_FlowCloseReservationInputs {
        @InvocableVariable
        public String orderSummaryId;
    
        @InvocableVariable
        public String reservationId;
    }
}