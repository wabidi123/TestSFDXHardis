/**
 * @description       : this Class Allow to send Email for cancelled TransferFulfillmentOrder
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 16-09-2024 CELOMS-1196 [PE] : close previous EXPORT PE when creating a new one - LOT 1
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   11-09-2024   Ahmed Jouini   CELOMS-1365 :[METADATA] Manage metadata template assignation to send the SOM emails to the right email
 **/
public with sharing class CEL_SRV013_SendEmail_TransferFoCancelled {
    private static cel_SendEmail__mdt sendEmailMeta;
    private static String templateName;
    private static Set<String> ccEmailList;
    private static Set<String> repEmailList;
    private static EmailTemplate emailTemplate;
    private static List<Messaging.EmailFileAttachment> attachements;

    public static void send(List<cel_transfer_fulfillment_order__c> tfoList, String metaName , String storePreferredComunicationLanguage) {
        sendEmailMeta = CEL_OMS_Utils.getSendEmailMetadata(metaName);
        templateName = CEL_OMS_Utils.getTemplateNameForLanguage(sendEmailMeta.cel_Template_Name__c,storePreferredComunicationLanguage);
        Nebula.Logger.setScenario('Sending Email [' + sendEmailMeta.cel_Template_Name__c + '] TransfertFulfillmentOrders : ' + tfoList);
        emailTemplate = [
            SELECT Id, Name, DeveloperName, FolderId, FolderName, TemplateType, Encoding, Description, Subject, HtmlValue, Body
            FROM EmailTemplate
            WHERE DeveloperName = :templateName AND isActive = TRUE
            LIMIT 1
        ];
        if (CEL_OMS_Constants.LANGUAGES_WITH_DOCUMENT_ATTACHMENT.contains(storePreferredComunicationLanguage)) {
            attachements = CEL_OMS_Utils.getAttachments(new List<String>{ sendEmailMeta.cel_attached_file_name__c });
        }
        for (cel_transfer_fulfillment_order__c tfo : tfoList) {
            if (System.isFuture() || System.isBatch()) {
                sendEmail_Future(tfo.Id);
            } else {
                sendEmail(tfo);
            }
        }
    }

    @future
    public static void sendEmail_Future(Id tfoId) {
        cel_transfer_fulfillment_order__c tfo = CEL_DM007_TransferFulfillmentOrder.getById(tfoId);
        sendEmail(tfo);
    }

    public static void sendEmail(cel_transfer_fulfillment_order__c tfo) {
        ccEmailList = CEL_OMS_Utils.getTemplateAssignation(templateName, 'CC', tfo.cel_order_summary__r.cel_area__c);
        repEmailList = CEL_OMS_Utils.getTemplateAssignation(templateName, 'REP', tfo.cel_order_summary__r.cel_area__c);
        Nebula.Logger.info(
            'Sending Email [' +
            sendEmailMeta.cel_Template_Name__c +
            '] TransfertFulfillmentOrder: ' +
            tfo.Name +
            '. To: ' +
            tfo.cel_fulfilled_to_location__r.Name +
            ' and: ' +
            tfo.cel_fulfilled_from_location__r.Name
        );
        List<string> toAddress = new List<string>();
        if (!String.isEmpty(tfo.cel_fulfilled_to_location__r.cel_email__c)) {
            toAddress.Add(tfo.cel_fulfilled_to_location__r.cel_email__c);
        }
        if (!String.isEmpty(tfo.cel_fulfilled_from_location__r.cel_email__c)) {
            toAddress.Add(tfo.cel_fulfilled_from_location__r.cel_email__c);
        }
        List<string> ccAddress;
        String replyAddress;
            if (!ccEmailList.isEmpty()) {
                ccAddress = new List<String>(ccEmailList);
            } else {
                Nebula.logger.warn('CC Email List is  null or empty.');
            }
            replyAddress = CEL_OMS_Utils.getReplyAddress(repEmailList, tfo.cel_parent_fulfillment__r.Id, tfo.cel_order_summary__c);

        String htmlBody = getEmailBody(emailTemplate.Id, tfo, 'html');
        String plainTextBody = getEmailBody(emailTemplate.Id, tfo, 'plainText');

        //customize the subject
        String subject = emailTemplate.Subject;
        subject = CEL_OMS_Utils.replaceVar(
            subject,
            '[fulfillmentOriginalReference]',
            tfo.cel_parent_fulfillment__r.cel_fulfillment_order_external_id__c
        );
        subject = CEL_OMS_Utils.replaceVar(subject, '[TFOSenderStore]', tfo.cel_fulfilled_from_location__r.Name);

        FulfillmentOrder fo = CEL_DM003_FulfillmentOrder.getById(tfo.cel_parent_fulfillment__r.Id);
        List<ProcessException> listPEsToUpdate = CEL_OMS_Utils.resolveProcessExceptions(
            fo.ProcessExceptions,
            CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE
        );

        try {
            CEL_OMS_Utils.sendEmail(
                toAddress,
                ccAddress,
                replyAddress,
                sendEmailMeta.cel_Sender_Name__c,
                subject,
                plainTextBody,
                htmlBody,
                CEL_OMS_Constants.OMS_MONITORING_EMAIL_TFO_CANCELLATION_CLR,
                tfo.cel_parent_fulfillment__r.Id,
                attachements
            );
        } catch (Exception exp) {
            String errorMessage = 'Email sending failed. Exception: ' + exp.getMessage();
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE,
                errorMessage,
                tfo.cel_parent_fulfillment__r.Id,
                tfo.cel_order_summary__c
            );
            insert processE;

            Nebula.Logger.error('Error in sending \'' + sendEmailMeta.cel_Template_Name__c + '\' email : ' + errorMessage);
        }
        if (listPEsToUpdate.size() > 0) {
            update listPEsToUpdate;
        }
        Nebula.Logger.saveLog();
    }

    public static String getEmailBody(String emailTemplateId, cel_transfer_fulfillment_order__c tfo, String bodyType) {
        // Render the email template and set the email body
        Messaging.SingleEmailMessage renderResult = Messaging.renderStoredEmailTemplate(
            emailTemplateId,
            UserInfo.getUserId(),
            tfo.cel_parent_fulfillment__c
        );
        String body = renderResult.getPlainTextBody();
        if (bodyType == 'html') {
            body = renderResult.getHtmlBody();
        }

        if (!Test.isRunningTest()) {
            body = CEL_OMS_Utils.replaceVar(body, '[fulfilledFromLocation]', tfo.cel_fulfilled_from_location__r.Name);
            body = CEL_OMS_Utils.replaceVar(body, '[fulfilledToLocation]', tfo.cel_fulfilled_to_location__r.Name);
            String listProducts = buildListProductsHtml(tfo.Transfers_Fulfillment_Order_Line_Items__r);
            body = CEL_OMS_Utils.replaceVar(body, '[listProducts]', listProducts);
        }

        return body;
    }
    /**
     * @description
     * @author Ahmed JOUINI | 08-07-2025
     * @param List<cel_transfer_fulfillment_order_line_item__c> lineItems
     * @return String
     **/
    private static String buildListProductsHtml(List<cel_transfer_fulfillment_order_line_item__c> lineItems) {
        String listProducts = '<ul>';
        for (cel_transfer_fulfillment_order_line_item__c line : lineItems) {
            listProducts += '<li>SKU: ' + line.cel_product2_Id__r.cel_id_sku__c + ' / Product Name: ' + line.cel_product2_Id__r.cel_color_gen_name__c + '</li>';
        }
        listProducts += '</ul>';
        return listProducts;
    }
}