public class CEL_AbandonedProductTriggerHandler extends TriggerHandler {
    private List<cel_abandoned_product__c> newList;
    Set<String> productSKU = new Set<String>();
    Set<Id> accounts = new Set<Id>();
    public CEL_AbandonedProductTriggerHandler() {
        this.newList = (List<cel_abandoned_product__c>) Trigger.new;
    }
    public override String getHandlerName() {
        return 'CEL_AbandonedProductTriggerHandler';
    }
    public override void beforeInsert() {
        initKeys();
        updateExternalId();
        linkProductIfFoundToAbandProd();
    }
    public override void beforeUpdate() {
        updateExternalId();
    }
    private void initKeys() {
        for (cel_abandoned_product__c anAbandonnedProduct : newList) {
            accounts.add(anAbandonnedProduct.cel_customer_id__c);
            accounts.add(anAbandonnedProduct.cel_store_id__c);
            productSKU.add(anAbandonnedProduct.cel_sku_code__c);
        }
    }
    private void updateExternalId() {
        Map<Id, Account> mapAccounts = new Map<Id, Account>(
            [SELECT Id, cel_ext_account_id__c, cel_store_code_Y2__c FROM Account WHERE Id IN :accounts]
        );
        for (cel_abandoned_product__c anAbandonnedProduct : newList) {
            if (
                String.isEmpty(anAbandonnedProduct.cel_external_id__c) &&
                anAbandonnedProduct.cel_customer_id__c != null &&
                mapAccounts.containsKey(anAbandonnedProduct.cel_customer_id__c) &&
                anAbandonnedProduct.cel_store_id__c != null &&
                mapAccounts.containsKey(anAbandonnedProduct.cel_store_id__c) &&
                anAbandonnedProduct.cel_abandon_product_date__c != null &&
                anAbandonnedProduct.cel_sku_code__c != null
            ) {
                anAbandonnedProduct.cel_external_id__c = String.join(
                    new List<String>{
                        mapAccounts.get(anAbandonnedProduct.cel_customer_id__c).cel_ext_account_id__c,
                        mapAccounts.get(anAbandonnedProduct.cel_store_id__c).cel_store_code_Y2__c,
                        anAbandonnedProduct.cel_abandon_product_date__c.format('yyyy-MM-ddHH:mm:ss', 'Europe/Paris'),
                        anAbandonnedProduct.cel_sku_code__c
                    },
                    '_'
                );
            }
        }
    }

    private void linkProductIfFoundToAbandProd() {
        Map<String, ID> products = new Map<String, ID>();
        for (Product2 product : [SELECT Id, cel_id_sku__c FROM Product2 WHERE cel_id_sku__c IN :productSKU]) {
            products.put(product.cel_id_sku__c, product.Id);
        }
        for (cel_abandoned_product__c anAbandonnedProduct : newList) {
            anAbandonnedProduct.cel_product_id__c = products.get(anAbandonnedProduct.cel_sku_code__c);
        }
    }
}