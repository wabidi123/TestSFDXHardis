global class CEL_Batch_Task_Description_Recovery implements Database.Batchable<sObject> {
    DateTime startDate = Date.today();
    DateTime endDate = Datetime.now();

    public CEL_Batch_Task_Description_Recovery() {
    }

    public CEL_Batch_Task_Description_Recovery(DateTime startDateIn, DateTime endDateIn) {
        startDate = startDateIn;
        endDate = endDateIn;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, Description, cel_Customer_Task_Type__c, cel_ccare_case__c, cel_ccare_case__r.cel_ccare_claim_status__c, OwnerId
                FROM Task
                WHERE cel_Customer_Task_Type__c = 'CCR' AND CreatedDate >= :startDate AND CreatedDate <= :endDate
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<Task> items) {
        Map<String, cel_email_task__mdt> emailTaskCustomMetadata = CEL_CustomMetadataMgr.getMapMetadatas();
        List<Task> tasksToUpdate = new List<Task>();
        Set<Id> ids = new Set<Id>();
        for (Task aTask : items) {
            if (aTask.OwnerId != null) {
                ids.add(aTask.OwnerId);
            }
        }
        Map<Id, User> mapUsers = new Map<Id, User>([SELECT Id, cel_Retail_User_Spoken_Language__c FROM User WHERE id IN :ids]);
        for (Task aTask : items) {
            String key = String.join(new List<String>{ aTask.cel_Customer_Task_Type__c, aTask.cel_ccare_case__r.cel_ccare_claim_status__c }, '_');
            cel_email_task__mdt taskMetadata = emailTaskCustomMetadata.get(key);
            if (taskMetadata != null) {
                String DescriptionCMT = taskMetadata.cel_description__c;
                if (mapUsers.containskey(aTask.OwnerId) && mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c != null) {
                    if (mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c == 'JPN') {
                        DescriptionCMT = taskMetadata.cel_description_JPN__c;
                    } else if (mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c == 'ZHO') {
                        DescriptionCMT = taskMetadata.cel_description_CHN__c;
                    } else if (mapUsers.get(aTask.OwnerId).cel_Retail_User_Spoken_Language__c == 'CHT') {
                        DescriptionCMT = taskMetadata.cel_description_CHN_TR__c;
                    }
                }

                if (aTask.Description != DescriptionCMT) {
                    aTask.Description = DescriptionCMT;
                    tasksToUpdate.add(aTask);
                }
            }
        }
        if (tasksToUpdate.size() > 0) {
            update tasksToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
    }
}