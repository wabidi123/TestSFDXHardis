public class CEL_DUE_FeedbackTriggerHandler extends TriggerHandler {
    private List<due__Diduenjoy_Feedback__c> newList;
    private Map<Id, due__Diduenjoy_Feedback__c> oldItemMap;
    static Map<String, cel_due_survey__mdt> surveysID = CEL_CustomMetadataMgr.getDUEMetadataFromSurveyId();

    public CEL_DUE_FeedbackTriggerHandler() {
        this.newList = (List<due__Diduenjoy_Feedback__c>) Trigger.new;
        this.oldItemMap = (Map<Id, due__Diduenjoy_Feedback__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_DUE_FeedbackTriggerHandler';
    }

    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        setTransCaseID(newList);
        setRecordAndSubtypes(newList);
    }

    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
        Set<Id> ids = new Set<Id>();
        for (due__Diduenjoy_Feedback__c aDue : newList) {
            if (aDue.due__Solved__c == true && oldItemMap.get(aDue.Id).due__Solved__c == false) {
                ids.add(aDue.Id);
            }
        }
        if (ids.size() > 0) {
            closeGoodGradeTasks(ids);
        }
    }

    @Future
    public static void closeGoodGradeTasks(Set<Id> ids) {
        List<Task> tasks = [SELECT Id, cel_Activity_Status__c FROM Task WHERE cel_diduenjoy_feedback__c IN :ids AND cel_Activity_Status__c != 'DONE'];
        for (Task aTask : tasks) {
            aTask.cel_Activity_Status__c = 'DONE';
        }
        update tasks;
    }

    public void setTransCaseID(List<due__Diduenjoy_Feedback__c> newList) {
        for (due__Diduenjoy_Feedback__c aDue : newList) {
            if (!String.isEmpty(aDue.due__Custom_1__c)) {
                aDue.cel_transaction_id__c = (Id) aDue.due__Custom_1__c;
            }
            if (!String.isEmpty(aDue.due__Custom_0__c)) {
                aDue.due__Case__c = (Id) aDue.due__Custom_0__c;
            }
            if (!String.isEmpty(aDue.due__Custom_4__c)) {
            aDue.due__Account__c = (Id) aDue.due__Custom_4__c;
            }
        }
    }

    public void setRecordAndSubtypes(List<due__Diduenjoy_Feedback__c> newList) {
        for (due__Diduenjoy_Feedback__c aDue : newList) {
            if (aDue.due__SurveyId__c != null && surveysID.containsKey(aDue.due__SurveyId__c)) {
                cel_due_survey__mdt metaData = surveysID.get(aDue.due__SurveyId__c);
                aDue.cel_sub_type__c = metaData.DeveloperName;
                aDue.RecordTypeId = Schema.SObjectType.due__Diduenjoy_Feedback__c.getRecordTypeInfosByDeveloperName()
                    .get(metaData.cel_record_type__c)
                    .getRecordTypeId();
            }
        }
    }
}