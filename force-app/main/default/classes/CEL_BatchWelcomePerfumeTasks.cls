public class CEL_BatchWelcomePerfumeTasks {
    public CEL_BatchWelcomePerfumeTasks(List<Account> items, cel_email_task__mdt taskCustomMetadata) {
        Date purchaseDate = Date.today().addDays(-Integer.valueOf(taskCustomMetadata.cel_start_date__c));
        List<Account> welcomeAccounts = new List<Account>();
        for (Account account : items) {
            if (
                account.cel_local_customer__c &&
                account.cel_first_purchase_date__c != null &&
                account.cel_first_purchase_date__c == purchaseDate &&
                account.cel_automated_tasks_contactability__c &&
                account.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c)
            ) {
                welcomeAccounts.add(account);
            }
        }

        List<Task> tasksList = new List<Task>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, whatid, cel_Customer_Task_Type__c
            FROM Task
            WHERE
                WhatId IN :welcomeAccounts
                AND (Subject = :taskCustomMetadata.cel_task__c
                OR cel_Customer_Task_Type__c = 'WE'
                OR Subject LIKE '%VOC Alert (Good Grade)%'
                OR cel_Customer_Task_Type__c = 'VOC-GG')
                AND createdDate > :System.now().AddDays(-90)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        Map<Id, Id> accountTransactionMap = CEL_Utils.getTransactionRelatedToAccount(welcomeAccounts, purchaseDate);

        if (welcomeAccounts != null && !welcomeAccounts.isEmpty()) {
            for (Account a : welcomeAccounts) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    Task taskToAdd = CEL_Task_Helper.createTask(
                        taskCustomMetadata,
                        a.OwnerId,
                        'WP',
                        a.cel_first_purchase_date__c,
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
            Database.insert(tasksList);
        }
    }
}