global class SchedulerBatchWelcomePerfume implements Schedulable  {
    global void execute(SchedulableContext sc) {
      CEL_BatchWelcomePerfumeGenerator b = new CEL_BatchWelcomePerfumeGenerator(); 
      database.executebatch(b);
    }
}