public class CEL_WishlistTriggerHandler extends TriggerHandler {
    private List<cel_wishlist__c> newItems;
    private Map<Id, cel_wishlist__c> oldItemMap;
    public CEL_WishlistTriggerHandler() {
        this.newItems = (List<cel_wishlist__c>) Trigger.new;
        this.oldItemMap = (Map<Id, cel_wishlist__c>) Trigger.oldMap;
    }
    public override String getHandlerName() {
        return 'CEL_WishlistTriggerHandler';
    }
    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        Map<Id, Account> mapAccounts = getMapAccounts();
        for (cel_wishlist__c bWish : newItems) {
            if (mapAccounts.size() > 0) {
                bWish.cel_ms_tracking__c = mapAccounts.get(bWish.cel_customer__c).cel_customer_main_store__c;
                bWish.cel_msa_tracking__c = mapAccounts.get(bWish.cel_customer__c).cel_main_SA__c;
                bWish.cel_segmentation_tracking__c = mapAccounts.get(bWish.cel_customer__c).cel_segmentation__c;
                bWish.cel_local_tourist_tracking__c = mapAccounts.get(bWish.cel_customer__c).cel_local_customer__c;
            }
        }
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        set<id> AccountIds = new Set<Id>();
        for (cel_wishlist__c bWish : newItems) {
            if (bWish.cel_customer__c != null && bWish.cel_shared_date__c != null) {
                AccountIds.add(bWish.cel_customer__c);
            }
        }
        if (AccountIds.size() > 0) {
            updateLastOutreach_LastInteractionDate(AccountIds, newItems);
        }
    }

    /**
     * Trigger handle on After update
     */
    public override void afterUpdate() {
        set<id> AccountIds = new Set<Id>();

        for (cel_wishlist__c bWish : newItems) {
            if (
                bWish.cel_customer__c != null &&
                ((oldItemMap.get(bWish.ID).cel_shared__c != true && bWish.cel_shared__c == true) ||
                oldItemMap.get(bWish.ID).cel_shared_date__c != bWish.cel_shared_date__c)
            ) {
                AccountIds.add(bWish.cel_customer__c);
            }
        }
        if (AccountIds.size() > 0) {
            updateLastOutreach_LastInteractionDate(AccountIds, newItems);
        }
    }

    /**
     * get mapAccounts for beforeInsert
     */
    private Map<id, Account> getMapAccounts() {
        Set<String> setAccountsId = new Set<String>();
        for (cel_wishlist__c aWhish : newItems) {
            if (aWhish.cel_customer__c != null) {
                setAccountsId.add(aWhish.cel_customer__c);
            }
        }
        return new Map<id, Account>(
            [
                SELECT id, cel_customer_main_store__c, cel_segmentation__c, cel_local_customer__c, cel_last_outreach_date__c, cel_main_SA__c
                FROM account
                WHERE id IN :setAccountsId
            ]
        );
    }
    /**
     * updateLastOutreach_LastInteractionDate : Update last Outreach date and last interaction date
     * @param {Set<Id>} accountIds
     * @param {List<cel_wishlist__c>} wishlists
     */
    public static void updateLastOutreach_LastInteractionDate(Set<Id> accountIds, List<cel_wishlist__c> wishlists) {
        Map<Id, Account> accountsListToUpdate = new Map<Id, Account>();
        Map<id, Account> accounts = new Map<id, Account>(
            [SELECT id, cel_Last_interaction_Date__c, cel_last_outreach_date__c FROM account WHERE id IN :accountIds]
        );
        for (cel_wishlist__c bWish : wishlists) {
            Account aAccount = accounts.get(bWish.cel_customer__c);
            if (aAccount != null) {
                if (bWish.cel_shared__c == true) {
                    CEL_Utils.checkDate(aAccount, bWish.cel_shared_date__c, 'cel_last_outreach_date__c', accountsListToUpdate);
                }
            }
        }

        if (accountsListToUpdate.size() > 0) {
            ObjectUtilDuplicated.UpdateComingFromInsert = true;
            CEL_Utils.updateLastOutreachDate(accountsListToUpdate);
        }
    }
}