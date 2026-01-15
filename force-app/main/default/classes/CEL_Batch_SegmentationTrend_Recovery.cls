global class CEL_Batch_SegmentationTrend_Recovery implements Database.Batchable<sObject> {
    String MasterRTD = CEL_Constants.peronAccountRtID;
    DateTime endDate = Datetime.now();
    DateTime startDate = endDate.addDays(-1);
    public CEL_Batch_SegmentationTrend_Recovery() {
    }
    public CEL_Batch_SegmentationTrend_Recovery(DateTime startDateIn, DateTime endDateIn) {
        startDate = startDateIn;
        endDate = endDateIn;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        if (!FeatureManagement.checkPermission('Bypass_ALL_Trigger_and_VR') && !Test.isRunningTest()) {
            throw new BatchException('Needs to have By pass all triggers to run this batch!!');
        } 

        return Database.getQueryLocator(
            [
                SELECT id, OldValue, NewValue, Account.cel_segment_trend__c, Account.cel_first_purchase_date__c, Account.cel_creation_date__c
                FROM AccountHistory
                WHERE
                    Field = 'cel_segmentation__c'
                    AND CreatedDate >= :startDate
                    AND CreatedDate <= :endDate
                    AND Account.RecordTypeId != :CEL_Constants.storeRtID
                ORDER BY AccountId, Createddate
            ]
        );
    }
    global void execute(Database.BatchableContext BC, List<AccountHistory> items) {
        list<Account> AccountToUpdate = new List<Account>();
        map<id, String> mapAccounts = new Map<id, String>();
        Schema.DescribeFieldResult fieldResult = Account.cel_segmentation__c.getDescribe();
        List<Schema.PicklistEntry> segmentations = fieldResult.getPicklistValues();
        Map<String, Integer> pickListValuesList = new Map<String, Integer>();
        Integer i = 1;
        for (Schema.PicklistEntry pickListVal : segmentations) {
            pickListValuesList.put(pickListVal.getvalue(), i);
            i++;
        }
        for (AccountHistory anAccountHistory : items) {
            String oldValue = String.valueOf(anAccountHistory.OldValue);
            String newValue = String.valueOf(anAccountHistory.NewValue);
            if (
                pickListValuesList.get(oldValue) != null &&
                pickListValuesList.get(newValue) != null
            ) {
                integer OldSegValue = pickListValuesList.get(oldValue);
                integer NewSegValue = pickListValuesList.get(newValue);
                if (
                    OldSegValue == pickListValuesList.size() &&
                    anAccountHistory.Account.cel_first_purchase_date__c != null &&
                    anAccountHistory.Account.cel_creation_date__c < anAccountHistory.Account.cel_first_purchase_date__c
                ) {
                    anAccountHistory.Account.cel_segment_trend__c = 'CP';
                } else if (NewSegValue > OldSegValue) {
                    anAccountHistory.Account.cel_segment_trend__c = 'Downgrade';
                } else if (NewSegValue < OldSegValue && OldSegValue != pickListValuesList.size()) {
                    anAccountHistory.Account.cel_segment_trend__c = 'Upgrade';
                }
                mapAccounts.put(anAccountHistory.AccountId, anAccountHistory.Account.cel_segment_trend__c);
            }
        }
        if (mapAccounts.size() > 0) {
            list<Account> Accounts = [SELECT id, cel_segment_trend__c FROM account WHERE id IN :mapAccounts.keyset()];
            for (Account anAccount : Accounts) {
                if (anAccount.cel_segment_trend__c != mapAccounts.get(anAccount.id)) {
                    anAccount.cel_segment_trend__c = mapAccounts.get(anAccount.id);
                    AccountToUpdate.add(anAccount);
                }
            }
        }
        if (AccountToUpdate.size() > 0) {
            update AccountToUpdate;
        }
    }
    global void finish(Database.BatchableContext BC) {
    }
    // exception class
    public class BatchException extends Exception {
    }
}