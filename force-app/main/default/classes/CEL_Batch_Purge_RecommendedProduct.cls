public class CEL_Batch_Purge_RecommendedProduct implements Database.Batchable<SObject> {
    Date datePurgeBefore;
    Integer batchLimit;

    // Constructor to initialize with a purge date and batch limit
    public CEL_Batch_Purge_RecommendedProduct(Date datePurgeBeforeIn, Integer limitIn) {
        if (datePurgeBeforeIn == null || limitIn == null || limitIn <= 0) {
            throw new IllegalArgumentException('Both datePurgeBefore and batchLimit must be provided and valid.');
        }
        datePurgeBefore = datePurgeBeforeIn;
        batchLimit = limitIn;
    }

    public Database.QueryLocator start(Database.BatchableContext context) {
        String query =
            'SELECT Id ' +
            'FROM cel_recommended_product__c ' +
            'WHERE DAY_ONLY(LastModifiedDate) <= :datePurgeBefore ' +
            'LIMIT ' + String.valueOf(batchLimit);
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext context, List<cel_recommended_product__c> scope) {
        if (scope != null && !scope.isEmpty()) {
            delete scope;
            Database.emptyRecycleBin(scope);
        }
    }

    public void finish(Database.BatchableContext context) {
    }
}