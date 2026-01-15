public class CEL_VOC_FeedbackTriggerHandler extends TriggerHandler {
    private List<cel_VOC_Feedback__c> newItems;
    private Map<Id, cel_VOC_Feedback__c> oldMap;

    public CEL_VOC_FeedbackTriggerHandler() {
        this.newItems = (List<cel_VOC_Feedback__c>) Trigger.new;
        this.oldMap = (Map<Id, cel_VOC_Feedback__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_VOC_FeedbackTriggerHandler';
    }

    public override void beforeInsert() {
        List<cel_VOC_Feedback__c> listeSales = new List<cel_VOC_Feedback__c>();
        List<cel_VOC_Feedback__c> listeCSC = new List<cel_VOC_Feedback__c>();
        for (cel_VOC_Feedback__c aVOC : newItems) {

            if (aVoc.RecordTypeId == null) {
                aVoc.addError('RecordType is Mandatory');
            }
            //Dispatch cel_VOC_Feedback__c
            if (aVoc.RecordTypeId == CEL_Constants.cscVocRecordType) {
                listeCSC.add(aVOC);
            }
            if (aVoc.RecordTypeId == CEL_Constants.salesVocRecordType) {
                listeSales.add(aVOC);
            }
        }
        if (listeSales.size() > 0) {
            CEL_VOC_Feedback_Helper.salesBeforeInsert(listeSales);
        }
        if (listeCSC.size() > 0) {
            CEL_VOC_Feedback_Helper.cscBeforeInsert(listeCSC);
        }
    }

    public override void afterInsert() {
        List<cel_VOC_Feedback__c> listeSales = new List<cel_VOC_Feedback__c>();
        List<cel_VOC_Feedback__c> listeCSC = new List<cel_VOC_Feedback__c>();
        for (cel_VOC_Feedback__c aVOC : newItems) {

            if (aVoc.RecordTypeId == null) {
                aVoc.addError('Record types is Mandatory');
            }
            //Dispatch cel_VOC_Feedback__c
            if (aVoc.RecordTypeId == CEL_Constants.cscVocRecordType) {
                listeCSC.add(aVOC);
            }
            if (aVoc.RecordTypeId == CEL_Constants.salesVocRecordType) {
                listeSales.add(aVOC);
            }
        }
        if (listeSales.size() > 0) {
            CEL_VOC_Feedback_Helper.salesAfterInsert(listeSales);
        }
        if (listeCSC.size() > 0) {
            CEL_VOC_Feedback_Helper.cscAfterInsert(listeCSC);
        }
    }
}