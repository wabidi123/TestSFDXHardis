public class CEL_DocumentTriggerHandler extends TriggerHandler {
    private List<cel_document__c> newList;

    public CEL_DocumentTriggerHandler() {
        this.newList = (List<cel_document__c>) Trigger.new;
    }

    public override String getHandlerName() {
        return 'CEL_DocumentTriggerHandler';
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
    }
    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
    }
}