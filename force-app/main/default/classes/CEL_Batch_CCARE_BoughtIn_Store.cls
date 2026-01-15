global class CEL_Batch_CCARE_BoughtIn_Store implements Database.Batchable<sObject> {
    public CEL_Batch_CCARE_BoughtIn_Store() {
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    cel_ccare_claim_status__c,
                    cel_ccare_claim_source_name__c,
                    Createdby.isactive,
                    cel_ccare_bought_in__c,
                    cel_product__c,
                    AccountId,
                    CreatedDate,
                    cel_ccare_purchase_date__c
                FROM Case
                WHERE
                    cel_ccare_claim_status__c != 'CLAAT'
                    AND cel_product__c != NULL
                    AND AccountId != NULL
                    AND cel_ccare_purchase_date__c != NULL
                    AND cel_ccare_bought_in__c = NULL
                ORDER BY CreatedDate DESC
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<Case> items) {
        Map<String, Id> mapStoreIds = new Map<String, Id>();
        Set<Id> accountIds = new Set<Id>();
        for (Case aCase : items) {
            accountIds.add(aCase.AccountId);
        }
        List<cel_transaction_line__c> transactionLines = [
            SELECT
                cel_transaction__r.cel_AccountId__c,
                cel_transaction__r.cel_store__c,
                cel_transaction__r.cel_transaction_accounting_date__c,
                cel_Product2Id__c
            FROM cel_transaction_line__c
            WHERE
                cel_transaction__r.cel_AccountId__c IN :accountIds
                AND cel_transaction__r.cel_transaction_type__c = 'SAM'
                AND cel_transaction__r.cel_store__c != NULL
                AND cel_transaction__r.cel_transaction_accounting_date__c != NULL
            ORDER BY CreatedDate DESC
        ];
        for (cel_transaction_line__c transactionLine : transactionLines) {
            mapStoreIds.put(
                initKey(
                    (String) transactionLine.cel_transaction__r.cel_AccountId__c,
                    (String) transactionLine.cel_Product2Id__c,
                    transactionLine.cel_transaction__r.cel_transaction_accounting_date__c.format()
                ),
                transactionLine.cel_transaction__r.cel_store__c
            );
        }

        List<Case> caseToUpdate = new List<Case>();

        for (Case aCase : items) {
            String key = initKey((String) aCase.AccountId, (String) aCase.cel_product__c, aCase.cel_ccare_purchase_date__c.format());
            if (mapStoreIds.containsKey(key)) {
                aCase.cel_ccare_bought_in__c = mapStoreIds.get(key);
                caseToUpdate.add(aCase);
            }
        }
        if (caseToUpdate.size() > 0) {
            update caseToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
    }

    public static String initKey(String accountId, String productId, String transDate) {
        return String.join(new List<String>{ accountId, productId, transDate }, '_');
    }
}