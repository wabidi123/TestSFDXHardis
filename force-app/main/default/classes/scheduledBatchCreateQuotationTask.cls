global class scheduledBatchCreateQuotationTask  implements Schedulable  {
  global void execute(SchedulableContext sc) {
      CEL_Batch_ASQ_CreateQuotationTask b = new CEL_Batch_ASQ_CreateQuotationTask(); 
      database.executebatch(b);
   }    
}