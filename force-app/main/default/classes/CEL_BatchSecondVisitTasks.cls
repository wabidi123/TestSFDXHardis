public class CEL_BatchSecondVisitTasks {
    public CEL_BatchSecondVisitTasks(List<Account> items, cel_email_task__mdt taskCustomMetadata) {
        List<Account> secondVisitAccounts = new List<Account>();
        for (Account account : items) {
            if (
                account.cel_local_customer__c &&
                account.cel_last_purchase_date__c == Date.today().addDays(-Integer.valueOf(taskCustomMetadata.cel_start_date__c)) &&
                account.cel_automated_tasks_contactability__c &&
                (account.cel_Last_Contact_Date__c == Date.today().addDays(-Integer.valueOf(taskCustomMetadata.cel_start_date__c)) ||
                account.cel_Last_Contact_Date__c == null) &&
                account.cel_last_outreach_date__c != null &&
                account.cel_last_outreach_date__c < Date.today().addDays(-30) &&
                CEL_CustomMetadataMgr.getConcernedSegmentSet(taskCustomMetadata.Id).contains(account.cel_segmentation__c) &&
                account.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c)
            ) {
                if (account.cel_segmentation__c == 'BAGLR' && account.cel_total_sales_full_history__c < 1000){
                    continue;
                }
                else {
                    secondVisitAccounts.add(account);
                }
            }
        }

        List<Task> tasksList = new List<Task>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, OwnerId, WhatId, Subject, Status, Description, cel_Activity_Closure_Reason__c, cel_Activity_Status__c, createdDate
            FROM Task
            WHERE
                WhatId IN :secondVisitAccounts
                AND (Subject = :taskCustomMetadata.cel_task__c
                OR cel_Customer_Task_Type__c = 'SVA')
                AND createdDate > :System.now().AddDays(-90)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        if (secondVisitAccounts != null && !secondVisitAccounts.isEmpty()) {
            for (Account a : secondVisitAccounts) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    Task taskToAdd = CEL_Task_Helper.createTask(
                        taskCustomMetadata,
                        a.OwnerId,
                        'SVA',
                        a.cel_last_purchase_date__c,
                        a.Id,
                        null,
                        null,
                        null,
                        null,
                        null
                    );
                    tasksList.add(taskToAdd);
                }
            }
            Database.insert(tasksList);
        }
    }
}