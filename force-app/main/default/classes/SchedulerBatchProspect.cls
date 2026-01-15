global class SchedulerBatchProspect implements Schedulable   {
  
    global void execute(SchedulableContext sc) {
      CEL_BatchProspectGenerator b = new CEL_BatchProspectGenerator(); 
      database.executebatch(b);
   }    
}