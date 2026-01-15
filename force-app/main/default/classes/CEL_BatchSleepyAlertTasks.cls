public class CEL_BatchSleepyAlertTasks {
    public CEL_BatchSleepyAlertTasks(List<Account> items, cel_email_task__mdt taskCustomMetadata) {
        List<Account> sleepyAccounts = new List<Account>();
        for (Account account : items) {
            if (
                account.cel_last_purchase_date__c == Date.today().addDays(-Integer.valueOf(taskCustomMetadata.cel_start_date__c)) &&
                account.cel_automated_tasks_contactability__c &&
                CEL_CustomMetadataMgr.getConcernedSegmentSet(taskCustomMetadata.Id).contains(account.cel_segmentation__c) &&
                account.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c)
            ) {
                sleepyAccounts.add(account);
            }
        }
        List<Task> tasksList = new List<Task>();
        for (Integer i = sleepyAccounts.size() - 1; i >= 0; i--) {
            if (!sleepyAccounts.get(i).cel_local_customer__c && !sleepyAccounts.get(i).cel_segmentation__c.equals('VVIC')) {
                sleepyAccounts.remove(i);
            }
        }

        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, OwnerId, WhatId, Subject, Status, Description, cel_Activity_Closure_Reason__c, cel_Activity_Status__c, createdDate
            FROM Task
            WHERE
                WhatId IN :sleepyAccounts
                AND (Subject = :taskCustomMetadata.cel_task__c
                OR cel_Customer_Task_Type__c = 'SA')
                AND createdDate > :System.now().AddDays(-90)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        if (sleepyAccounts != null && !sleepyAccounts.isEmpty()) {
            for (Account a : sleepyAccounts) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    Task taskToAdd = CEL_Task_Helper.createTask(
                        taskCustomMetadata,
                        a.OwnerId,
                        'SA',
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