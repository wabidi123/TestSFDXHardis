/**
 * @description       : 
 * @author            : Quentin Debaudringhien
 * @group             : 
 * @last modified on  : 07-22-2025
 * @last modified by  : Quentin Debaudringhien
**/
public with sharing class CEL_EmailTrackingHelper {
    /**
     * @description : Retry sending email tracking
     * @author Omar CHARI | 31-05-2024
     * @param List<cel_email_tracking__c> emailTrackingList
     * @return void
     **/
    public static void retrySendingEmailTrack(
        List<cel_email_tracking__c> emailTrackingList,
        Map<Id, String> emailTrackingDueFeedbackId
    ) {
        List<cel_email_tracking__c> emailTrackToClone = new List<cel_email_tracking__c>();
        List<cel_document__c> documentsToClone = new List<cel_document__c>();
        Map<Id, List<cel_document__c>> emailTrackingIdToDocumentsMap = new Map<Id, List<cel_document__c>>();

        for (
            cel_document__c doc : [
                SELECT
                    Id,
                    cel_status__c,
                    cel_parent_email_tracking__c,
                    Name,
                    cel_external_id__c,
                    cel_document_type__c,
                    cel_attachement_URL__c,
                    cel_error_description__c
                FROM
                    cel_document__c
                WHERE
                    cel_parent_email_tracking__c IN :emailTrackingList
                    AND cel_status__c = 'GENERATED'
            ]
        ) {
            if (!emailTrackingIdToDocumentsMap.containsKey(doc.cel_parent_email_tracking__c)) {
                emailTrackingIdToDocumentsMap.put(doc.cel_parent_email_tracking__c, new List<cel_document__c>());
            }
            emailTrackingIdToDocumentsMap.get(doc.cel_parent_email_tracking__c).add(doc);
        }

        for (cel_email_tracking__c originalEmailTracking : emailTrackingList) {
            emailTrackToClone.add(cloneEmailTracking(originalEmailTracking, emailTrackingDueFeedbackId));
        }

        if (emailTrackToClone.size() > 0) {
            insert emailTrackToClone;
            for (cel_email_tracking__c clonedEmailTracking : emailTrackToClone) {
                if (emailTrackingIdToDocumentsMap.containsKey(clonedEmailTracking.cel_origin_email_tracking__c)) {
                    for (cel_document__c originalDocument : emailTrackingIdToDocumentsMap.get(clonedEmailTracking.cel_origin_email_tracking__c)) {
                        documentsToClone.add(cloneDocument(originalDocument, clonedEmailTracking.id));
                    }
                }
            }
        }

        if (documentsToClone.size() > 0) {
            insert documentsToClone;
        }

        if (emailTrackToClone.size() > 0) {
            for (cel_email_tracking__c clonedEmailTracking : emailTrackToClone) {
                clonedEmailTracking.cel_status__c = 'READY TO SEND';
            }
            update emailTrackToClone;
        }
    }

    /**
     * @description
     * @author Omar CHARI | 31-05-2024
     * @param cel_email_tracking__c originalEmailTracking
     * @return cel_email_tracking__c
     **/
    public static cel_email_tracking__c cloneEmailTracking(
        cel_email_tracking__c originalEmailTracking,
        Map<Id, String> emailTrackingDueFeedbackId
    ) {
        // Create a copy of the SObject record using clone(preserveId, isDeepClone, preserveReadonlyTimestamps, preserveAutonumber).
        cel_email_tracking__c clonedEmailTracking = originalEmailTracking.clone(false, true, false, false);
        clonedEmailTracking.cel_status__c = 'RETRY';
        clonedEmailTracking.cel_origin_email_tracking__c = originalEmailTracking.Id;
        clonedEmailTracking.cel_error_description__c = '';
        clonedEmailTracking.cel_error_type__c = null;
        clonedEmailTracking.cel_external_id__c = String.join(
            new List<String>{ originalEmailTracking.cel_external_id__c, 'Retry' },
            '_'
        );
        clonedEmailTracking.cel_retry__c = false;

        if (
            clonedEmailTracking.RecordtypeID == Cel_Constants.EmailTrackingDUERecordType
            && emailTrackingDueFeedbackId.containsKey(originalEmailTracking.Id)
        ) {
            clonedEmailTracking.cel_feedback_due_id__c = emailTrackingDueFeedbackId.get(originalEmailTracking.Id);
        }

        return clonedEmailTracking;
    }

    /**
     * @description
     * @author Omar CHARI | 31-05-2024
     * @param cel_document__c originalDocument
     * @param Id clonedEmailTrackingId
     * @return cel_email_tracking__c
     **/
    public static cel_document__c cloneDocument(
        cel_document__c originalDocument,
        Id clonedEmailTrackingId
    ) {
        cel_document__c clonedDocument = originalDocument.clone(false, true, false, false);
        clonedDocument.cel_parent_email_tracking__c = clonedEmailTrackingId; // Link the cloned document to the cloned Email Tracking record
        clonedDocument.cel_external_id__c = String.join(
            new List<String>{ originalDocument.cel_external_id__c, 'Retry' },
            '_'
        );
        return clonedDocument;
    }
}