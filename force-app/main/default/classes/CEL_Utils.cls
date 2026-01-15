public with sharing class CEL_Utils {
    public static Map<String, cel_sendEmail__mdt> emailMetadataMap = CEL_Utils.getSendEmailMetadata();

    /**
     * Get values from the given field picklist
     *
     * @param {Schema.DescribeFieldResult} picklistDescribe
     * @param {Boolean} addNoneValue
     * @param {Set<String>} excludedValues
     *
     * @return {List<Map<String, String>>}
     **/
    public static List<Map<String, String>> getFieldValues(
        Schema.DescribeFieldResult picklistDescribe,
        Boolean addNoneValue,
        Set<String> excludedValues
    ) {
        return getFieldValues(picklistDescribe, addNoneValue, excludedValues, '');
    }

    /**
     * Get values from the given field picklist
     *
     * @param {Schema.DescribeFieldResult} picklistDescribe
     * @param {Boolean} addNoneValue
     * @param {String} defaultValue set on top of the list
     * @param {Set<String>} excludedValues
     *
     * @return {List<Map<String, String>>}
     **/
    public static List<Map<String, String>> getFieldValues(
        Schema.DescribeFieldResult picklistDescribe,
        Boolean addNoneValue,
        String defaultValue,
        Set<String> excludedValues
    ) {
        return getFieldValues(picklistDescribe, addNoneValue, defaultValue, excludedValues, '');
    }

    /**
     * Get values from the given field picklist
     *
     * @param {Schema.DescribeFieldResult} picklistDescribe
     * @param {Boolean} addNoneValue
     * @param {Set<String>} excludedValues
     * @param {String} emptyLabel
     *
     * @return {List<Map<String, String>>}
     **/
    public static List<Map<String, String>> getFieldValues(
        Schema.DescribeFieldResult picklistDescribe,
        Boolean addNoneValue,
        Set<String> excludedValues,
        String emptyLabel
    ) {
        return getFieldValues(picklistDescribe, addNoneValue, null, excludedValues, '');
    }

    /**
     * Get values from the given field picklist
     *
     * @param {Schema.DescribeFieldResult} picklistDescribe
     * @param {Boolean} addNoneValue
     * @param {String} defaultValue set on top of the list
     * @param {Set<String>} excludedValues
     * @param {String} emptyLabel
     *
     * @return {List<Map<String, String>>}
     **/
    public static List<Map<String, String>> getFieldValues(
        Schema.DescribeFieldResult picklistDescribe,
        Boolean addNoneValue,
        String defaultValue,
        Set<String> excludedValues,
        String emptyLabel
    ) {
        List<Map<String, String>> values = new List<Map<String, String>>();
        List<Schema.PicklistEntry> picklistEntries = picklistDescribe.getPicklistValues();
        if (excludedValues == null) {
            excludedValues = new Set<String>();
        }

        // Add empty entry at first
        if (addNoneValue == true) {
            values.add(new Map<String, String>{ 'value' => '', 'label' => emptyLabel });
        }

        for (Schema.PicklistEntry f : picklistEntries) {
            if (!excludedValues.contains(f.getValue())) {
                values.add(new Map<String, String>{ 'value' => f.getValue(), 'label' => f.getLabel() });
            }
        }

        if (defaultValue != null) {
            Integer index = 0;
            for (Map<String, String> elem : values) {
                if (elem.get('value') == defaultValue) {
                    values.add(0, values.remove(index));
                    break;
                }
                index++;
            }
        }

        return values;
    }

    /**
     * Return a picklist label from its value
     * @param {Schema.SObjectField} field
     * @param {String} value
     * @return {String}
     */
    public static String getStdPicklistLabelFromValue(Schema.SObjectField field, String value) {
        List<Map<String, String>> values = CEL_Utils.getStdPicklistValues(field);
        for (Map<String, String> elt : values) {
            if (elt.get('value') == value) {
                return elt.get('label');
            }
        }

        return null;
    }

    /**
     * Return all picklist values from the sObject field in param
     * @param {Schema.SObjectField} field
     *
     * @return {List<Map<String, String>>}
     */
    public static List<Map<String, String>> getStdPicklistValues(Schema.SObjectField field) {
        List<Map<String, String>> options = new List<Map<String, String>>();
        Schema.DescribeFieldResult fieldResult = field.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry f : ple) {
            Map<String, String> m = new Map<String, String>{ 'value' => f.getValue(), 'label' => f.getLabel() };
            options.add(m);
        }

        return options;
    }

    /**
     * hasFieldEditAccess: return if logged user has edit access right on a field
     * @param {String} Field APIname
     * @return {Boolean}
     */
    public static Boolean hasFieldEditAccess(String objectName, String fieldName) {
        return CEL_UserMgr.hasFieldEditAccess(objectName, fieldName);
    }

    /**
     * Get values map from the given field picklist
     *
     * @param {Schema.DescribeFieldResult} picklistDescribe
     * @param {Set<String>} excludedValues
     * @return {Map<String, String>}
     **/
    public static Map<String, String> getFieldValuesMap(Schema.DescribeFieldResult picklistDescribe, Set<String> excludedValues) {
        Map<String, String> values = new Map<String, String>();
        List<Schema.PicklistEntry> picklistEntries = picklistDescribe.getPicklistValues();
        if (excludedValues == null) {
            excludedValues = new Set<String>();
        }

        for (Schema.PicklistEntry f : picklistEntries) {
            if (!excludedValues.contains(f.getValue())) {
                values.put(f.getLabel(), f.getValue());
            }
        }

        return values;
    }

    /**
     * getFieldSchemaObject: return the Schema.SobjectField of a field
     * @param {String,String} Field, Object
     * @return {Schema.SobjectField}
     */
    public static Schema.SobjectField getFieldSchemaObject(String objectName, String fieldName) {
        Schema.SobjectField theField;
        if (String.isNotBlank(objectName) && String.isNotBlank(fieldName)) {
            theField = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName);
        }
        return theField;
    }

    /**
     * isValidEmail: return true or false if the email syntax is valid
     * @param {String} Field, Object
     * @return {boolean}
     */

    public static boolean isValidEmail(String email) {
        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Pattern MyPattern = Pattern.compile(emailRegex);
        Matcher m = MyPattern.matcher(email);
        return (m.matches());
    }

    public static Map<Id, Id> getTransactionRelatedToAccount(List<Account> welcomeAccounts, Date purchaceDate) {
        Map<Id, Id> mapOfTransactionRelatedToAccount = new Map<Id, Id>();
        List<cel_Transaction__c> transactions = [
            SELECT Id, cel_AccountId__c, cel_transaction_real_date__c, cel_transaction_date__c
            FROM cel_Transaction__c
            WHERE cel_AccountId__c IN :welcomeAccounts AND cel_transaction_date__c = :purchaceDate
            ORDER BY cel_transaction_real_date__c DESC
        ];
        for (cel_Transaction__c trans : transactions) {
            mapOfTransactionRelatedToAccount.put(trans.cel_AccountId__c, trans.Id);
        }
        return mapOfTransactionRelatedToAccount;
    }
    public static void checkDate(Account aAccount, Date aDate, String dateApiName, Map<Id, Account> accountListToUpdate) {
        if (aDate != null) {
            if (
                (Datetime) aAccount.get(dateApiName) == null ||
                ((Datetime) aAccount.get(dateApiName) != null &&
                (Datetime) aAccount.get(dateApiName) < aDate)
            ) {
                aAccount.put(dateApiName, aDate);
                if (!accountListToUpdate.containskey(aAccount.id)) {
                    accountListToUpdate.put(aAccount.id, aAccount);
                }
            }
        }
    }

    public static void updateLastOutreachDate(Map<Id, Account> mapAccount) {
        if (!System.IsBatch() && !System.isFuture()) {
            executeLastOutreachUpdate(JSON.serialize(mapAccount));
        }
    }

    @Future
    public static void executeLastOutreachUpdate(String mapAccount) {
        Map<Id, Account> accountsListToUpdate = (Map<Id, Account>) JSON.deserialize(mapAccount, Map<Id, Account>.class);
        update accountsListToUpdate.values();
    }

    public static Map<String, cel_transcodification__c> getMapCountryCodesTransco() {
        Map<String, cel_transcodification__c> mapCountryCodes = new Map<String, cel_transcodification__c>();
        for (cel_transcodification__c tranco : [
            SELECT ID, Name, cel_transcodification_code__c, cel_transcodification_label1__c, RecordType.name
            FROM cel_transcodification__c
            WHERE RecordType.Name = 'Country'
        ]) {
            if (!mapCountryCodes.containsKey(tranco.cel_transcodification_code__c)) {
                mapCountryCodes.put(tranco.cel_transcodification_code__c, tranco);
            }
        }
        return mapCountryCodes;
    }

    /**
     * @description Get Monitoring email metadata
     * @author Omar Chaari | 01-16-2024
     * @return Map<String, cel_sendEmail__mdt>
     **/
    public static Map<String, cel_sendEmail__mdt> getSendEmailMetadata() {
        Map<String, cel_sendEmail__mdt> emailsMetadataMap = new Map<String, cel_sendEmail__mdt>();
        List<cel_sendEmail__mdt> emailsMetadataList = [
            SELECT Id, cel_Sender_Name__c, cel_send_to__c, DeveloperName
            FROM cel_sendEmail__mdt
        ];
        for (cel_sendEmail__mdt emailMeta : emailsMetadataList) {
            emailsMetadataMap.put(emailMeta.DeveloperName, emailMeta);
        }
        return emailsMetadataMap;
    }

    /**
     * @description Send monitoring email with email Template and metadata
     * @author Omar Chaari | 01-16-2024
     * @param emailTemplate
     * @param type
     * @param emailBody
     **/
    public static void sendEmail(EmailTemplate emailTemplate, String type, String emailBody) {
        Nebula.Logger.info('Sending Email [' + type + ']');

        cel_sendEmail__mdt emailMeta = emailMetadataMap.get(type);
        if (emailMeta != null) {
            List<String> recipients = emailMeta.cel_send_to__c.split(';');

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            Messaging.SendEmailResult[] sendResults;
            email.setTemplateId(emailTemplate.id);
            email.setToAddresses(recipients);
            email.setSubject(emailTemplate.subject);
            email.setHtmlBody(emailBody);
            email.setSaveAsActivity(false);
            try {
                if (!Test.isRunningTest()) {
                    sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
                } else {
                    sendResults = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email }, false);
                }
                // Check the results
                if (sendResults[0].isSuccess()) {
                    Nebula.Logger.info('Email sent successfully');
                } else {
                    Nebula.Logger.error('Email sending failed. Errors: ' + sendResults[0].getErrors());
                }
            } catch (Exception exp) {
                Nebula.Logger.error('Error when sending Email for type: ' + type + ' Exception: ' + exp.getMessage());
            }
        } else {
            Nebula.Logger.error('No Metadata email for Type: ' + type);
        }

        Nebula.Logger.saveLog();
    }
}