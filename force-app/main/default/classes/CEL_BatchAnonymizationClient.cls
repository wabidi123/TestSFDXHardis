global class CEL_BatchAnonymizationClient implements Database.Batchable<sObject>, Schedulable {
    static List<Anonymize_Configuration__mdt> fieldsAccount = CEL_AnonymizeUtil.getAnonymizeMetadata('Account');
    static List<Anonymize_Configuration__mdt> fieldsCase = CEL_AnonymizeUtil.getAnonymizeMetadata('Case');
    Integer batchLimit;

    global CEL_BatchAnonymizationClient(Integer limitIn) {
        batchLimit = limitIn;
    }
    global CEL_BatchAnonymizationClient() {
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        if (!FeatureManagement.checkPermission('Bypass_ALL_Trigger_and_VR')) {
            throw new BatchException('Needs to have By pass all triggers to run this batch!!');
        }

        List<String> fieldAccountApiName = new List<String>();
        for (Anonymize_Configuration__mdt anonym : fieldsAccount) {
            fieldAccountApiName.add(anonym.Field_Api_Name__c);
        }

        String fieldsAccountNames = String.join(fieldAccountApiName, ',');

        String query =
            'SELECT ' +
            fieldsAccountNames +
            ' from  account where cel_to_anonymise__c = true and firstname != \'Anonymized record\' and lastname != \'Anonymized record\' and cel_anonymization_date__c = null order by lastModifiedDate ASC ';

        if (Test.isRunningTest()) {
            query += ' LIMIT 1';
        } else if (batchLimit != null && batchLimit > 0) {
            query += ' LIMIT ' + String.valueOf(batchLimit);
        }

        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Account> items) {
        List<String> fieldCaseApiName = new List<String>();

        for (Anonymize_Configuration__mdt anonym : fieldsCase) {
            fieldCaseApiName.add(anonym.Field_Api_Name__c);
        }

        String fieldsCaseNames = String.join(fieldCaseApiName, ',');

        String queryCase = 'SELECT ' + fieldsCaseNames + ' FROM Case WHERE AccountId IN :items';

        List<Case> relatedCases = Database.query(queryCase);

        for (account acct : items) {
            acct.cel_anonymization_date__c = dateTime.now();
        }

        if (!items.isEmpty()) {
            CEL_AnonymizeUtil.anonymiser(items, fieldsAccount);
        }

        if (!relatedCases.isEmpty()) {
            CEL_AnonymizeUtil.anonymiser(relatedCases, fieldsCase);
        }
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_BatchAnonymizationClient(batchLimit));
    }

    global static void schedule(Integer batchLimit) {
        System.schedule('Batch to anonymize clients', '0 0 3 * * ? *', new CEL_BatchAnonymizationClient(batchLimit));
    }

    global void finish(Database.BatchableContext BC) {
    }
    public class BatchException extends Exception {
    }
}