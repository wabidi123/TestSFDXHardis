/**
 * @File Name          : CEL_OMS_Utils.apxc
 * @Description        :
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 07-10-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-10-2022   Quentin Debaudringhien         Initial Version
 * 11-09-2024   Ahmed Jouini   CELOMS-1365 :[METADATA] Manage metadata template assignation to send the SOM emails to the right email
 * 28-08-2025   Ahmed Jouini   CELOMS-2116-2117-2097-2162 :[PE] : Translation of process exception

 **/
public with sharing class CEL_OMS_Utils {
    /**
     * getMapCountryCodesTransco3to2: return the Map<String, String> of a coutry code iso 3 and 2 codes
     * @return Map<String, String>
     */

    private static final Group queueIdOMS = [SELECT Id FROM Group WHERE DeveloperName = :CEL_OMS_Constants.queue_SOM_support];
    private static final Map<String, Id> queueFromCountryCode = getMapCountryCodesQueues();
    private static List<CEL_OMS_transactional_email__mdt> metaList = getOMSTransactionalEmailMeta();
    static Map<id, user> mapUsers;

    /**
     * @description getMapCountryCodesQueues get queue id from country code
     * @return   return Map<Country_Code,Queue_Id>
     */
    public static Map<String, Id> getMapCountryCodesQueues() {
        //GET MAP<Country_Code,Queue_Name>
        Map<String, String> mapCountryCodesQueues = new Map<String, String>();
        for (CEL_OMS_CountrySettings__mdt codeQueue : [SELECT Id, DeveloperName, cel_queue__c FROM CEL_OMS_CountrySettings__mdt]) {
            if (!mapCountryCodesQueues.containsKey(codeQueue.DeveloperName)) {
                mapCountryCodesQueues.put(codeQueue.DeveloperName, codeQueue.cel_queue__c);
            }
        }
        //GET MAP<Queue_Name,Queue_Id>
        Map<String, Id> mapQeueuQeueuId = new Map<String, String>();
        for (Group queueGrp : [SELECT Id, DeveloperName FROM Group]) {
            if (mapCountryCodesQueues.values().contains(queueGrp.DeveloperName) && !mapQeueuQeueuId.containsKey(queueGrp.DeveloperName)) {
                mapQeueuQeueuId.put(queueGrp.DeveloperName, queueGrp.id);
            }
        }

        //GET Final MAP<Country_Code,Queue_Id>
        Map<String, Id> mapCountryCodesQueuesIds = new Map<String, String>();
        for (String queueCountry : mapCountryCodesQueues.keySet()) {
            String queueName = mapCountryCodesQueues.get(queueCountry);
            if (
                String.isNotBlank(queueName) &&
                mapQeueuQeueuId.containsKey(queueName) &&
                !mapCountryCodesQueuesIds.containsKey(mapQeueuQeueuId.get(queueName))
            ) {
                mapCountryCodesQueuesIds.put(queueCountry, mapQeueuQeueuId.get(queueName));
            }
        }

        return mapCountryCodesQueuesIds;
    }

    public static Map<String, String> getMapCountryCarrierName() {
        Map<String, String> mapCountryCarrierName = new Map<String, String>();
        for (CEL_OMS_CountrySettings__mdt countryMeta : [SELECT Id, DeveloperName, cel_carrier_name__c FROM CEL_OMS_CountrySettings__mdt]) {
            if (!mapCountryCarrierName.containsKey(countryMeta.DeveloperName)) {
                mapCountryCarrierName.put(countryMeta.DeveloperName, countryMeta.cel_carrier_name__c);
            }
        }
        return mapCountryCarrierName;
    }

    public static Map<String, String> getMapCountryCodesTransco3to2() {
        Map<String, String> mapCountryCodes = new Map<String, String>();
        for (cel_transcodification__c tranco : [
            SELECT ID, cel_transcodification_code__c, cel_transcodification_label1__c, RecordType.name
            FROM cel_transcodification__c
            WHERE RecordType.Name = 'Country'
        ]) {
            if (!mapCountryCodes.containsKey(tranco.cel_transcodification_code__c)) {
                mapCountryCodes.put(tranco.cel_transcodification_code__c, tranco.cel_transcodification_label1__c);
            }
        }
        return mapCountryCodes;
    }

    /**
     * getCountryTransco3To2: return the 2 chars format of a country code from a 3 chars format country code.
     * @return String
     */
    public static String getCountryTransco3To2(String country) {
        Map<String, String> mapCountryCodes = CEL_OMS_Utils.getMapCountryCodesTransco3to2();
        return mapCountryCodes.get(country);
    }

    public static Map<String, String> getMapSaleschannel() {
        Map<String, String> mapSaleschannel = new Map<String, String>();
        for (CEL_OMS_Saleschannel_info__mdt meta : [
            SELECT label, cel_display_name__c
            FROM CEL_OMS_Saleschannel_info__mdt
        ]) {
            if (!mapSaleschannel.containsKey(meta.label)) {
                mapSaleschannel.put(meta.label, meta.cel_display_name__c);
            }
        }
        return mapSaleschannel;
    }
    public static Map<String, String> getMapChannelAllocation() {
        Map<String, String> mapChannel = new Map<String, String>();
        for (CEL_OMS_Saleschannel_info__mdt meta : [
            SELECT label, cel_channel_allocation__c
            FROM CEL_OMS_Saleschannel_info__mdt
        ]) {
            if (!mapChannel.containsKey(meta.label)) {
                mapChannel.put(meta.label, meta.cel_channel_allocation__c);
            }
        }
        return mapChannel;
    }

    public static Map<String, String> getMapDeliveryType() {
        Map<String, String> mapDeliveryType = new Map<String, String>();
        for (CEL_OMS_Delivery_Type__mdt meta : [
            SELECT label, DeveloperName
            FROM CEL_OMS_Delivery_Type__mdt
        ]) {
            if (!mapDeliveryType.containsKey(meta.DeveloperName)) {
                mapDeliveryType.put(meta.DeveloperName, meta.label);
            }
        }
        return mapDeliveryType;
    }

    public static ProcessException createProcessExceptionFromType(String type, String description, String attachedToId, String orderSummaryId) {
        return createProcessExceptionFromType(type, null, description, attachedToId, orderSummaryId);
    }

    public static ProcessException createProcessExceptionFromType(
        String type,
        String message,
        String description,
        String attachedToId,
        String orderSummaryId
    ) {
        ProcessException pe = createProcessExceptionFromType(type, attachedToId, orderSummaryId);
        pe.cel_local_message__c = truncateFieldValue(Schema.ProcessException.cel_local_message__c, concatInfos(pe.cel_local_message__c, message));
        pe.cel_local_description__c = truncateFieldValue(
            Schema.ProcessException.cel_local_description__c,
            concatInfos(pe.cel_local_description__c, description)
        );
        pe.Message = truncateFieldValue(Schema.ProcessException.Message, concatInfos(pe.Message, message));
        pe.Description = truncateFieldValue(Schema.ProcessException.Description, concatInfos(pe.Description, description));
        return pe;
    }

    public static ProcessException createProcessExceptionFromType(String type, String attachedToId, String orderSummaryId) {
        CEL_OMS_ProcessException_information__mdt peMetadata = CEL_OMS_Utils.getProcessExceptionMetadata(type);
        ProcessException pe = createProcessExceptionWithReturn(
            peMetadata.cel_message__c,
            peMetadata.cel_category__c,
            peMetadata.cel_severity__c,
            peMetadata.cel_priority__c,
            peMetadata.cel_description__c,
            attachedToId,
            orderSummaryId,
            peMetadata.cel_reference__c
        );
        pe.cel_type__c = type;
        pe.cel_action__c = peMetadata.cel_action__c;

        ProcessException p = assignQueue(pe);
        // Case 1 : owner SOM_SUPPORT
        if (p.OwnerId == queueIdOMS.Id) {
            setLocalFieldsByCountry(p, peMetadata, 'ENG');
            return p;
        }

        // Case 2 : Order Summary Exist : Get  Country Code
        if (String.isNotBlank(orderSummaryId)) {
            OrderSummary os = CEL_DM001_OrderSummary.getById(orderSummaryId);
            setLocalFieldsByCountry(p, peMetadata, os.cel_country_code__c);
            return p;
        }

        // Cas 3 : Get Spoken Language Via AttachedTo
        String spokenLang = getSpokenLanguageFromAttachedToId(attachedToId);
        if (String.isNotBlank(spokenLang)) {
            setLocalFieldsByCountry(p, peMetadata, spokenLang);
        }

        return p;
    }

    public static String concatInfos(String metaInfo, String paramInfo) {
        if (!String.isEmpty(paramInfo) && !String.isEmpty(metaInfo)) {
            return String.join(new List<String>{ metaInfo, paramInfo }, ' : ');
        }

        return String.join(new List<String>{ metaInfo, paramInfo }, '');
    }

    public static void createProcessException(
        String message,
        String category,
        String severity,
        String priority,
        String description,
        String attachedToId,
        String orderSummaryId,
        String reference
    ) {
        ProcessException p = new ProcessException(
            Message = truncateFieldValue(Schema.ProcessException.Message, message),
            Category = category,
            Severity = severity,
            Priority = priority,
            Description = truncateFieldValue(Schema.ProcessException.Description, description),
            Status = 'New',
            AttachedToId = attachedToId,
            OrderSummaryId = orderSummaryId,
            ExternalReference = reference
        );
        insert assignQueue(p);
    }

    // Method to be called for severity = 'Medium' and priority = 'Medium'
    public static void createProcessException_MM(
        String message,
        String category,
        String description,
        String attachedToId,
        String orderSummaryId,
        String reference
    ) {
        createProcessException(
            message,
            category,
            CEL_OMS_Constants.processExceptionSeverity_medium,
            CEL_OMS_Constants.processExceptionPriority_medium,
            description,
            attachedToId,
            orderSummaryId,
            reference
        );
    }

    public static ProcessException createProcessExceptionWithReturn(
        String message,
        String category,
        String severity,
        String priority,
        String description,
        String attachedToId,
        String orderSummaryId,
        String reference
    ) {
        ProcessException p = new ProcessException(
            Message = truncateFieldValue(Schema.ProcessException.Message, message),
            Category = category,
            Severity = severity,
            Priority = priority,
            Description = truncateFieldValue(Schema.ProcessException.Description, description),
            Status = 'New',
            AttachedToId = attachedToId,
            OrderSummaryId = orderSummaryId,
            ExternalReference = reference
        );
        return p;
    }

    // Method to be called for severity = 'Medium' and priority = 'Medium'
    public static PaymentGatewayLog createPaymentGatewayLogWithReturn(
        String GatewayAuthCode,
        String OrderPaymentSummaryId,
        String PaymentGatewayId,
        String InteractionType,
        String InteractionStatus,
        String GatewayRefNumber,
        String GatewayMessage,
        String Request,
        String Response
    ) {
        PaymentGatewayLog pgl = new PaymentGatewayLog(
            GatewayAuthCode = GatewayAuthCode,
            OrderPaymentSummaryId = OrderPaymentSummaryId,
            PaymentGatewayId = PaymentGatewayId,
            InteractionType = InteractionType,
            InteractionStatus = InteractionStatus,
            GatewayRefNumber = GatewayRefNumber,
            GatewayMessage = GatewayMessage,
            Request = Request,
            Response = Response
        );

        return pgl;
    }

    public static String getCyberSourceHostWithoutHttps() {
        NamedCredential nC = [SELECT id, DeveloperName, Endpoint FROM NamedCredential WHERE DeveloperName = 'CEL_CyberSourcePSP'];
        return nC.Endpoint.substringAfter('https://');
    }

    public static ProcessException assignQueue(ProcessException pe) {
        if (CEL_OMS_Constants.ListOfBusinessPE.contains(pe.message) && String.isNotBlank(pe.orderSummaryId)) {
            //Get PE order summary country code
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(pe.OrderSummaryId);
            Id queue = queueFromCountryCode.get(orderSum.cel_country_code__c);
            if (queue != null) {
                pe.OwnerId = queue;
            }
        } else {
            pe.OwnerId = queueIdOMS.Id;
        }
        return pe;
    }

    /**
     * @description getSendEmailMetadata get send_email metadata from cel_sendEmail__mdt
     * @return   return cel_sendEmail__mdt
     */
    public static cel_sendEmail__mdt getSendEmailMetadata(String developerName) {
        cel_sendEmail__mdt sendEmailMeta = [
            SELECT Id, cel_CC_Emails__c, cel_Reply_email__c, cel_Sender_Name__c, cel_Template_Name__c, cel_attached_file_name__c
            FROM cel_sendEmail__mdt
            WHERE DeveloperName = :developerName
            LIMIT 1
        ];
        return sendEmailMeta;
    }

    /**
     * @description  get a set of template names from cel_oms_email_template_assignation__mdt
     * @return   Set<String> containing matching template names
     */
    public static Set<String> getTemplateAssignation(String templateName, String type, String area) {
        string typeForQuery = '%' + type + '%';
        Set<String> templateAssignationSet = new Set<String>();
        List<cel_oms_email_template_assignation__mdt> templateAssignationList;
        if (!Test.isRunningTest()) {
            templateAssignationList = [
                SELECT Id, cel_email__c, cel_email_template__c, cel_area__c, cel_email_type__c
                FROM cel_oms_email_template_assignation__mdt
                WHERE cel_email_type__c LIKE :typeForQuery
            ];
        } else {
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'META_OMS_EMAIL_TEMPLATE_ASSIGNATION' LIMIT 1];
            String body = sr.Body.toString();
            templateAssignationList = (List<cel_oms_email_template_assignation__mdt>) JSON.deserialize(
                body,
                List<cel_oms_email_template_assignation__mdt>.class
            );
        }

        for (cel_oms_email_template_assignation__mdt template : templateAssignationList) {
            if (
                template.cel_email_template__c != null &&
                template.cel_area__c == area &&
                template.cel_email_template__c.contains(templateName) &&
                template.cel_email_type__c.contains(type)
            ) {
                templateAssignationSet.add(template.cel_email__c);
            }
        }
        return templateAssignationSet;
    }

    /**
     * @description getSoapPaymentMetadata get SoapPaymentMetadata metadata from cel_payment_configuration_soap__mdt
     * @return   return cel_payment_configuration_soap__mdt
     */
    public static cel_payment_configuration_soap__mdt getSoapPaymentMetadata(String developerName) {
        cel_payment_configuration_soap__mdt sendSoapMeta = [
            SELECT Id, label, cel_merchant_id__c, cel_soap_key_id__c, cel_soap_shared_key__c
            FROM cel_payment_configuration_soap__mdt
            WHERE DeveloperName = :developerName
            LIMIT 1
        ];
        return sendSoapMeta;
    }

    /**
     * @description getProcessExceptionMetadata get ProcessExceptionMetadata metadata from CEL_OMS_ProcessException_information__mdt
     * @return   return CEL_OMS_ProcessException_information__mdt
     */
    public static CEL_OMS_ProcessException_information__mdt getProcessExceptionMetadata(String APIName) {
        CEL_OMS_ProcessException_information__mdt PEMeta = [
            SELECT
                Id,
                cel_API_Name__c,
                cel_category__c,
                cel_description__c,
                cel_description_jp__c,
                cel_description_kr__c,
                cel_message__c,
                cel_message_jp__c,
                cel_message_kr__c,
                cel_action__c,
                cel_action_jp__c,
                cel_action_kr__c,
                cel_priority__c,
                cel_severity__c,
                cel_ProcessException_Type__c,
                cel_reference__c
            FROM CEL_OMS_ProcessException_information__mdt
            WHERE cel_API_Name__c = :APIName
            LIMIT 1
        ];
        return PEMeta;
    }

    /**
     * @description  sendEmail send an Email
     * @author Ismail MAALEK | 13-09-2023
     * @param List<string> toAddress
     * @param List<string> ccAddress
     * @param String replyAddress
     * @param String senderName
     * @param String subject
     * @param String plainTextBody
     * @param String htmlBody
     * @param String templateName
     * @param String whatId
     **/
    public static void sendEmail(
        List<string> toAddress,
        List<string> ccAddress,
        String replyAddress,
        String senderName,
        String subject,
        String plainTextBody,
        String htmlBody,
        String templateName,
        String whatId
    ) {
        sendEmail(toAddress, ccAddress, replyAddress, senderName, subject, plainTextBody, htmlBody, templateName, whatId, null);
    }
    /**
     * @description sendEmail send an Email with attachements
     */
    public static void sendEmail(
        List<string> toAddress,
        List<string> ccAddress,
        String replyAddress,
        String senderName,
        String subject,
        String plainTextBody,
        String htmlBody,
        String templateName,
        String whatId,
        List<Messaging.EmailFileAttachment> attachments
    ) {
        Nebula.Logger.info('Sending Email [' + templateName + '] to: ' + toAddress);
        Nebula.Logger.info('Sending Email [' + templateName + '] cc: ' + ccAddress);
        // Create a SingleEmailMessage instance
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        String emailRef = getEmailReference(templateName, whatId);

        // Set other email properties
        email.setToAddresses(toAddress); //storeEmail
        email.setCcAddresses(ccAddress);
        email.setReplyTo(replyAddress);
        email.setSenderDisplayName(senderName);
        email.setSubject(subject);
        email.setPlainTextBody(plainTextBody);
        email.setSaveAsActivity(true);
        email.setWhatId(whatId);
        email.setReferences(emailRef);
        if (attachments != null && !attachments.isEmpty()) {
            email.setFileAttachments(attachments);
        }
        if (!String.isEmpty(htmlBody)) {
            email.setHtmlBody(htmlBody);
        }
        setOrgWideAddress(email);
        // Send the email
        Messaging.SendEmailResult[] sendResults;
        if (!Test.isRunningTest()) {
            sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
        } else {
            sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email }, false);
        }
        setTemplate(email, emailRef, templateName);

        // Check the results
        if (sendResults[0].isSuccess()) {
            Nebula.Logger.info('Email sent successfully');
        } else {
            Nebula.Logger.error('Email sending failed. Errors: ' + sendResults[0].getErrors());
        }
    }

    /**
     * @description  getEmailReference generate a unique reference for email tracking
     * @author Foued ELGUENBRI | 11-12-2025
     * @param String templateName
     * @param String whatId
     * @return String
     **/
    public static String getEmailReference(String templateName, String whatId) {
        if (String.isBlank(templateName) || String.isBlank(whatId)) {
            return null;
        }
        return String.join(new List<String>{ whatId, templateName, String.valueOf(System.now().getTime()), '@sfdc.net' }, '-');
    }

    /**
     * @description  setTemplate update the EmailMessage record with the template name used
     * @author Foued ELGUENBRI | 11-12-2025
     * @param Messaging.SingleEmailMessage email
     * @param String emailRef
     * @param String templateName
     **/
    public static void setTemplate(Messaging.SingleEmailMessage email, String emailRef, String templateName) {
        if (emailRef == null) {
            return;
        }
        List<EmailMessage> emailMessage = [
            SELECT Id, cel_template_name__c
            FROM EmailMessage
            WHERE ThreadIdentifier = :emailRef
            ORDER BY CreatedDate DESC
        ];

        // Update the custom field
        if (emailMessage.isEmpty()) {
            Nebula.Logger.warn('No EmailMessage found to update with reference: ' + emailRef);
            return;
        }
        Nebula.Logger.info(String.format('EmailMessage {0} updated with template value {1} ', new List<Object>{ emailMessage[0].Id, templateName }));
        emailMessage[0].cel_template_name__c = templateName;
        update emailMessage[0];
    }

    public static Messaging.SingleEmailMessage setOrgWideAddress(Messaging.SingleEmailMessage email) {
        List<OrgWideEmailAddress> oweaList = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :CEL_OMS_Constants.EMAIL_SUPPORT_OMS];
        if (!oweaList.isEmpty()) {
            email.setOrgWideEmailAddressId(oweaList[0].Id);
            email.setSenderDisplayName(null);
        } else {
            Nebula.Logger.warn('No OrgWideEmailAddress found for the specified address: ' + CEL_OMS_Constants.EMAIL_SUPPORT_OMS);
        }
        return email;
    }

    public static List<Messaging.EmailFileAttachment> getAttachments(List<String> attachedFileNames) {
        List<Messaging.EmailFileAttachment> result = new List<Messaging.EmailFileAttachment>();
        if (attachedFileNames != null && !attachedFileNames.isEmpty()) {
            List<ContentVersion> contentVersionList = [
                SELECT Id, VersionData, PathOnClient
                FROM ContentVersion
                WHERE Title IN :attachedFileNames AND IsLatest = TRUE
            ];

            for (ContentVersion contentVersion : contentVersionList) {
                // Create the attachment
                Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                attachment.setFileName(contentVersion.PathOnClient);
                attachment.setBody(contentVersion.VersionData);

                result.add(attachment);
            }
        }
        return result;
    }

    public static String getLocalDateTime(String purchaseStore) {
        List<Account> accounts = [SELECT Id, cel_timezone__c FROM Account WHERE cel_store_code_Y2__c = :purchaseStore];

        if (accounts.size() > 0 && !String.isEmpty(accounts.get(0).cel_timezone__c)) {
            Account account = accounts.get(0);
            DateTime dt = Datetime.now();
            return dt.format(CEL_OMS_Constants.dateTimeFormat, account.cel_timezone__c);
        } else {
            return System.now().formatGMT(CEL_OMS_Constants.dateTimeFormat);
        }
    }

    public static void updateFulfillmentPaymentStatus(String gatewayRefNumber, String captureStatus) {
        Payment capture = CEL_DM017_Payment.getByGatewayRefNumber(gatewayRefNumber);
        if (capture != null) {
            FulfillmentOrder foRelated = CEL_PaymentNotification_REST_Endpoint.getFOFromPayment(capture);
            if (foRelated != null)
                foRelated.cel_capture_status__c = captureStatus;
            update foRelated;
        }
    }

    public static String parseReservedWords(String jsonBody) {
        return jsonBody.replace('"cel_', '"');
    }

    public static void logSaveResult(Database.SaveResult[] saveResults, String operation) {
        for (Database.SaveResult sr : saveResults) {
            if (!sr.isSuccess()) {
                List<String> errorMessages = new List<String>();
                for (Database.Error error : sr.getErrors()) {
                    errorMessages.add('Status: ' + error.getStatusCode() + ', Message: ' + error.getMessage());
                }
                String combinedErrorMessage = String.join(errorMessages, ' | ');
                Nebula.Logger.error(operation + ' is failed, SObjectId: ' + sr.getId() + ', Errors: ' + combinedErrorMessage);
            } else {
                Nebula.Logger.info(operation + ' is success, SObjectId: ' + sr.getId());
            }
        }
    }

    public static String replaceVar(String inputText, String variableName, String value) {
        if (!String.isBlank(inputText) && !String.isBlank(variableName) && !String.isBlank(value)) {
            return inputText.replace(variableName, value);
        }
        return inputText;
    }

    public static List<CEL_OMS_transactional_email__mdt> getOMSTransactionalEmailMeta() {
        if (!Test.isRunningTest()) {
            return [
                SELECT
                    cel_email_template__c,
                    cel_harmonized_email_template__c,
                    cel_rollouted_country__c,
                    cel_email_enabled__c,
                    cel_document_needed__c,
                    cel_type__c,
                    cel_saleschannel__c
                FROM CEL_OMS_transactional_email__mdt
                WHERE cel_email_enabled__c = TRUE
            ];
        } else {
            StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'META_OMS_TRANSACTIONAL_EMAILS' LIMIT 1];
            String body = sr.Body.toString();
            return (List<CEL_OMS_transactional_email__mdt>) JSON.deserialize(body, List<CEL_OMS_transactional_email__mdt>.class);
        }
    }

    public static CEL_OMS_transactional_email__mdt getMetaForTemplate(String templateType, String salesChannel) {
        for (CEL_OMS_transactional_email__mdt meta : metaList) {
            if (meta.cel_type__c.equals(templateType) && meta.cel_saleschannel__c.equals(salesChannel)) {
                return meta;
            }
        }
        return null;
    }

    public static List<CEL_OMS_transactional_email__mdt> getMetaForTemplateAllCanal(String templateType) {
        List<CEL_OMS_transactional_email__mdt> listMeta = new List<CEL_OMS_transactional_email__mdt>();
        for (CEL_OMS_transactional_email__mdt meta : metaList) {
            if (meta.cel_type__c.equals(templateType)) {
                listMeta.add(meta);
            }
        }
        return listMeta;
    }

    public static List<ProcessException> resolveProcessExceptions(List<ProcessException> processExceptions, String peType) {
        return resolveProcessExceptions(processExceptions, peType != null ? new List<String>{ peType } : null);
    }

    public static List<ProcessException> resolveProcessExceptions(List<ProcessException> processExceptions, List<String> peType) {
        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        for (ProcessException pe : processExceptions) {
            if (peType != null && peType.contains(pe.cel_type__c) && pe.Status != CEL_OMS_Constants.status_resolved) {
                pe.Status = CEL_OMS_Constants.status_resolved;
                listPEsToUpdate.add(pe);
            }
        }
        return listPEsToUpdate;
    }
    public static String getReplyAddress(Set<String> repEmailList, String foId, String orderSummaryId) {
        String replyAddress;
        String warnMessage;

        String attachedId = String.isNotBlank(foId) ? foId : orderSummaryId;
        if (repEmailList.size() == 1) {
            replyAddress = repEmailList.iterator().next();
        } else if (!repEmailList.isEmpty()) {
            replyAddress = repEmailList.iterator().next();
            warnMessage = 'More than one reply email on template Assignation Meta';
        } else {
            warnMessage = 'Empty email on template Assignation Meta';
        }

        if (warnMessage != null) {
            Nebula.Logger.warn('Reply Email Error: ' + warnMessage);
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE,
                warnMessage,
                attachedId,
                orderSummaryId
            );
            insert processE;
        }

        return replyAddress;
    }

    public static String getReplyAddress(Set<String> repEmailList, String orderSummaryId) {
        return getReplyAddress(repEmailList, null, orderSummaryId);
    }

    public static String getPicklistLabel(Schema.SObjectType objectType, String fieldName, String picklistValue) {
        Schema.DescribeFieldResult fieldResult = objectType.getDescribe().fields.getMap().get(fieldName).getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry pickListVal : ple) {
            if (pickListVal.getValue() == picklistValue) {
                return pickListVal.getLabel();
            }
        }

        return null;
    }
    public static void logError(String context, Exception e) {
        Nebula.Logger.error('ERROR CONTEXT: ' + context);
        Nebula.Logger.error('ERROR MESSAGE: ' + e.getMessage());
        Nebula.Logger.error('ERROR STACKTRACE: ' + e.getStackTraceString());
    }

    /**
     * @description
     * @author Quentin Debauaudringhien | 26-02-2025
     * @param OrderDeliveryGroupSummaries
     * @return List<OrderDeliveryGroupSummary>
     **/
    public static List<OrderDeliveryGroupSummary> getRecordWithOpenStore(List<OrderDeliveryGroupSummary> OrderDeliveryGroupSummaries) {
        Set<String> listStoreCode = new Set<String>();
        List<OrderDeliveryGroupSummary> listOdgsToReturn = new List<OrderDeliveryGroupSummary>();
        for (OrderDeliveryGroupSummary odgs : OrderDeliveryGroupSummaries) {
            listStoreCode.add(odgs.cel_delivery_point__r.cel_store_external_reference__c);
        }
        Map<String, Account> mapLocAccount = new Map<String, Account>();
        for (Account acc : [
            SELECT Id, cel_store_code_Y2__c, cel_store_open_hours__c, cel_timezone__c
            FROM Account
            WHERE cel_store_code_Y2__c IN :listStoreCode AND RecordType.DeveloperName = 'Store'
        ]) {
            mapLocAccount.put(acc.cel_store_code_Y2__c, acc);
        }
        for (OrderDeliveryGroupSummary odgs : OrderDeliveryGroupSummaries) {
            String timeZone = mapLocAccount.get(odgs.cel_delivery_point__r.cel_store_external_reference__c)?.cel_timezone__c;
            String openHourJson = mapLocAccount.get(odgs.cel_delivery_point__r.cel_store_external_reference__c)?.cel_store_open_hours__c;

            if (timeZone != null && openHourJson != null) {
                Integer weekDay = Integer.valueOf(System.now().format('u', timeZone));
                Integer localHour = Integer.valueOf(System.now().format('H', timeZone));

                Map<Integer, Map<String, String>> openingHourTab = getTabOpeningHour(openHourJson);
                String startHourStr = openingHourTab.get(weekDay)?.get('start');
                String endHourStr = openingHourTab.get(weekDay)?.get('end');

                Integer startHour = !String.isBlank(startHourStr) ? Integer.valueOf(startHourStr) : null;
                Integer endHour = !String.isBlank(endHourStr) ? Integer.valueOf(endHourStr) : null;

                if (startHour != null && endHour != null && localHour >= startHour && localHour < endHour) {
                    listOdgsToReturn.add(odgs);
                }
            }
        }
        return listOdgsToReturn;
    }

    /**
     * @description
     * @author Quentin Debauaudringhien | 26-02-2025
     * @param openingHour
     *{"hours":{"monday":{"openIntervals":[{"end":"20:00","start":"10:00"}]},"tuesday":{"openIntervals":[{"end":"20:00","start":"10:00"}]},"wednesday":{"openIntervals":[{"end":"20:00","start":"10:00"}]},"thursday":{"openIntervals":[{"end":"20:00","start":"10:00"}]},"friday":{"openIntervals":[{"end":"20:00","start":"10:00"}]},"saturday":{"openIntervals":[{"end":"20:00","start":"10:00"}]},"sunday":{"openIntervals":[{"end":"19:00","start":"12:00"}]}}}
     * @return Map<Integer, Map<String, String>>
     **/
    public static Map<Integer, Map<String, String>> getTabOpeningHour(String openingHour) {
        // Deserialize openingHour
        Map<String, Object> jsonData = (Map<String, Object>) JSON.deserializeUntyped(openingHour);

        // get hours object in JSON
        Map<String, Object> hours = (Map<String, Object>) jsonData.get('hours');

        // New map to stock hour with number (1=Monday, 7=Sunday)
        Map<Integer, Map<String, String>> openingHourTab = new Map<Integer, Map<String, String>>();

        // Initialize day number
        Integer dayNumber = 1; // Monday = 1, Sunday = 7

        // Loop on every days
        for (String day : hours.keySet()) {
            Map<String, Object> dayData = (Map<String, Object>) hours.get(day);
            List<Object> openIntervals = (List<Object>) dayData.get('openIntervals');

            if (!openIntervals.isEmpty()) {
                Map<String, Object> interval = (Map<String, Object>) openIntervals[0];
                String open = (String) interval.get('start');
                String close = (String) interval.get('end');

                // add every day start and end in map
                openingHourTab.put(dayNumber, new Map<String, String>{ 'start' => open.split(':')[0], 'end' => close.split(':')[0] });
            }

            // next day
            dayNumber++;
        }

        return openingHourTab;
    }

    public static Integer getFistDigitPosition(String StrValue) {
        Integer firstDigitIdx = -1;
        for (Integer i = 0; i < StrValue.length(); i++) {
            String ch = StrValue.substring(i, i + 1);
            if (Pattern.matches('\\d', ch)) {
                firstDigitIdx = i;
                break;
            }
        }
        return firstDigitIdx;
    }
    /**
     * @description
     * @author Ahmed JOUINI | 03-07-2025
     * @param String templateName
     * @param String lang
     * @return String
     **/
    public static String getTemplateNameForLanguage(String templateName, String lang) {
        if (lang != 'EN') {
            return templateName + '_' + lang;
        } else {
            return templateName;
        }
    }

    /**
     * @description
     * @author Ahmed JOUINI | 02-07-2025
     * @param String storeCode
     * @return String
     **/
    public static String getStorePreferredComunicationLanguage(String storeCode) {
        if (String.isBlank(storeCode))
            return null;
        Account account = [
            SELECT Id, cel_store_code_Y2__c, cel_store_email__c, cel_store_preferred_communication_lang__c
            FROM Account
            WHERE cel_store_code_Y2__c = :storeCode
            LIMIT 1
        ];

        return account.cel_store_preferred_communication_lang__c;
    }

    /**
     * @description
     * @author Ahmed JOUINI | 19-08-2025
     * @param String spokenLang
     * @return String
     **/
    public static String mapSpokenLangToSFLanguage(String spokenLang) {
        if (spokenLang == null) {
            return 'en';
        }

        switch on spokenLang.toUpperCase() {
            when 'KOR' {
                return 'ko';
            }
            when 'JPN' {
                return 'ja';
            }
            when 'ENG' {
                return 'en';
            }
            when else {
                return 'en';
            }
        }
    }

    /**
     * @description
     * @author Ahmed JOUINI | 03-09-2025
     **/
    public static void addDelayWithSafety() {
        if (Limits.getLimitCpuTime() - Limits.getCpuTime() > 200) {
            Long startTime = DateTime.now().getTime();
            while (DateTime.now().getTime() - startTime < 200) {
            }
        } else {
            Nebula.Logger.warn('Skipping delay due to CPU time constraints');
        }
    }

    public static String getGatewayRefNumber(List<PaymentAuthorization> paymentAuthorizations, List<Payment> payments) {
        if (paymentAuthorizations != null && paymentAuthorizations.size() > 0 && paymentAuthorizations[0] != null) {
            return paymentAuthorizations[0].GatewayRefNumber;
        } else if (payments != null && payments.size() > 0 && payments[0] != null) {
            return payments[0].GatewayRefNumber;
        }
        return null; // Return null if neither condition is met
    }

    /**
     * @description
     * @author Ahmed JOUINI | 25-08-2025
     * @param ProcessException pe
     * @param CEL_OMS_ProcessException_information__mdt peMetadata
     * @param String countryCode
     **/
    private static void setLocalFieldsByCountry(ProcessException pe, CEL_OMS_ProcessException_information__mdt peMetadata, String countryCode) {
        if (String.isBlank(countryCode) || pe == null || peMetadata == null) {
            return;
        }
        String cc = countryCode.trim().toUpperCase();
        switch on cc {
            when 'JPN' {
                pe.cel_local_action__c = peMetadata.cel_action_jp__c;
                pe.cel_local_description__c = peMetadata.cel_description_jp__c;
                pe.cel_local_message__c = peMetadata.cel_message_jp__c;
            }
            when 'KOR' {
                pe.cel_local_action__c = peMetadata.cel_action_kr__c;
                pe.cel_local_description__c = peMetadata.cel_description_kr__c;
                pe.cel_local_message__c = peMetadata.cel_message_kr__c;
            }
            when else {
                pe.cel_local_action__c = peMetadata.cel_action__c;
                pe.cel_local_description__c = peMetadata.cel_description__c;
                pe.cel_local_message__c = peMetadata.cel_message__c;
            }
        }
    }

    /**
     * @description
     * @author Ahmed JOUINI | 28-08-2025
     * @param String attachedToId
     * @return String
     **/
    public static String getSpokenLanguageFromAttachedToId(String attachedToId) {
        if (String.isBlank(attachedToId)) {
            return 'ENG';
        }

        try {
            mapUsers = CEL_UserMgr.getMapUsers();
            Id recordId = (Id) attachedToId;
            String objectAPIName = recordId.getSObjectType().getDescribe().getName();
            String query = 'SELECT Id, OwnerId FROM ' + objectAPIName + ' WHERE Id = :recordId';
            SObject sObj = Database.query(query);

            Id ownerId = (Id) sObj.get('OwnerId');
            User aUser;
            if (!String.isEmpty(ownerId)) {
                aUser = mapUsers.get(ownerId);
                String spokenLanguage = String.isBlank(aUser.cel_Retail_User_Spoken_Language__c) ? 'ENG' : aUser.cel_Retail_User_Spoken_Language__c;
                return spokenLanguage;
            }
            return 'ENG';
        } catch (Exception e) {
            System.debug('Erreur dans getSpokenLanguageFromAttachedToId: ' + e.getMessage());
            return 'ENG';
        }
    }

    public static String truncateFieldValue(Schema.SObjectField field, String value) {
        Integer fieldMaxLength = field.getDescribe().getLength();
        return value?.abbreviate(fieldMaxLength);
    }

    /**
     * @description
     * @author Ahmed JOUINI | 19-11-2025
     * @return Integer
     **/
    public static Integer getMaxRetryAllocation() {
        Integer defaultValue = 3;

        CEL_OMS_CustomSettings__c cs = CEL_OMS_CustomSettings__c.getInstance();

        if (cs != null && cs.cel_max_retry_allocation__c != null) {
            return Integer.valueOf(cs.cel_max_retry_allocation__c);
        }

        return defaultValue;
    }
}