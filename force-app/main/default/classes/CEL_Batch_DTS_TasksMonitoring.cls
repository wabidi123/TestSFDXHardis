global class CEL_Batch_DTS_TasksMonitoring implements Schedulable {
    static DateTime endDate = Datetime.now().addDays(-6);
    static DateTime startDate = endDate.addDays(-10);
    public CEL_Batch_DTS_TasksMonitoring() {
    }
    public CEL_Batch_DTS_TasksMonitoring(DateTime startDateIn, DateTime endDateIn) {
        startDate = startDateIn;
        endDate = endDateIn;
    }
    global void execute(SchedulableContext sc) {
        sendDTSMonitoringEmail();
    }

    public static void sendDTSMonitoringEmail() {
        List<String> listCEGID = new List<String>();
        List<cel_Transaction__c> missingTasks = new List<cel_Transaction__c>();
        Map<String, List<cel_Transaction__c>> mapToReturn = new Map<String, List<cel_Transaction__c>>();

        for (User u : [SELECT Id, cel_CEGID_Retail_User_Code__c FROM USER WHERE isActive = TRUE AND cel_CEGID_Retail_User_Code__c != NULL]) {
            listCEGID.add(u.cel_CEGID_Retail_User_Code__c);
        }

        List<cel_Transaction__c> emptySA = [
            SELECT id, cel_notify_sa__c, cel_sa_to_notify__c, cel_AccountId__r.Name, cel_transaction_real_date__c, cel_AccountId__r.PersonContactId
            FROM cel_transaction__c
            WHERE
                cel_notify_sa__c = TRUE
                AND cel_sa_to_notify__c = NULL
                AND cel_transaction_real_date__c >= :startDate
                AND cel_transaction_real_date__c <= :endDate
                Order by cel_transaction_real_date__c DESC
        ];

        List<cel_Transaction__c> invalidSA = [
            SELECT id, cel_notify_sa__c, cel_sa_to_notify__c, cel_AccountId__r.Name, cel_transaction_real_date__c, cel_AccountId__r.PersonContactId
            FROM cel_transaction__c
            WHERE
                cel_notify_sa__c = TRUE
                AND cel_sa_to_notify__c != NULL
                AND cel_sa_to_notify__c NOT IN :listCEGID
                AND cel_transaction_real_date__c >= :startDate
                AND cel_transaction_real_date__c <= :endDate
                Order by cel_transaction_real_date__c DESC
        ];

        List<cel_Transaction__c> listSFMissingTasks = [
            SELECT
                id,
                cel_notify_sa__c,
                cel_sa_to_notify__c,
                cel_AccountId__r.Name,
                cel_transaction_real_date__c,
                cel_AccountId__r.PersonContactId,
                (SELECT Id FROM Activities__r)
            FROM cel_transaction__c
            WHERE
                cel_notify_sa__c = TRUE
                AND cel_sa_to_notify__c != NULL
                AND cel_sa_to_notify__c IN :listCEGID
                AND cel_transaction_real_date__c >= :startDate
                AND cel_transaction_real_date__c <= :endDate
                Order by cel_transaction_real_date__c DESC
        ];

        for (cel_Transaction__c aTransaction : listSFMissingTasks) {
            if (aTransaction.Activities__r.size() == 0) {
                missingTasks.add(aTransaction);
            }
        }
        if (emptySA.size() > 0) {
            mapToReturn.put('EMPTY_SA', emptySA);
        }
        if (invalidSA.size() > 0) {
            mapToReturn.put('INVALID_SA', invalidSA);
        }
        if (missingTasks.size() > 0) {
            mapToReturn.put('MISSING_TASK', missingTasks);
        }
        if (!mapToReturn.isempty()) {
            CEL_Send_Monitoring_Email.sendDTSMonitoringEmail(mapToReturn);
        }
    }
}