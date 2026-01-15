global class CEL_BatchPerfumeRefillTasks {
    static Map<String, user> mapContactUser = CEL_UserMgr.getMapContactsUsers();
    global CEL_BatchPerfumeRefillTasks(List<cel_Transaction_Line__c> items, cel_email_task__mdt taskCustomMetadata, set<id> accountsIds) {
        Date batchDate = Date.today().addDays(-Integer.valueOf(taskCustomMetadata.cel_start_date__c));
        //Check existing tasks
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        Map<Id, AggregateResult> mapTransactions = new Map<Id, AggregateResult>();
        List<Task> existingTasks = [
            SELECT Id, whatid, cel_Customer_Task_Type__c
            FROM Task
            WHERE WhatId IN :accountsIds AND (Subject = :taskCustomMetadata.cel_task__c OR cel_Customer_Task_Type__c = 'PRF')
        ];

        List<AggregateResult> transactionLines = [
            SELECT COUNT(Id) transCount, cel_transaction__r.cel_AccountId__c anAccount
            FROM cel_Transaction_Line__c
            WHERE
                cel_product_activity_name__c != NULL
                AND cel_product_activity_name__c = 'Perfume'
                AND cel_product_type__c != 'Sample'
                AND cel_product_type__c != 'Miniature'
                AND cel_transaction__r.cel_AccountId__c IN :accountsIds
                AND cel_transaction_date__c > :batchDate
            GROUP BY cel_transaction__r.cel_AccountId__c
            HAVING COUNT(Id) > 0
        ];

        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        for (AggregateResult ar : transactionLines) {
            mapTransactions.put((Id) ar.get('anAccount'), ar);
        }

        //Create task
        List<Task> tasksList = new List<Task>();
        for (cel_Transaction_Line__c transactionLine : items) {
            User salesAssociate;
            if (mapContactUser.containsKey(transactionLine.cel_sale_associate__c)){
                salesAssociate = mapContactUser.get(transactionLine.cel_sale_associate__c);
            }
            if (
                !mapTransactions.containskey(transactionLine.cel_transaction__r.cel_AccountId__r.id) &&
                !mapOfTaskRelatedToAccount.containskey(transactionLine.cel_transaction__r.cel_AccountId__r.id) &&
                transactionLine.cel_product_type__c != 'Sample' &&
                transactionLine.cel_product_type__c != 'Miniature' &&
                transactionLine.cel_transaction__r.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c != null &&
                transactionLine.cel_transaction__r.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(
                    taskCustomMetadata.cel_task__c
                ) &&
                salesAssociate != null
            ) {
                Task task = CEL_Task_Helper.createTask(
                    taskCustomMetadata,
                    salesAssociate.Id,
                    'PRF',
                    transactionLine.cel_transaction_date__c,
                    transactionLine.cel_transaction__r.cel_AccountId__r.Id,
                    null,
                    transactionLine.cel_transaction__c,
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