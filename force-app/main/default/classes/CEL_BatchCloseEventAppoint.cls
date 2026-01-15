global with sharing class CEL_BatchCloseEventAppoint implements Database.Batchable<sObject>, Schedulable {
    DateTime nd = datetime.now().addHours(-24);
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, cel_Activity_Status__c, cel_appointment_turnover__c
                FROM Event
                WHERE cel_Activity_Status__c IN ('TODO', 'LATE') AND cel_appointment_turnover__c > 0
                ORDER BY AccountId
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<Event> scope) {
        List<Event> eventsToUpdate = new List<Event>();
        for (Event aEvent : scope) {
            aEvent.cel_Activity_Status__c = 'DONE';
            eventsToUpdate.add(aEvent);
        }

        if (eventsToUpdate.size() > 0) {
            update eventsToUpdate;
        }
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_BatchCloseEventAppoint());
    }

    global static void schedule() {
        System.schedule('Batch to close events ', '0 50 23 * * ?', new CEL_BatchCloseEventAppoint());
    }

    global void finish(Database.BatchableContext BC) {
    }
}