public class CEL_EmailTrackingTriggerHandler extends TriggerHandler {
    private List<cel_email_tracking__c> newList;
    private Map<Id, cel_email_tracking__c> itemMap;
    private Map<Id, cel_email_tracking__c> oldItemMap;
    public static Map<Id, String> mapEmailTrackingDueToFeedbackId = new Map<Id, String>();
    public CEL_EmailTrackingTriggerHandler() {
        this.newList = (List<cel_email_tracking__c>) Trigger.new;
        this.itemMap = (Map<Id, cel_email_tracking__c>) Trigger.newMap;
        this.oldItemMap = (Map<Id, cel_email_tracking__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_EmailTrackingTriggerHandler';
    }

    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        createExternalId();
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        Set<Id> ids = new Set<Id>();
        Set<Id> idsDueRetail = new Set<Id>();
        //Split send email tracking to external Talend API (Case coming from trigger)
        if (System.IsBatch() == false && System.isFuture() == false && !Test.isRunningTest()) {
            for (cel_email_tracking__c emailTracking : newList) {
                if (emailTracking.RecordTypeId == CEL_Constants.EmailAfterSalesID) {
                    ids.add(emailTracking.id);
                }
            }
            if (!ids.isEmpty()) {
                List<Set<Id>> chunks = CEL_AccountTriggerHandler.split(ids);
                for (Set<Id> chunk : chunks) {
                    CEL_AfterSaleEmailRequestHelper.sendEmailTrackExternalAPI(chunk);
                }
            }
        }
    }

    /**
     * Trigger handle on before update
     */
    public override void beforeUpdate() {
        if (System.IsBatch() == false && System.isFuture() == false && !Test.isRunningTest()) {
            for (cel_email_tracking__c emailTracking : newList) {
                if (
                    oldItemMap.get(emailTracking.Id).cel_retry__c == false &&
                    emailTracking.cel_retry__c &&
                    emailTracking.cel_status__c == 'ERROR' &&
                    emailTracking.RecordTypeId == Cel_Constants.EmailTrackingDUERecordType
                ) {
                    mapEmailTrackingDueToFeedbackId.put(emailTracking.Id, emailTracking.cel_feedback_due_id__c);
                    emailTracking.cel_feedback_due_id__c = null;
                }
            }
        }
    }

    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
        Set<Id> ids = new Set<Id>();
        List<cel_email_tracking__c> emailstoclone = new List<cel_email_tracking__c>();
        List<cel_email_tracking__c> emailstoClosed = new List<cel_email_tracking__c>();
        List<cel_email_tracking__c> emailstoCreateIceTask = new List<cel_email_tracking__c>();
        if (System.IsBatch() == false && System.isFuture() == false && !Test.isRunningTest()) {
            for (cel_email_tracking__c emailTracking : newList) {
                if (
                    emailTracking.RecordTypeId == CEL_Constants.EmailTrackingDUERecordType &&
                    oldItemMap.get(emailTracking.Id).cel_status__c == 'NEW' &&
                    emailTracking.cel_status__c == 'IN PROGRESS' &&
                    String.isEmpty(emailTracking.cel_feedback_due_id__c)
                ) {
                    ids.add(emailTracking.id);
                }
                if (oldItemMap.get(emailTracking.Id).cel_retry__c == false && emailTracking.cel_retry__c && emailTracking.cel_status__c == 'ERROR') {
                    emailstoclone.add(emailTracking);
                    emailstoClosed.add(new cel_email_tracking__c(Id = emailTracking.Id, cel_status__c = 'CLOSED'));
                }

                if (emailTracking.RecordTypeId == CEL_Constants.OmsEmailTrackingRecordTypeId && emailTracking.cel_error_type__c == 'ICE') {
                    emailstoCreateIceTask.add(emailTracking);
                }
            }
            Set<Id> orderSummaryIds = CEL_OMS_EmailTracking_Helper.buildOrderSummaryIdSet(emailstoCreateIceTask);
            CEL_OMS_EmailTracking_Helper.createIceTask(orderSummaryIds);

            if (!ids.isEmpty()) {
                List<Set<Id>> chunks = CEL_AccountTriggerHandler.split(ids);
                for (Set<Id> chunk : chunks) {
                    //Call Asynchronous method (coming from trigger)
                    CEL_DUE_Feedback_Helper.generateFeedbackExternalAPI(chunk);
                }
            }
            if (emailstoclone.size() > 0) {
                CEL_EmailTrackingHelper.retrySendingEmailTrack(emailstoclone, mapEmailTrackingDueToFeedbackId);
            }
            if (emailstoClosed.size() > 0) {
                update emailstoClosed;
            }
        }
    }

    private void createExternalId() {
        List<cel_email_tracking__c> dueEmailTracks = new List<cel_email_tracking__c>();
        for (cel_email_tracking__c emailTracking : newList) {
            //Generate external ID from Email CCARE
            if (
                emailTracking.RecordTypeId == CEL_Constants.EmailAfterSalesID &&
                emailTracking.cel_case_id__c != null &&
                !String.isEmpty(emailTracking.cel_template__c) &&
                String.isEmpty(emailTracking.cel_external_id__c)
            ) {
                emailTracking.cel_external_id__c = String.join(
                    new List<String>{ (String) emailTracking.cel_case_id__c, emailTracking.cel_template__c },
                    '_'
                );
                //Generate external ID from DUE Feedback Email
            } else if (emailTracking.RecordTypeId == CEL_Constants.EmailTrackingDUERecordType && !String.isEmpty(emailTracking.cel_template__c)) {
                if (emailTracking.cel_case_id__c != null && emailTracking.cel_template__c == CEL_Constants.TEMPLATE_DUE_AFTER_SALES) {
                    emailTracking.cel_external_id__c = String.join(
                        new List<String>{ (String) emailTracking.cel_case_id__c, emailTracking.cel_template__c },
                        '_'
                    );
                }
                if (
                    emailTracking.cel_transaction_id__c != null &&
                    (emailTracking.cel_template__c == CEL_Constants.TEMPLATE_DUE_RETAIL ||
                    emailTracking.cel_template__c == CEL_Constants.TEMPLATE_DUE_REMOTE_PURCHASE)
                ) {
                    emailTracking.cel_external_id__c = String.join(
                        new List<String>{ (String) emailTracking.cel_transaction_id__c, emailTracking.cel_template__c },
                        '_'
                    );
                }
                if (emailTracking.cel_template__c == CEL_Constants.TEMPLATE_DUE_PROSPECT) {
                    emailTracking.cel_external_id__c = String.join(
                        new List<String>{ (String) emailTracking.cel_account__c, emailTracking.cel_template__c },
                        '_'
                    );
                }
                dueEmailTracks.add(emailTracking);
            }
        }
        //Need to allow second email tracking with same external ID
        if (dueEmailTracks.size() > 0) {
            checkExistingDueEmailTracks(dueEmailTracks);
        }
    }

    public static void checkExistingDueEmailTracks(List<cel_email_tracking__c> dueEmailTracks) {
        Set<String> externalIds = new Set<String>();
        Map<String, cel_email_tracking__c> ExistingEmailTracks = new Map<String, cel_email_tracking__c>();
        //Get new items external Ids (before insert no ID generated)
        for (cel_email_tracking__c anEmailTrack : dueEmailTracks) {
            externalIds.add(anEmailTrack.cel_external_id__c);
        }
        //Get existing email trackings in database through external Ids
        List<cel_email_tracking__c> listEmailTracks = [
            SELECT Id, cel_external_id__c
            FROM cel_email_tracking__c
            WHERE cel_external_id__c IN :externalIds
        ];
        if (listEmailTracks.size() > 0) {
            for (cel_email_tracking__c anEmailTrack : listEmailTracks) {
                ExistingEmailTracks.put(anEmailTrack.cel_external_id__c, anEmailTrack);
            }
            //Append timestamp to the external id for new items who got existing email trackings with same external id
            for (cel_email_tracking__c anEmailTrack : dueEmailTracks) {
                if (ExistingEmailTracks.containsKey(anEmailTrack.cel_external_id__c)) {
                    anEmailTrack.cel_external_id__c = String.join(
                        new List<String>{ (String) anEmailTrack.cel_external_id__c, DateTime.Now().format('yyyyMMddHHmmss') },
                        '_'
                    );
                }
            }
        }
    }
}