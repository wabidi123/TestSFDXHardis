global class CEL_scheduledBatchEvent  implements Schedulable  {
  global void execute(SchedulableContext sc) {
      CEL_BatchCloseEvent b = new CEL_BatchCloseEvent(); 
      database.executebatch(b);
   }    
}