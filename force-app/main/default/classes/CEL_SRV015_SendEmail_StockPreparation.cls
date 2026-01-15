/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 02-06-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   02-06-2025   Ahmed JOUINI   Initial Version
 **/
public with sharing class CEL_SRV015_SendEmail_StockPreparation {
    private static cel_SendEmail__mdt sendEmailMeta;
    private static String templateName;
    public static Set<String> storeCodes = new Set<String>();
    public static Map<String, Account> storeCodeToAccountList = new Map<String, Account>();
    private static EmailTemplate emailTemplate;
    private static Set<String> repEmailList;

    public static void send(Set<OrderDeliveryGroupSummary> listODGSTosendEmail, String metaName) {
        sendEmailMeta = CEL_OMS_Utils.getSendEmailMetadata(metaName);
        OrderDeliveryGroupSummary orederDGS = listODGSTosendEmail.iterator().next();
        if (!Test.isRunningTest()) {
            String storePreferredComunicationLanguage = CEL_OMS_Utils.getStorePreferredComunicationLanguage(
                orederDGS.OrderSummary.cel_purchase_store__c
            );
            if (storePreferredComunicationLanguage != null) {
                templateName = CEL_OMS_Utils.getTemplateNameForLanguage(sendEmailMeta.cel_Template_Name__c, storePreferredComunicationLanguage);
                Nebula.Logger.setScenario('Sending Email [' + templateName + ']  listODGSTosendEmail : ' + listODGSTosendEmail);

                emailTemplate = [
                    SELECT Id, Name, DeveloperName, FolderId, FolderName, TemplateType, Encoding, Description, Subject, HtmlValue, Body
                    FROM EmailTemplate
                    WHERE DeveloperName = :templateName AND isActive = TRUE
                    LIMIT 1
                ];

                Set<String> storeCodes = new Set<String>();
                Set<Id> setOrderSummaryIds = new Set<Id>();

                for (OrderDeliveryGroupSummary odgs : listODGSTosendEmail) {
                    if (odgs.OrderSummary != null) {
                        if (odgs.OrderSummary.cel_purchase_store__c != null) {
                            storeCodes.add(odgs.OrderSummary.cel_purchase_store__c);
                        }

                        if (odgs.OrderSummaryId != null) {
                            setOrderSummaryIds.add(odgs.OrderSummaryId);
                        }
                    }
                }

                storeCodeToAccountList = getStoreFromStoreCode(storeCodes);

                List<OrderSummary> listOrderSummaries = CEL_DM001_OrderSummary.getByIds(setOrderSummaryIds);
                Map<Id, OrderSummary> mapOrderSummaries = new Map<Id, OrderSummary>(listOrderSummaries);

                for (OrderDeliveryGroupSummary odgs : listODGSTosendEmail) {
                    OrderSummary os = mapOrderSummaries.get(odgs.OrderSummaryId);
                    sendEmail(odgs, os);
                }
            }
        }
    }

    public static void sendEmail(OrderDeliveryGroupSummary odgs, OrderSummary os) {
        repEmailList = CEL_OMS_Utils.getTemplateAssignation(templateName, 'REP', os.cel_area__c);
        List<ProcessException> listPEsToUpdate = CEL_OMS_Utils.resolveProcessExceptions(
            os.ProcessExceptions,
            CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE
        );
        Account store = storeCodeToAccountList.get(odgs.OrderSummary.cel_purchase_store__c);

        String storeEmail = store?.cel_store_email__c;
        String saEmail = odgs.OrderSummary.cel_purchase_sa_id__r?.Email;

        if (String.isEmpty(storeEmail)) {
            String warnMessage = 'No Store Email for Store with Y2 code = ' + store?.cel_store_code_Y2__c;

            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE,
                warnMessage,
                odgs.OrderSummaryId,
                odgs.OrderSummaryId
            );
            insert processE;
            Nebula.Logger.warn('Email Not sent to the store due to : ' + warnMessage);
        }

        List<String> toAddress = new List<String>();
        if (!String.isEmpty(storeEmail)) {
            toAddress.add(storeEmail);
        }
        if (!String.isEmpty(saEmail)) {
            toAddress.add(saEmail);
        }

        if (toAddress.isEmpty()) {
            String warnMessage = 'No email address is available to send the Monitoring Stock Preparation email for the Order.';

            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE,
                warnMessage,
                odgs.OrderSummaryId,
                odgs.OrderSummaryId
            );
            insert processE;
            Nebula.Logger.warn('No Monitoring email to send : ' + warnMessage);
            Nebula.Logger.saveLog();
            return;
        }
        Nebula.Logger.info(
            'Sending Email [' +
                'CEL_OMS_OS_STOCK_PREPARATION' +
                '] Order Number: ' +
                odgs.OrderSummary.OrderNumber +
                '. To: ' +
                store.cel_store_email__c
        );

        String replyAddress = CEL_OMS_Utils.getReplyAddress(repEmailList, os.Id);

        String htmlBody = getEmailBody(emailTemplate.Id, odgs, 'html');
        String plainTextBody = getEmailBody(emailTemplate.Id, odgs, 'plainText');

        //customize the subject
        String subject = emailTemplate.Subject;
        subject = CEL_OMS_Utils.replaceVar(subject, '[ORDERNUMBER]', odgs.OrderSummary.OrderNumber);

        try {
            CEL_OMS_Utils.sendEmail(
                toAddress,
                null,
                replyAddress,
                sendEmailMeta.cel_Sender_Name__c,
                subject,
                plainTextBody,
                htmlBody,
                CEL_OMS_Constants.OMS_MONITORING_EMAIL_STOCK_PREPARATION,
                odgs.OrderSummaryId,
                null
            );
        } catch (Exception exp) {
            String errorMessage = 'Email sending failed. Exception: ' + exp.getMessage();
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.SEND_MONITORING_EMAIL_PE_TYPE,
                errorMessage,
                odgs.OrderSummaryId,
                odgs.OrderSummaryId
            );
            insert processE;

            Nebula.Logger.error('Error in sending \'' + sendEmailMeta.cel_Template_Name__c + '\' email : ' + errorMessage);
        }
        if (listPEsToUpdate.size() > 0) {
            update listPEsToUpdate;
        }
        Nebula.Logger.saveLog();
    }

    public static String getEmailBody(String emailTemplateId, OrderDeliveryGroupSummary odgs, String bodyType) {
        // Render the email template and set the email body
        Messaging.SingleEmailMessage renderResult = Messaging.renderStoredEmailTemplate(emailTemplateId, UserInfo.getUserId(), odgs.OrderSummaryId);
        String body = renderResult.getPlainTextBody();
        if (bodyType == 'html') {
            body = renderResult.getHtmlBody();
        }
        if (!Test.isRunningTest()) {
            body = CEL_OMS_Utils.replaceVar(body, '[ExternalAccountId]', odgs.OrderSummary.Account.cel_ext_account_id__c);
            body = CEL_OMS_Utils.replaceVar(body, '[deliverToFirstName]', odgs.cel_deliver_to_first_name__c);
            body = CEL_OMS_Utils.replaceVar(body, '[deliverToLastName]', odgs.cel_deliver_to_last_name__c);
            body = CEL_OMS_Utils.replaceVar(body, '[DeliverToStreet]', odgs.DeliverToStreet);
            body = CEL_OMS_Utils.replaceVar(body, '[DeliverToCity]', odgs.DeliverToCity);
            body = CEL_OMS_Utils.replaceVar(body, '[DeliverToPostalCode]', odgs.DeliverToPostalCode);
            body = CEL_OMS_Utils.replaceVar(body, '[DeliverToState]', odgs.DeliverToState);
            body = CEL_OMS_Utils.replaceVar(body, '[DeliverToCountry]', odgs.DeliverToCountry);
            String listproduct = '<ul>';

            for (OrderItemSummary ois : odgs.OrderItemSummaries) {
                listproduct += '<li>' + ois.cel_sku_id__c + ' / ' + ois.Name + ' / ' + ois.Quantity + ' / ' + ois.TotalAmtWithTax + '</li>';
            }

            listproduct += '</ul>';

            body = CEL_OMS_Utils.replaceVar(body, '[listProduct]', listproduct);
        }

        return body;
    }

    /**
     * @description
     * @author Ahmed JOUINI | 04-06-2025
     * @param Set<String> storeCodes
     * @return Map<String, Account>
     **/
    public static Map<String, Account> getStoreFromStoreCode(Set<String> storeCodes) {
        Map<String, Account> storeCodeToAccount = new Map<String, Account>();

        if (!storeCodes.isEmpty()) {
            List<Account> accounts = [
                SELECT Id, cel_store_code_Y2__c, cel_store_email__c
                FROM Account
                WHERE cel_store_code_Y2__c IN :storeCodes
            ];
            for (Account acc : accounts) {
                storeCodeToAccount.put(acc.cel_store_code_Y2__c, acc);
            }
        }

        return storeCodeToAccount;
    }
}