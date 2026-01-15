global class CEL_BatchTasksEvolution implements Database.Batchable<sObject>, Database.Stateful, Schedulable{
    
    /**
    * execute
    * @param {SchedulableContext} sc
    */    
    global void execute(SchedulableContext sc)
    {
        CEL_BatchTasksEvolution b = new CEL_BatchTasksEvolution();      
        database.executebatch(b);
    }
    
    /**
    * start: Call when the batch begin
    * @param  {BatchableContext} BC
    * @return Database.QueryLocator
    */
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        Set<String> openStatus = CEL_Constants.taskOpenStatuses;
        return Database.getQueryLocator([SELECT Id, Status, CreatedDate,OwnerId, WhatId,Subject, ActivityDate, WhoId,
                                         cel_Activity_Closure_Reason__c, cel_Activity_Status__c, cel_End_Date__c
                                         From Task 
                                         Where (ActivityDate != null OR cel_End_Date__c != null)
                                         and cel_Activity_Status__c IN ('OPEN', 'TODO', 'LATE')
                                         and cel_Customer_Task_Type__c !='CCR']);
    }
    
    /**
    * execute: Call when the start method retrieve data
    * @param  {BatchableContext} BC
    * @param [{List<Task>}] items
    */
    global void execute(Database.BatchableContext BC, List<Task> items)
    {
        List<Task> tasksToUpdateListLate = new List<Task>();
        List<Task> tasksToUpdateListDue = new List<Task>();
        Date todayDate = Date.today();
        
        if(items != null && !items.isEmpty()){
            Task taskToUpdate;
            for(Task t : items) {
                if(t.ActivityDate != null 
                   && t.ActivityDate < todayDate && t.cel_Activity_Status__c == 'TODO'){
                    taskToUpdate = CEL_TaskMgr.updateTaskToLate(t);
                    tasksToUpdateListLate.add(taskToUpdate);
                }
            }
            
            if(tasksToUpdateListLate != null && !tasksToUpdateListLate.isEmpty()) {
            	update tasksToUpdateListLate; 
        	}
            
            for(Task t : items) {
                if (t.cel_Activity_Status__c == 'LATE' 
                   && t.cel_End_Date__c != null && t.cel_End_Date__c < todayDate) {
                    taskToUpdate = CEL_TaskMgr.updateTaskToOverdue(t);
                    tasksToUpdateListDue.add(taskToUpdate);
                }
            }
            
            if(tasksToUpdateListDue != null && !tasksToUpdateListDue.isEmpty()) {
            	update tasksToUpdateListDue; 
        	}
        }
    }
    
    /**
    * finish: Call at the end of the batch
    */
    global void finish(Database.BatchableContext BC) {
    }

}