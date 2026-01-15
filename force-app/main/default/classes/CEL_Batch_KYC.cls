/**
 * @File Name          : CEL_Batch_KYC.cls
 * @Description        : This batch class is designed to handle KYC-related updates on Account records.
 * @Group              : SFSC
 * @Jira               : CELRCU-3031
 */
global with sharing class CEL_Batch_KYC implements Database.Batchable<sObject> {
    String mainStore;
    public List<String> mainStoreList;
    public Integer index;

    private String query =
        'SELECT' +
        '    id,' +
        '    cel_know_your_client__c,' +
        '    cel_know_your_client_SA_ID__c,' +
        '    cel_kyc_request__c,' +
        '    cel_segmentation__c,' +
        '    cel_main_SA__c,' +
        '    cel_main_SA__r.cel_ext_sale_associate_code__c,' +
        '    RecordType.Name ' +
        'FROM Account ' +
        'WHERE' +
        '        RecordTypeId = \'' +
        CEL_Constants.peronAccountRtID +
        '\'' +
        '        AND cel_kyc_request__c != null ';

    global CEL_Batch_KYC() {
    }
    global CEL_Batch_KYC(List<String> mainStoreList) {
        if (mainStoreList != null) {
            this(mainStoreList, 0);
        }
    }
    global CEL_Batch_KYC(List<String> mainStoreList, Integer index) {
        this.mainStoreList = mainStoreList;
        this.index = index;
        mainStore = mainStoreList?.get(index);
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        if (!FeatureManagement.checkPermission('AccountTriggerByPassUpdate') && !Test.isRunningTest()) {
            throw new BatchException('Needs to have AccountTriggerByPassUpdate to run this batch!!');
        }
        if (!String.isEmpty(mainStore)) {
            updateQuery('cel_customer_main_store__c = \'' + mainStore + '\'', ' AND ');
        } else {
            updateQuery('cel_customer_main_store__c = null', ' AND ');
        }
        return Database.getQueryLocator(query);
    }

    public void updateQuery(String condition, String operator) {
        query = String.join(new List<String>{ query, condition }, operator);
    }

    global void execute(Database.BatchableContext BC, List<Account> accounts) {
        List<Account> accountsToUpdate = new List<Account>();
        for (Account anAccount : accounts) {
            if (anAccount.cel_main_SA__r?.cel_ext_sale_associate_code__c != anAccount.cel_kyc_request__c) {
                anAccount.cel_kyc_request__c = null;
                accountsToUpdate.add(anAccount);
            } else if (
                !String.isEmpty(anAccount.cel_kyc_request__c) &&
                System.Label.cel_kyc_segments.contains(';'+anAccount.cel_segmentation__c+';') &&
                (anAccount.cel_main_SA__c != null &&
                anAccount.cel_main_SA__r.cel_ext_sale_associate_code__c == anAccount.cel_kyc_request__c)
            ) {
                anAccount.cel_know_your_client__c = true;
                anAccount.cel_know_your_client_SA_ID__c = anAccount.cel_kyc_request__c;
                accountsToUpdate.add(anAccount);
            }
        }
        update accountsToUpdate;
    }

    global void finish(Database.BatchableContext BC) {
        if (mainStoreList != null && index != null && index < mainStoreList.size() - 1 && mainStoreList.get(index) != null) {
            CEL_Batch_KYC nextBatch = new CEL_Batch_KYC(mainStoreList, index + 1);
            Database.executeBatch(nextBatch, 2000);
        }
    }
    public class BatchException extends Exception {
    }
}