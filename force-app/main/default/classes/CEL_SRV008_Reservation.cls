/**
 * @File Name          : CEL_SRV008_Reservation.cls
 * @Description        : This class allows to export new reservation and deleted reservation to Y2 and ALGO
 * @Author             : Ismail MALLEK
 * @Group              : Celine SOM
 * @Last Modified By   :
 * @Last Modified On   :
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    22-11-2022      Ismail MALLEK            Initial Version
 **/
public with sharing class CEL_SRV008_Reservation implements Queueable, Database.AllowsCallouts {
    // Attributes
    private Id orderSumId;

    // Constructors
    public CEL_SRV008_Reservation(Id ordSumId) {
        orderSumId = ordSumId;
    }

    // Execute Method Queable
    public void execute(QueueableContext context) {
        List<cel_reservation__c> reservations = CEL_DM016_Reservation.getByOrderSumAndReservStatus(
            orderSumId,
            new List<String>{ CEL_OMS_Constants.RESERVATION_CREATED }
        );
        CEL_SRV008_Reservation_Helper.talendExportReservations(reservations);
    }
}