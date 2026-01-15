global class SchedulerBatchPerfumeRefill implements Schedulable   {
    global void execute(SchedulableContext sc) {
      CEL_BatchPerfumeRefillGenerator b = new CEL_BatchPerfumeRefillGenerator(); 
      database.executebatch(b);
   }    
}