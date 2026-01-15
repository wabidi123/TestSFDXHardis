public class Cel_BatchProspectTask {
    public Cel_BatchProspectTask(List<Account> items, cel_email_task__mdt taskCustomMetadata) {
        List<Account> prospectAccounts = new List<Account>();
        for (Account account : items) {
            if (
                account.Transactions1__r.size() == 0 &&
                account.cel_local_customer__c &&
                account.cel_automated_tasks_contactability__c &&
                account.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c)
            ) {
                prospectAccounts.add(account);
            }
        }

        List<Task> tasksList = new List<Task>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, whatid, cel_Customer_Task_Type__c
            FROM Task
            WHERE
                WhatId IN :prospectAccounts
                AND (Subject = :taskCustomMetadata.cel_task__c
                OR cel_Customer_Task_Type__c = 'PR')
                AND createdDate > :System.now().AddDays(-90)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        if (prospectAccounts != null && !prospectAccounts.isEmpty()) {
            for (Account a : prospectAccounts) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    Task taskToAdd = CEL_Task_Helper.createTask(
                        taskCustomMetadata,
                        a.OwnerId,
                        'PR',
                        a.cel_creation_date__c,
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