/**
 * @description       : this Class used for sending Email in the case of capture Payment Failed
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 1-10-2024
 * @last modified by  : Ahmed  JOUINI
 * 1.0   11-09-2024   Ahmed Jouini   CELOMS-1365_bis2 :[METADATA] Manage metadata template assignation to send the SOM emails to the right email
 **/
public class CEL_SRV016_SendEmail_CaptureFailed {
    public static cel_SendEmail__mdt sendEmailMeta = CEL_OMS_Utils.getSendEmailMetadata(CEL_OMS_Constants.OMS_MONITORING_EMAIL_CAPTURE_FAILED);
    private static Set<String> ccEmailList;
    private static Set<String> repEmailList;
    private static String templateName;
    public static void send(String fulfillmentOrderId) {
        if (System.isFuture() || System.isBatch()) {
            sendEmail(fulfillmentOrderId);
        } else {
            sendEmail_Future(fulfillmentOrderId);
        }
    }

    @future
    public static void sendEmail_Future(String fulfillmentOrderId) {
        sendEmail(fulfillmentOrderId);
    }

    public static void sendEmail(String fulfillmentOrderId) {
        //get FO
        FulfillmentOrder fo = CEL_DM003_FulfillmentOrder.getById(fulfillmentOrderId);
        String storePreferredComunicationLanguage = CEL_OMS_Utils.getStorePreferredComunicationLanguage(fo.OrderSummary.cel_purchase_store__c);
        templateName = CEL_OMS_Utils.getTemplateNameForLanguage(sendEmailMeta.cel_Template_Name__c,storePreferredComunicationLanguage);
        ccEmailList = CEL_OMS_Utils.getTemplateAssignation(sendEmailMeta.cel_Template_Name__c, 'CC', fo.OrderSummary.cel_area__c);
        repEmailList = CEL_OMS_Utils.getTemplateAssignation(sendEmailMeta.cel_Template_Name__c, 'REP', fo.OrderSummary.cel_area__c);

        Nebula.Logger.setScenario('Sending Email [' + sendEmailMeta.cel_Template_Name__c + '] FulfillmentOrderNumber: ' + fo.FulfillmentOrderNumber);

        List<ProcessException> listPEsToUpdate = CEL_OMS_Utils.resolveProcessExceptions(
            fo.ProcessExceptions,
            CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE
        );

        if (fo.FulfilledFromLocation.cel_email__c != null) {
            Nebula.Logger.info(
                'Sending Email [' +
                sendEmailMeta.cel_Template_Name__c +
                '] FulfillmentOrderNumber: ' +
                fo.FulfillmentOrderNumber +
                '. To: ' +
                fo.FulfilledFromLocation.Name +
                ' with store email: ' +
                fo.FulfilledFromLocation.cel_email__c
            );

            List<string> toAddress = new List<string>{ fo.FulfilledFromLocation.cel_email__c };
            List<string> ccAddress;
            String replyAddress;
            if (!ccEmailList.isEmpty()) {
                ccAddress = new List<String>(ccEmailList);
            } else {
                Nebula.logger.warn('CC Email List is  null or empty.');
            }
            replyAddress = CEL_OMS_Utils.getReplyAddress(repEmailList, fo.Id, fo.OrderSummaryId);

            //get the email template
            EmailTemplate emailTemplate = [
                SELECT Id, Name, DeveloperName, FolderId, FolderName, TemplateType, Encoding, Description, Subject, HtmlValue, Body
                FROM EmailTemplate
                WHERE DeveloperName = :templateName
            ];

            List<String> SkuIdsList = new List<String>();
            for (FulfillmentOrderLineItem fulfillmentLineItem : [
                SELECT Id, cel_sku_id__c, FulfillmentOrderId, OrderItemId
                FROM FulfillmentOrderLineItem
                WHERE FulfillmentOrderId = :fo.Id
            ]) {
                SkuIdsList.add(fulfillmentLineItem.cel_sku_id__c);
            }
            String SkuIds = String.join(SkuIdsList, ' | ');

            String fulfilledTo;
            if (fo.FulfilledToAddress != null) {
                fulfilledTo =
                    fo.FulfilledToAddress.getStreet() +
                    '\n' +
                    fo.FulfilledToAddress.getPostalCode() +
                    ' ' +
                    fo.FulfilledToAddress.getCity() +
                    ', ' +
                    fo.FulfilledToAddress.getCountry();
            }

            String htmlBody = getEmailBody(emailTemplate.Id, fo, fulfilledTo, SkuIds, fo.FulfilledFromLocation.Name);
            //customize the subject
            String subject = String.join(new List<String>{ emailTemplate.Subject, fo.cel_fulfillment_order_external_id__c }, ' ');
            try {
                CEL_OMS_Utils.sendEmail(
                    toAddress,
                    ccAddress,
                    replyAddress,
                    sendEmailMeta.cel_Sender_Name__c,
                    subject,
                    null,
                    htmlBody,
                    CEL_OMS_Constants.OMS_MONITORING_EMAIL_CAPTURE_FAILED,
                    fo.Id
                );
            } catch (Exception exp) {
                String errorMessage = 'Email sending failed. Exception: ' + exp.getMessage();
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE,
                    errorMessage,
                    fo.Id,
                    fo.OrderSummaryId
                );
                insert processE;

                Nebula.Logger.error('Error in sending \'capture failed\' email : ' + errorMessage);
            }
        } else {
            String warnMessage =
                'No store email configured for this Store with Y2 code = ' + fo.FulfilledFromLocation.cel_store_external_reference__c;
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE,
                warnMessage,
                fo.Id,
                fo.OrderSummaryId
            );
            insert processE;
            Nebula.logger.warn('No Monitoring email to send. ' + warnMessage);
        }
        if (listPEsToUpdate.size() > 0) {
            update listPEsToUpdate;
        }
        Nebula.Logger.saveLog();
    }

    public static String getEmailBody(String emailTemplateId, FulfillmentOrder fo, String fulfilledTo, String skuId, String clientName) {
        // Render the email template and set the email body
        Messaging.SingleEmailMessage renderResult = Messaging.renderStoredEmailTemplate(emailTemplateId, UserInfo.getUserId(), fo.Id);

        String plainTextBody = renderResult.getHtmlBody();
        String deliverylabel = getDeliveryTypeLabel(fo);

        if (fo.cel_delivery_type__c == CEL_OMS_Constants.deliveryHD_small) {
            plainTextBody += '<br/><br/>Order recipient : ' + fo.FulfilledToName;
            if (FulfilledTo != null) {
                plainTextBody += '<br/><br/>Address : ' + fulfilledTo;
            }
            plainTextBody = plainTextBody.replace('[HD]', deliverylabel);
        } else if (fo.cel_delivery_type__c == CEL_OMS_Constants.deliveryCC_small) {
            plainTextBody += '<br/><br/>Client Name : ' + clientName;
            plainTextBody = plainTextBody.replace('[CC]', deliverylabel);
        }
        if (!Test.isRunningTest()) {
            plainTextBody = CEL_OMS_Utils.replaceVar(plainTextBody, '[FulfilledFromLocation]', fo.FulfilledFromLocation.Name);
            plainTextBody = CEL_OMS_Utils.replaceVar(plainTextBody, '[sku_id]', skuId);
        }

        return plainTextBody;
    }

    public static String getDeliveryTypeLabel(FulfillmentOrder fo) {
        if (fo == null || fo.DeliveryMethod == null || String.isBlank(fo.DeliveryMethod.cel_delivery_type__c)) {
            return null;
        }

        String deliveryValue = fo.DeliveryMethod.cel_delivery_type__c;
        String deliveryLabel = deliveryValue;

        Schema.DescribeFieldResult fieldResult = OrderDeliveryMethod.cel_delivery_type__c.getDescribe();
        List<Schema.PicklistEntry> picklistValues = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry entry : picklistValues) {
            if (entry.getValue() == deliveryValue) {
                deliveryLabel = entry.getLabel();
                break;
            }
        }

        return deliveryLabel;
    }
}