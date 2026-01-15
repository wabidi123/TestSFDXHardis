public class CEL_BatchBrandBirthdayTasks {
    public CEL_BatchBrandBirthdayTasks(List<Account> items, cel_email_task__mdt taskCustomMetadata) {
        List<Account> brandAccounts = new List<Account>();

        for (Account account : items) {
            if (
                account.cel_local_customer__c &&
                account.cel_first_purchase_date__c != null &&
                account.cel_last_purchase_date__c != null &&
                account.cel_automated_tasks_contactability__c &&
                account.cel_first_purchase_date__c == Date.today().addDays(-Integer.valueOf(taskCustomMetadata.cel_start_date__c)) &&
                account.cel_last_purchase_date__c < Date.today().addDays(-90) &&
                CEL_CustomMetadataMgr.getConcernedSegmentSet(taskCustomMetadata.Id).contains(account.cel_segmentation__c) &&
                account.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c)
            ) {
                brandAccounts.add(account);
            }
        }
        for (Integer i = brandAccounts.size() - 1; i >= 0; i--) {
            if (brandAccounts.get(i).cel_segmentation__c.equals('PREREP')) {
                if (
                    brandAccounts.get(i).cel_birthdate_day__c != 0 &&
                    brandAccounts.get(i).cel_birthdate_day__c != null &&
                    brandAccounts.get(i).cel_birthdate_month__c != 0 &&
                    brandAccounts.get(i).cel_birthdate_month__c != null &&
                    brandAccounts.get(i).cel_birthdate_day__c != 1 &&
                    brandAccounts.get(i).cel_birthdate_month__c != 1 &&
                    brandAccounts.get(i).cel_birthdate_year__c != 1900
                ) {
                    brandAccounts.remove(i);
                }
            }
        }

        List<Task> tasksList = new List<Task>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, OwnerId, WhatId, Subject, Status, Description, cel_Activity_Closure_Reason__c, cel_Activity_Status__c, createdDate
            FROM Task
            WHERE
                WhatId IN :brandAccounts
                AND (Subject = :taskCustomMetadata.cel_task__c
                OR cel_Customer_Task_Type__c = 'BB')
                AND createdDate > :System.now().AddDays(-90)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        if (brandAccounts != null && !brandAccounts.isEmpty()) {
            for (Account a : brandAccounts) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    Task taskToAdd = CEL_Task_Helper.createTask(
                        taskCustomMetadata,
                        a.OwnerId,
                        'BB',
                        a.cel_first_purchase_date__c,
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