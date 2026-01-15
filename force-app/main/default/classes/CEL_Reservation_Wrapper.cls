public with sharing class CEL_Reservation_Wrapper {
    public cel_reservation__c reservation;
    public List<cel_reservation_line_item__c> reservationLineItems = new List<cel_reservation_line_item__c>();

    public void setReservation(cel_reservation__c aReservation) {
        this.reservation = aReservation;
    }

    public void addReservationLineItem(cel_reservation_line_item__c aReservationLineItem) {
        reservationLineItems.add(aReservationLineItem);
    }

    public void updateReservationAfterInsert(){
        for (cel_reservation_line_item__c reservationLineItem : reservationLineItems) {
            reservationLineItem.cel_reservation__c = reservation.Id;
        }
    }
}