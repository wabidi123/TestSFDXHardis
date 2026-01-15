global class SchedulerBatchPerfume implements Schedulable  {
  
    global void execute(SchedulableContext sc) {
      CEL_BatchPerfumeGenerator b = new CEL_BatchPerfumeGenerator(); 
      database.executebatch(b);
    }
}