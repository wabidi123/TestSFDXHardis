public class CEL_DUE_AnswerTriggerHandler extends TriggerHandler {
    private List<due__Diduenjoy_Answer__c> newList;
    private Map<Id, due__Diduenjoy_Answer__c> itemMap;
    public CEL_DUE_AnswerTriggerHandler() {
        this.newList = (List<due__Diduenjoy_Answer__c>) Trigger.new;
        this.itemMap = (Map<Id, due__Diduenjoy_Answer__c>) Trigger.newMap;
    }

    public override String getHandlerName() {
        return 'CEL_DUE_AnswerTriggerHandler';
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        Set<Id> idsFeedbacks = new Set<Id>();
        for (due__Diduenjoy_Answer__c anAnswer : newList) {
            if (
                anAnswer.due__Step__c == 0 &&
                anAnswer.due__Position__c == 0 &&
                (anAnswer.due__Score__c <= 6 || anAnswer.due__Score__c >= 9)
            ) {
                idsFeedbacks.add(anAnswer.due__Diduenjoy_Feedback__c);
            }
        }
        if (idsFeedbacks.size() > 0) {
            CEL_DUE_Answer_Helper.getRelatedFeedbacks(idsFeedbacks);
        }
    }
}