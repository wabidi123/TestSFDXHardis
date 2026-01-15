global class CEL_Batch_Update_AccountCountry implements Database.Batchable<SObject>, Schedulable {
    Integer batchLimit = 100000;  
    public CEL_Batch_Update_AccountCountry(){
    }
    public CEL_Batch_Update_AccountCountry(Integer limitIn) {
        if (limitIn == null || limitIn <= 0) {
            throw new IllegalArgumentException('batchLimit must be provided and valid.');
        }
        batchLimit = limitIn;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query =
            'SELECT Id, cel_addr_1_country__c, cel_kakao_id__c, cel_nationality__c, ' +
            'cel_main_store__r.cel_addr_1_country__c ' +
            'FROM Account ' +
            'WHERE RecordType.Name = \'Master\' AND (cel_addr_1_country__c = \'999\' OR cel_addr_1_country__c = NULL)' +
            ' LIMIT ' +
            String.valueOf(batchLimit);
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Account> scope) {
        List<Account> accountsToUpdate = new List<Account>();

        for (Account acc : scope) {
            if (acc.cel_kakao_id__c != null) {
                acc.cel_addr_1_country__c = 'KOR';
            } else if (acc.cel_nationality__c != '999' && acc.cel_nationality__c != null) {
                acc.cel_addr_1_country__c = acc.cel_nationality__c;
            } else if (
                acc.cel_main_store__c != null &&
                (acc.cel_main_store__r.cel_addr_1_country__c != null &&
                acc.cel_main_store__r.cel_addr_1_country__c != '999')
            ) {
                acc.cel_addr_1_country__c = acc.cel_main_store__r.cel_addr_1_country__c;
            }

            accountsToUpdate.add(acc);
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }  
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_Update_AccountCountry());
    }
    global static void schedule() {
        System.schedule('Batch Update Account Country ', '0 0 7 * * ? *', new CEL_Batch_Update_AccountCountry());
    }

    public void finish(Database.BatchableContext bc) {
    }
}