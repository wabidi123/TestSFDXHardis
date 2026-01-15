global class CEL_Batch_Close_Tracking_Line_GNO implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    Date ecoDate = Date.today().addDays(-95);
    Date retailDate = Date.today().addDays(-90);

    public CEL_Batch_Close_Tracking_Line_GNO() {
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_Close_Tracking_Line_GNO());
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT id, cel_customer_creation_date__c, cel_external_id__c, cel_tracking_status__c, cel_channel__c
                FROM cel_tracking_line__c
                WHERE
                    cel_external_id__c != NULL
                    AND (DAY_ONLY(cel_customer_creation_date__c) = :ecoDate
                    OR DAY_ONLY(cel_customer_creation_date__c) = :retailDate)
                    AND cel_tracking_status__c IN ('ACT', 'ALE')
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_tracking_line__c> items) {
        List<cel_tracking_line__c> listToUpdate = new List<cel_tracking_line__c>();
        for (cel_tracking_line__c aTrackLine : items) {
            Date myDate = aTrackLine.cel_customer_creation_date__c.dateGMT();
            if ((myDate == ecoDate && aTrackLine.cel_channel__c == 'ECO') || (myDate == retailDate && aTrackLine.cel_channel__c != 'ECO')) {
                aTrackLine.cel_tracking_status__c = 'AUT';
                listToUpdate.add(aTrackLine);
            }
        }
        update listToUpdate;
    }

    global void finish(Database.BatchableContext BC) {
    }
}