global with sharing class CEL_BatchCloseEvent implements Database.Batchable<sObject> {
    DateTime nd = datetime.now().addHours(-24);
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, EndDateTime, cel_Activity_Type__c, cel_Activity_Status__c, cel_end_date__c
                FROM Event
                WHERE cel_Activity_Status__c IN ('TODO', 'LATE')
                ORDER BY AccountId
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<Event> scope) {
        List<Event> eventsToUpdate = new List<Event>();
        for (Event aEvent : scope) {
            if (aEvent.EndDateTime != null && (aEvent.EndDateTime < nd && aEvent.cel_Activity_Status__c == 'TODO')) {
                aEvent.cel_Activity_Status__c = 'LATE';
                eventsToUpdate.add(aEvent);
            } else if (aEvent.cel_end_date__c != null && (aEvent.cel_end_date__c < nd && aEvent.cel_Activity_Status__c == 'LATE')) {
                aEvent.cel_Activity_Status__c = 'NOTD';
                aEvent.cel_Activity_Closure_Reason__c = 'CLSA';
                eventsToUpdate.add(aEvent);
            }
        }

        if (eventsToUpdate.size() > 0) {
            update eventsToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
    }
}