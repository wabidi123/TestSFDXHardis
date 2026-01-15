global class CEL_BatchDueDataRecovery implements Database.Batchable<sObject> {
    public CEL_BatchDueDataRecovery() {
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    due__Custom_2__c,
                    due__Custom_3__c,
                    cel_transaction_id__c,
                    cel_transaction_id__r.cel_store__r.cel_store_code_Y2__c,
                    due__Case__r.CreatedBy.cel_CEGID_Retail_User_Code__c,
                    due__Case__c,
                    due__Case__r.cel_ccare_claim_source__r.cel_store_code_Y2__c
                FROM due__Diduenjoy_Feedback__c
            ]
        );
    }
    global void execute(Database.BatchableContext BC, List<due__Diduenjoy_Feedback__c> items) {
        Set<Id> transactionsId = new Set<Id>();
        for (due__Diduenjoy_Feedback__c aFeedback : items) {
            if (aFeedback.cel_transaction_id__c != null) {
                transactionsId.add(aFeedback.cel_transaction_id__c);
            }
        }
        Map<Id, cel_Transaction__c> transactionsMap = new Map<Id, cel_Transaction__c>(
            [
                SELECT
                    Id,
                    (
                        SELECT
                            Id,
                            cel_id_sku__c,
                            cel_product_activity_name__c,
                            cel_Product2Id__r.cel_color_gen_name__c,
                            cel_Product2Id__r.cel_sub_activity_name__c,
                            cel_sale_associate__r.Name,
                            cel_sale_associate__r.cel_ext_sale_associate_code__c
                        FROM Transactions_Line__r
                        LIMIT 1
                    )
                FROM cel_Transaction__c
                WHERE Id IN :transactionsId
            ]
        );
        for (due__Diduenjoy_Feedback__c aFeedback : items) {
            if (aFeedback.cel_transaction_id__c != null && transactionsMap.containsKey(aFeedback.cel_transaction_id__c)) {
                aFeedback.due__Custom_2__c = transactionsMap.get(aFeedback.cel_transaction_id__c)
                .Transactions_Line__r.get(0).cel_sale_associate__r.cel_ext_sale_associate_code__c;
                aFeedback.due__Custom_3__c = aFeedback.cel_transaction_id__r.cel_store__r.cel_store_code_Y2__c;
            } else if (aFeedback.due__Case__c != null) {
                aFeedback.due__Custom_2__c = aFeedback.due__Case__r.CreatedBy.cel_CEGID_Retail_User_Code__c;
                aFeedback.due__Custom_3__c = aFeedback.due__Case__r.cel_ccare_claim_source__r.cel_store_code_Y2__c;
            }
        }
        update items;
    }
    global void finish(Database.BatchableContext BC) {
    }

}