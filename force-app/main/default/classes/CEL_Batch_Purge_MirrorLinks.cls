/**
 * @File Name          : CEL_Batch_Purge_MirrorLinks.cls
 * @Description        : This Class is used to  purge des mirror link Older than 90 days
 * @Author             : Nouha MEJRI
 * @Group              : SFSC
 * @Last Modified By   : Nouha MEJRI
 * @Last Modified On   : 18-04-2023
 * @Jira               :CELRCU-2591
 */
global class CEL_Batch_Purge_MirrorLinks implements Database.Batchable<sObject>, Schedulable {
    date endDate = date.Today().addDays(-91);

    public CEL_Batch_Purge_MirrorLinks() {
    }

    public CEL_Batch_Purge_MirrorLinks(Date endDateIn) {
        endDate = endDateIn;
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_Purge_MirrorLinks());
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, cel_mirror_link__c, et4ae5__MergeId__c, et4ae5__DateSent__c
                FROM et4ae5__IndividualEmailResult__c
                WHERE cel_mirror_link__c != NULL AND et4ae5__DateSent__c < :endDate
            ]
        );
    }
    public void execute(Database.BatchableContext BC, List<et4ae5__IndividualEmailResult__c> mirrorLinksToDelete) {
        for (et4ae5__IndividualEmailResult__c anIndivEmail : mirrorLinksToDelete) {
            anIndivEmail.cel_mirror_link__c = null;
        }
        if (!mirrorLinksToDelete.isEmpty()) {
            update mirrorLinksToDelete;
        }
    }

    global void finish(Database.BatchableContext BC) {
    }
}