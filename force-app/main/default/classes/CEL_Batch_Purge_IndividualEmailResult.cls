global class CEL_Batch_Purge_IndividualEmailResult implements Database.Batchable<SObject>, Schedulable {
    Integer batchLimit = 100000;
    DateTime datePurge = DateTime.newInstance(2023, 7, 1, 0, 0, 0);
    String query =
            'SELECT Id, (SELECT Id FROM et4ae5__Individual_Link_Level_Detail_Individual__r) ' +
            'FROM et4ae5__IndividualEmailResult__c ' +
            'WHERE CreatedDate < :datePurge ' + 
            'ORDER BY CreatedDate ASC ' +
            'LIMIT :batchLimit';

    // Constructor to initialize with a purge date and batch limit
    public CEL_Batch_Purge_IndividualEmailResult(DateTime datePurgeBeforeIn, Integer limitIn) {
        if (datePurgeBeforeIn == null || limitIn == null || limitIn <= 0) {
            throw new IllegalArgumentException('monthNumber or batchLimit must be provided and valid.');
        }
        batchLimit = limitIn;
        datePurge = datePurgeBeforeIn;
    }
    public CEL_Batch_Purge_IndividualEmailResult() {
    }

    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext context, List<et4ae5__IndividualEmailResult__c> scope) {
        List<et4ae5__IndividualLink__c> relatedRecordsToDelete = new List<et4ae5__IndividualLink__c>();
        for (et4ae5__IndividualEmailResult__c record : scope) {
            if (!record.et4ae5__Individual_Link_Level_Detail_Individual__r.isEmpty()) {
                relatedRecordsToDelete.addAll(record.et4ae5__Individual_Link_Level_Detail_Individual__r);
            }
        }

        if (!relatedRecordsToDelete.isEmpty()) {
            delete relatedRecordsToDelete;
            Database.emptyRecycleBin(relatedRecordsToDelete);
        }

        if (scope != null && !scope.isEmpty()) {
            delete scope;
            Database.emptyRecycleBin(scope);
        }
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_Purge_IndividualEmailResult());
    }
    global static void schedule() {
        System.schedule('Batch Purge IndividualEmailResult', '0 0 * * * ? *', new CEL_Batch_Purge_IndividualEmailResult());
    }

    public void finish(Database.BatchableContext context) {
    }
}