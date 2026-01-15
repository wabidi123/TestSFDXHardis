global class CEL_Batch_RetryEmailTrackingCallout implements Database.Batchable<sObject>, Database.AllowsCallouts {
    public CEL_Batch_RetryEmailTrackingCallout() {
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, cel_error_description__c, cel_case_id__c, cel_external_id__c, cel_template__c, cel_status__c, cel_retry_number__c
                FROM cel_email_tracking__c
                WHERE cel_status__c = 'ERROR' AND cel_retry_number__c < 5
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_email_tracking__c> items) {
        CEL_AfterSaleEmailRequestHelper.updateEmailTrackStatus(items);
    }

    global void finish(Database.BatchableContext BC) {
    }
}