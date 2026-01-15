public without sharing class CEL_BatchGoodGradeAlertTasks {
    static Map<String, user> mapContactUser = CEL_UserMgr.getMapContactsUsers();

    public static void CEL_createGoodGradeAlertTasks(List<Account> items, cel_email_task__mdt taskCustomMetadata) {
        List<Account> goodGradeAccounts = new List<Account>();

        for (Account account : items) {
            if (
                account.cel_local_customer__c &&
                account.cel_last_purchase_date__c == Date.today().addDays(-Integer.valueOf(taskCustomMetadata.cel_start_date__c)) &&
                account.cel_automated_tasks_contactability__c &&
                CEL_CustomMetadataMgr.getConcernedSegmentSet(taskCustomMetadata.Id).contains(account.cel_segmentation__c) &&
                account.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c)
            ) {
                goodGradeAccounts.add(account);
            }
        }
        List<cel_VOC_Feedback__c> VOCAccounts = [
            SELECT cel_customer__c, cel_source_invoice_sid__c, cel_answer_date__c
            FROM cel_VOC_Feedback__c
            WHERE
                cel_Q1__c > 4
                AND cel_Q2_1__c > 3
                AND cel_Q2_2__c > 3
                AND cel_Q2_3__c > 3
                AND cel_Q2_4__c > 3
                AND cel_Q2_5__c > 3
                AND cel_Q2_6__c > 3
                AND cel_Q2_8__c > 3
                AND cel_Q4__c LIKE '%Yes, I agree to be contacted%'
                AND cel_answer_date__c = LAST_n_DAYS:5
            ORDER BY cel_answer_date__c DESC
        ];
        Map<Id, cel_VOC_Feedback__c> accountVocList = new Map<Id, cel_VOC_Feedback__c>();
        for (cel_VOC_Feedback__c voc : VOCAccounts) {
            accountVocList.put(voc.cel_customer__c, voc);
        }
        Set<String> transactionInvoiceSID = new Set<String>();
        for (Integer i = goodGradeAccounts.size() - 1; i >= 0; i--) {
            Id accountId = goodGradeAccounts.get(i).Id;
            if (!accountVocList.containsKey(accountId)) {
                goodGradeAccounts.remove(i);
            } else {
                transactionInvoiceSID.add(accountVocList.get(accountId).cel_source_invoice_sid__c);
            }
        }

        List<Task> tasksList = new List<Task>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, WhatId, Subject, createdDate
            FROM Task
            WHERE
                WhatId IN :goodGradeAccounts
                AND cel_Customer_Task_Type__c = 'VOC-GG'
                AND createdDate > :System.now().AddDays(-90)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        Map<String, Id> accountTransactionMap = new Map<String, Id>();
        if (goodGradeAccounts != null && !goodGradeAccounts.isEmpty()) {
            Map<String, cel_VOC_Feedback__c> MapAccountVOC = CEL_AccountMgr.getMainStoreOfTheBestTransaction(goodGradeAccounts);

            List<cel_Transaction__c> transactions = [
                SELECT id, createdDate, cel_transaction_sid__c, cel_AccountId__c
                FROM cel_Transaction__c
                WHERE cel_transaction_sid__c IN :transactionInvoiceSID AND cel_AccountId__c IN :goodGradeAccounts
                ORDER BY cel_transaction_real_date__c DESC
            ];
            for (cel_Transaction__c trans : transactions) {
                accountTransactionMap.put(trans.cel_AccountId__c, trans.Id);
            }

            for (Account a : goodGradeAccounts) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    String salesAssoContactid = MapAccountVOC.get(a.id).cel_sale_associate__c;

                    if (salesAssoContactid != null && mapContactUser.get(salesAssoContactid) != null) {
                        Task taskToAdd = CEL_Task_Helper.createTask(
                            taskCustomMetadata,
                            mapContactUser.get(salesAssoContactid).Id,
                            'VOC-GG',
                            a.cel_last_purchase_date__c,
                            a.Id,
                            null,
                            accountTransactionMap.get(a.Id),
                            null,
                            null,
                            null
                        );

                        tasksList.add(taskToAdd);
                    }
                }
            }

            if (tasksList.size() > 0) {
                Database.insert(tasksList);
            }
        }
    }
}