global class CEL_scheduledBatchVOC implements Schedulable {
  global void execute(SchedulableContext sc) {
      CEL_BatchGoogGradeGenerator b = new CEL_BatchGoogGradeGenerator(); 
      database.executebatch(b);
   }    
}