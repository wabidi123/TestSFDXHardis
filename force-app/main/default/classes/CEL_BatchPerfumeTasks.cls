global class CEL_BatchPerfumeTasks {
    global CEL_BatchPerfumeTasks(List<cel_Transaction_Line__c> items, cel_email_task__mdt taskCustomMetadata, set<id> accountsIds) {
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, whatid, cel_Customer_Task_Type__c
            FROM Task
            WHERE WhatId IN :accountsIds AND (Subject = :taskCustomMetadata.cel_task__c OR cel_Customer_Task_Type__c = 'PC')
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        List<Task> tasksList = new List<Task>();
        for (cel_Transaction_Line__c transactionLine : items) {
            if (
                !mapOfTaskRelatedToAccount.containskey(transactionLine.cel_transaction__r.cel_AccountId__r.id) &&
                transactionLine.cel_transaction__r.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c != null &&
                transactionLine.cel_transaction__r.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(
                    taskCustomMetadata.cel_task__c
                )
            ) {
                Task task = CEL_Task_Helper.createTask(
                    taskCustomMetadata,
                    transactionLine.cel_transaction__r.cel_AccountId__r.OwnerId,
                    'PC',
                    Date.today(),
                    transactionLine.cel_transaction__r.cel_AccountId__r.Id,
                    null,
                    transactionLine.cel_transaction__r.Id,
                    null,
                    null,
                    null
                );
                tasksList.add(task);
            }
        }
        if (tasksList.size() > 0) {
            Database.insert(tasksList);
        }
    }
}