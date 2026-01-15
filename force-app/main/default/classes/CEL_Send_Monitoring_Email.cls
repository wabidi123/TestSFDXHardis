/**
 * @description       : Send Monitoring Emails
 * @author            : Omar Chaari
 * @group             : CELINE
 * @last modified on  : 01-29-2024
 * @last modified by  : Omar Chaari
 **/

public with sharing class CEL_Send_Monitoring_Email {
    public static String sfdcBaseURL = URL.getOrgDomainURL().toExternalForm();

    public static List<String> dtsFields = new List<String>{
        'Id',
        'cel_transaction_real_date__c',
        'cel_AccountId__r.name',
        'cel_notify_sa__c',
        'cel_sa_to_notify__c',
        'cel_AccountId__r.PersonContactId'
    };
    public static List<String> afterSalesFields = new List<String>{
        'Id',
        'CreatedDate',
        'cel_status__c',
        'cel_case_id__r.CaseNumber',
        'cel_case_id__r.Owner.Name',
        'cel_case_id__r.cel_ccare_client_email__c',
        'cel_account__r.PersonContactId',
        'cel_template__c',
        'cel_error_description__c'
    };
    public static List<String> omsFields = new List<String>{
        'Id',
        'CreatedDate',
        'cel_status__c',
        'cel_fulfillment_order__c',
        'cel_fulfillment_order__r.FulfillmentOrderNumber',
        'cel_order_summary__c',
        'cel_account__r.PersonContactId',
        'cel_template__c',
        'cel_error_description__c'
    };
    public static List<String> dueFields = new List<String>{
        'Id',
        'CreatedDate',
        'cel_feedback_due_id__c',
        'cel_account__r.PersonContactId',
        'cel_template__c',
        'cel_status__c',
        'cel_error_description__c'
    };

    /**
     * @description Send DTS monitoring email
     * @author Omar Chaari | 01-16-2024
     * @param dtsMonitoringMap
     **/
    public static void sendDTSMonitoringEmail(Map<String, List<cel_Transaction__c>> dtsMonitoringMap) {
        Nebula.Logger.setScenario('Sending DTS Monitoring Email');
        EmailTemplate emailTemplate = getEmailTemplate(CEL_Constants.DTS_MONITORING_EMAIL);
        if (emailTemplate != null) {
            emailTemplate.HtmlValue = appendTableRows(
                emailTemplate.HtmlValue,
                '[SA_NOT_CALCULATED_TOKEN]',
                dtsMonitoringMap.get('EMPTY_SA'),
                dtsFields
            );
            emailTemplate.HtmlValue = appendTableRows(emailTemplate.HtmlValue, '[INVALID_SA_TOKEN]', dtsMonitoringMap.get('INVALID_SA'), dtsFields);
            emailTemplate.HtmlValue = appendTableRows(
                emailTemplate.HtmlValue,
                '[SA_TASK_NOT_CREATED_TOKEN]',
                dtsMonitoringMap.get('MISSING_TASK'),
                dtsFields
            );
            CEL_Utils.sendEmail(emailTemplate, CEL_Constants.DTS_MONITORING_EMAIL, emailTemplate.HtmlValue);
        } else {
            Nebula.Logger.error('Error when Sending DTS Monitoring Email!! Missing Email Template: ' + CEL_Constants.DTS_MONITORING_EMAIL);
        }
    }

    /**
     * @description Send Email Tracking monitoring email
     * @author Omar Chaari | 01-29-2024
     * @param emailTrackingMonitoringList
     **/
    public static void sendEmailTrackingMonitoring(List<cel_email_tracking__c> emailTrackingMonitoringList) {
        List<cel_email_tracking__c> afterSalesEmailTracking = new List<cel_email_tracking__c>();
        List<cel_email_tracking__c> omsEmailTracking = new List<cel_email_tracking__c>();
        List<cel_email_tracking__c> dueEmailTracking = new List<cel_email_tracking__c>();

        for (cel_email_tracking__c anEmailTrack : emailTrackingMonitoringList) {
            if (anEmailTrack.RecordTypeId == CEL_Constants.EmailAfterSalesID) {
                afterSalesEmailTracking.add(anEmailTrack);
            } else if (anEmailTrack.RecordTypeId == CEL_Constants.EmailTrackingDUERecordType) {
                dueEmailTracking.add(anEmailTrack);
            } else if (anEmailTrack.RecordTypeId == CEL_Constants.OmsEmailTrackingRecordTypeId) {
                omsEmailTracking.add(anEmailTrack);
            }
        }
        sendEmailTrackingMonitoring(afterSalesEmailTracking, CEL_Constants.AFTERSALES_MONITORING_EMAIL, afterSalesFields);
        sendEmailTrackingMonitoring(omsEmailTracking, CEL_Constants.OMS_MONITORING_EMAIL, omsFields);
        sendEmailTrackingMonitoring(dueEmailTracking, CEL_Constants.DUE_MONITORING_EMAIL, dueFields);
    }

    /**
     * @description
     * @author Omar Chaari | 31-01-2024
     * @param String emailBody
     * @param String blockName
     * @param List<SObject> rootSObjectList
     * @param List<String> fieldList
     * @return String
     **/
    public static String appendTableRows(String emailBody, String blockName, List<SObject> rootSObjectList, List<String> fieldList) {
        String row = '';
        if (rootSObjectList != null && rootSObjectList.size() > 0) {
            for (SObject rootSObject : rootSObjectList) {
                row += '<tr>';
                for (String fieldName : fieldList) {
                    Object fieldValue = getFieldValue(rootSObject, fieldName, 0);
                    if (
                        (fieldName.equals('Id') ||
                        fieldName.equals('cel_order_summary__c') ||
                        fieldName.equals('cel_fulfillment_order__c') ||
                        fieldName.contains('PersonContactId')) && fieldValue != null
                    ) {
                        row +=
                            '<td style="padding: 3px;border: 1px solid #000080; font-size: 11px;text-align: justify;background-color: #f8f8ff; "><b><a style="color: #000080 ; " href =' +
                            sfdcBaseURL +
                            '/' +
                            fieldValue +
                            '>' +
                            fieldValue +
                            '</a></b></td>';
                    } else {
                        if (fieldValue != null) {
                            row +=
                                '<td style="padding: 3px;border: 1px solid #000080;max-width: 120px;"><p style="font-size: 11px;text-align: justify; font-weight:normal;">' +
                                fieldValue +
                                '</p></td>';
                        } else {
                            row += '<td style="padding: 3px;border: 1px solid #000080; max-width:120px;"><p style="font-size: 11px;text-align: center; font-weight:normal;color:gray;">(No data)</p></td>';
                        }
                    }
                }
                row += '</tr>';
            }
        }
        return emailBody = emailBody.replace(blockName, row);
    }

    /**
     * @description Get the email template
     * @author Omar Chaari | 01-29-2024
     * @param emailTemplateType
     **/
    public static EmailTemplate getEmailTemplate(String emailTemplateType) {
        return [
            SELECT Id, Name, DeveloperName, FolderId, FolderName, TemplateType, Encoding, Description, Subject, HtmlValue, Body
            FROM EmailTemplate
            WHERE DeveloperName = :emailTemplateType
        ];
    }

    /**
     * @description
     * @author Omar Chaari | 31-01-2024
     * @param SObject rootObject
     * @param String fieldName
     * @return String
     **/
    private static Object getFieldValue(SObject rootobject, String fieldName, integer index) {
        List<String> levels = fieldName.split('\\.');
        if (rootobject == null || index >= levels.size()) {
            return null;
        }
        if (!rootobject.getSObjectType().getDescribe().fields.getMap().containsKey(levels[index])) {
            return null;
        }
        Object fieldValue = rootobject.get(levels[index]);
        if (fieldValue instanceof SObject && index < levels.size() - 1) {
            return getFieldValue((SObject) fieldValue, fieldName, index + 1);
        }
        return fieldValue != null ? String.valueOf(fieldValue).stripHtmlTags().normalizeSpace() : null;
    }
    /**
     * @description
     * @author Omar Chaari | 31-01-2024
     * @param List<cel_email_tracking__c> emailTracking
     * @param String emailTemplate
     * @param List<String> fieldsName
     **/
    public static void sendEmailTrackingMonitoring(List<cel_email_tracking__c> emailTracking, String emailTemplateType, List<String> fieldsName) {
        if (emailTracking.size() > 0) {
            Nebula.Logger.setScenario('Sending Monitoring Email for :' + emailTemplateType);
            EmailTemplate emailTemplate = getEmailTemplate(emailTemplateType);
            if (emailTemplate != null) {
                emailTemplate.HtmlValue = appendTableRows(emailTemplate.HtmlValue, '[EMAIL_TRACKING_TOKEN]', emailTracking, fieldsName);
                CEL_Utils.sendEmail(emailTemplate, emailTemplateType, emailTemplate.HtmlValue);
            } else {
                Nebula.Logger.error('Error when Sending Monitoring Email!! Missing Email Template:' + emailTemplate);
            }
        }
    }
}