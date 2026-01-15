public with sharing class CEL_INV020_ExportReservation {
    @InvocableMethod(label='CALLOUT_TALEND: Export Reservation reservation - SYNC' description='Callout Talend and Export Reservation to Y2 & ALGO')
    public static void exportReservation_Invocable(List<CEL_FlowExportReservationInputs> exportReservationParams) {
        try {
            cel_reservation__c reservation = CEL_DM016_Reservation.getById(exportReservationParams[0].reservationId);
            CEL_SRV008_Reservation_Helper.talendExportReservations(new List<cel_reservation__c>{reservation});
        } catch (Exception e) {
            Nebula.Logger.error('Export reservation Exception - Message : ' + e.getMessage());
            Nebula.Logger.error('Export reservation Exception - StackTrace : ' + e.getStackTraceString());
        }
        Nebula.Logger.saveLog();
    }

    //input details that comes to apex from flow
    public class CEL_FlowExportReservationInputs {
        @InvocableVariable
        public String reservationId;
    }
}