global class CEL_BatchPerfumeRefillGenerator implements Database.Batchable<sObject> {
    protected Map<String, cel_email_task__mdt> taskMetadataMap = new Map<String, cel_email_task__mdt>();
    public Date d;
    Map<id, List<cel_Transaction_Line__c>> mapTransactionLineToProcced = new Map<id, List<cel_Transaction_Line__c>>();
    Map<id, cel_Transaction_Line__c> AccountDoublonMap = new Map<id, cel_Transaction_Line__c>();

    global CEL_BatchPerfumeRefillGenerator() {
        taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
        d = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('parfum_refill_meta').cel_start_date__c));
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    id,
                    cel_sale_associate__c,
                    cel_transaction__r.cel_AccountId__c,
                    cel_net_value_local_tax_inc_cur__c,
                    cel_transaction__r.cel_AccountId__r.id,
                    cel_product_type__c,
                    cel_product_activity_name__c,
                    cel_transaction_date__c,
                    cel_transaction__r.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c,
                    cel_Product2Id__r.cel_macro_sub_activity__c
                FROM cel_Transaction_Line__c
                WHERE
                    cel_transaction_date__c = :d
                    AND cel_product_activity_name__c = 'Perfume'
                    AND cel_Product2Id__r.cel_macro_sub_activity__c = '1 Perfumes'
                    AND cel_transaction__r.cel_AccountId__r.cel_FLEN_Active__c = FALSE
                    AND cel_transaction__r.cel_AccountId__r.cel_local_customer__c = TRUE
                    AND cel_transaction__r.cel_AccountId__r.cel_id_check__c = FALSE
                    AND cel_transaction__r.cel_AccountId__r.cel_is_eco_guest__c = FALSE
                    AND cel_transaction__r.cel_AccountId__r.cel_automated_tasks_contactability__c = TRUE
                    AND cel_transaction__r.cel_AccountId__r.cel_customer_product_categories__c INCLUDES (
                        'PER'
                        //CELRCU-2582: Clean TODO after target segmentation deployment
                    )
                    AND cel_transaction__r.cel_AccountId__r.cel_segmentation__c IN ('CRUSHER', 'FASHR', 'COREREP', 'PREREP')
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_Transaction_Line__c> items) {
        //Garder l'unicité des Account Et verifier si il y a des retours

        List<cel_Transaction_Line__c> transactionLines;
        for (cel_Transaction_Line__c aTrasationLine : items) {
            transactionLines = mapTransactionLineToProcced.get(aTrasationLine.cel_transaction__r.cel_AccountId__r.id);
            if (transactionLines == null) {
                transactionLines = new List<cel_Transaction_Line__c>();
            }

            transactionLines.add(aTrasationLine);
            mapTransactionLineToProcced.put(aTrasationLine.cel_transaction__r.cel_AccountId__r.id, transactionLines);
        }

        for (id accId : mapTransactionLineToProcced.keySet()) {
            for (cel_Transaction_Line__c bTrasactionLine : mapTransactionLineToProcced.get(accId)) {
                if (AccountDoublonMap.containskey(bTrasactionLine.cel_transaction__r.cel_AccountId__r.id)) {
                    if (
                        bTrasactionLine.cel_net_value_local_tax_inc_cur__c ==
                        AccountDoublonMap.get(bTrasactionLine.cel_transaction__r.cel_AccountId__r.id).cel_net_value_local_tax_inc_cur__c
                    ) {
                        AccountDoublonMap.remove(bTrasactionLine.cel_transaction__r.cel_AccountId__r.id);
                    }
                } else if (bTrasactionLine.cel_transaction_date__c == d) {
                    AccountDoublonMap.put(bTrasactionLine.cel_transaction__r.cel_AccountId__r.id, bTrasactionLine);
                }
            }
        }

        new CEL_BatchPerfumeRefillTasks(AccountDoublonMap.values(), taskMetadataMap.get('parfum_refill_meta'), AccountDoublonMap.keyset());
    }

    global void finish(Database.BatchableContext BC) {
    }
}