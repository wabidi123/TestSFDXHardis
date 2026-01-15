/**
 * @description       :
 * @author            : Omar CHAARI
 * @group             : CELINE
 * @last modified on  : 06-03-2025
 * @last modified by  : Omar CHAARI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   09-09-2024   Omar CHAARI   CELRCU-3287-3286 : Reassignation TASK : new job + delete main sa calculation
 **/
global with sharing class CEL_BatchCloseReassignmentRecommendation implements Database.Batchable<sObject>, Schedulable {
    public CEL_BatchCloseReassignmentRecommendation() {
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    cel_customer__c,
                    cel_main_sa_final__c,
                    cel_main_sa_reassigned__c,
                    cel_main_sa_recommended__c,
                    cel_reassignation_date__c,
                    CreatedDate
                FROM cel_reassigned_SA__c
                WHERE CreatedDate < LAST_N_DAYS:5 AND cel_main_sa_final__c = NULL
            ]
        );
    }
    global void execute(Database.BatchableContext BC, List<cel_reassigned_SA__c> scope) {
        for (cel_reassigned_SA__c re : scope) {
            re.cel_main_sa_final__c = re.cel_main_sa_recommended__c;
            re.cel_reassignation_date__c = (date) date.today();
        }
        update scope;
    }
    global void finish(Database.BatchableContext BC) {
    }

	global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_BatchCloseReassignmentRecommendation());
    }

    global static void schedule() {
        System.schedule('Batch to close reassignment recommendations', '0 15 3 * * ? *', new CEL_BatchCloseReassignmentRecommendation());
    }
}