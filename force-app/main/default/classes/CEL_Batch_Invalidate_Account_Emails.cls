/**
 * @File Name          : CEL_Batch_Invalidate_Account_Emails.cls
 * @Description        : This Batch is used to add .invalid suffix
 * @Group              : SFSC
 * @Jira               :CELRCU-2882
 */
global class CEL_Batch_Invalidate_Account_Emails implements Database.Batchable<sObject>{
    String mainStore;
    public List<String> mainStoreList;
    public Integer index;
    private String query =
        'SELECT' +
        '    id,' +
        '    cel_PersonEmail__c,' +
        '    cel_email_2__c, ' +
        '    PersonEmail ' +
        '  FROM Account' +
        '  WHERE' +
        '        RecordTypeId != \'' +CEL_Constants.storeRtID + '\'' +
        '        AND PersonEmail != null ' +
        '        AND (NOT PersonEmail LIKE \'%' + '@celine.' + '%\')' ;
    public CEL_Batch_Invalidate_Account_Emails() {

    }
    global CEL_Batch_Invalidate_Account_Emails(List<String> mainStoreList) {
        if (mainStoreList != null) {
            this(mainStoreList, 0);
        }
    }
    global CEL_Batch_Invalidate_Account_Emails(List<String> mainStoreList, Integer index) {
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
    global void execute(Database.BatchableContext BC, List<Account> items) {
        List<Account> accountsToUpdate = new List<Account>();
        for (Account anAccount : items){
            if (anAccount.cel_personEmail__c != null) {
              	  anAccount.cel_personEmail__c = String.join(new List<String>{ anAccount.cel_personEmail__c, 'invalid' }, '.');
            }
            if (anAccount.cel_email_2__c != null) {
                  anAccount.cel_email_2__c = String.join(new List<String>{ anAccount.cel_email_2__c, 'invalid' }, '.');
            }
            anAccount.PersonEmail = String.join(new List<String>{ anAccount.PersonEmail, 'invalid' }, '.');
            accountsToUpdate.add(anAccount);
        }
        if(accountsToUpdate.size() > 0){
            update accountsToUpdate;
        }
    }
    global void finish(Database.BatchableContext BC) {
        if (mainStoreList != null && index != null && index < mainStoreList.size() - 1 && mainStoreList.get(index) != null) {
            CEL_Batch_Invalidate_Account_Emails nextBatch = new CEL_Batch_Invalidate_Account_Emails(mainStoreList, index + 1);
            Database.executeBatch(nextBatch, 2000);
        }
    }
    public class BatchException extends Exception {
    }

}