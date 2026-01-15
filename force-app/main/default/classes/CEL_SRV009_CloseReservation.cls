/**
 * @File Name          : CEL_SRV009_CloseReservation.cls
 * @Description        : This class allows to close reservation and deleted reservation to Y2 and ALGO
 * @Author             : Quentin Debaudringhien
 * @Group              : Celine SOM
 * @Last Modified By   :
 * @Last Modified On   :
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    08-12-2023      Quentin Debaudringhien           Initial Version
 **/
public class CEL_SRV009_CloseReservation implements Queueable, Database.AllowsCallouts {
    // Attributes
    private String orderSumId;

    // Constructors
    public CEL_SRV009_CloseReservation(String orderSummaryId) {
        orderSumId = orderSummaryId;
    }

    // Execute Method Queable
    public void execute(QueueableContext context) {
        Nebula.Logger.setScenario('Close Reservation');
        List<cel_reservation__c> listReservation = CEL_DM016_Reservation.getByOrderSumAndReservStatus(
            orderSumId,
            new List<String>{ CEL_OMS_Constants.RESERVATION_CANCELLED, CEL_OMS_Constants.RESERVATION_COMPLETED }
        );
        if (listReservation.size() > 0) {
            CEL_SRV008_Reservation_Helper.talendCloseReservation(listReservation);
        } else {
            Nebula.Logger.warn('Nothing to Export for Close Reservation');
        }
        Nebula.Logger.saveLog();
    }
}