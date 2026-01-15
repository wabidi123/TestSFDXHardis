global class SchedulerBatchReservation implements Schedulable   {
  
    global void execute(SchedulableContext sc) {
      CEL_BatchReservationGenerator b = new CEL_BatchReservationGenerator(); 
      database.executebatch(b);
    }

}