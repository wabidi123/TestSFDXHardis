public class CEL_WishlistLineTriggerHandler extends TriggerHandler {
    private List<cel_wishlist_line__c> newItems;
    private List<cel_wishlist_line__c> oldItems;

    public CEL_WishlistLineTriggerHandler() {
        this.newItems = (List<cel_wishlist_line__c>) Trigger.new;
        this.oldItems = (List<cel_wishlist_line__c>) Trigger.old;
    }

    public override String getHandlerName() {
        return 'CEL_WishlistLineTriggerHandler';
    }

    public override void beforeInsert() {
        List<String> ProductList = new List<String>();
        Map<String, id> mapProduct = new Map<String, id>();
        for (cel_wishlist_line__c wls : newItems) {
            if (wls.cel_SKU_SEA__c != null) {
                ProductList.add(wls.cel_SKU_SEA__c);
            }
        }
        List<Product2> products = [SELECT id, cel_id_sku__c FROM product2 WHERE cel_id_sku__c IN :ProductList];
        for (Product2 aProduct : products) {
            mapProduct.put(aProduct.cel_id_sku__c, aProduct.id);
        }

        for (cel_wishlist_line__c wls : newItems) {
            if (mapProduct.get(wls.cel_SKU_SEA__c) != null) {
                wls.cel_product__c = mapProduct.get(wls.cel_SKU_SEA__c);
            } else {
                wls.cel_product__c = null;
            }
        }
    }

    public override void afterInsert() {
        set<cel_wishlist__c> WishListToUpdate = new Set<cel_wishlist__c>();
        Set<id> WishListIDS = new Set<id>();
        for (cel_wishlist_line__c wl : newItems) {
            WishListIDS.add(wl.cel_related_wishlist__c);
        }
        Map<id, cel_wishlist__c> MapWhishList = new Map<id, cel_wishlist__c>(
            [SELECT id, cel_Last_Modified_Date__c FROM cel_wishlist__c WHERE id IN :WishListIDS]
        );
        if (MapWhishList.size() > 0) {
            for (cel_wishlist_line__c whl : newItems) {
                if (MapWhishList.get(whl.cel_related_wishlist__c) != null) {
                    cel_wishlist__c wltp = MapWhishList.get(whl.cel_related_wishlist__c);
                    wltp.cel_Last_Modified_Date__c = whl.LastModifiedDate.date();
                    WishListToUpdate.add(wltp);
                }
            }
        }
        if (WishListToUpdate.size() > 0) {
            update new List<cel_wishlist__c>(WishListToUpdate);
        }
    }

    public override void beforeUpdate() {
        List<String> ProductList = new List<String>();
        for (cel_wishlist_line__c wls : newItems) {
            if (wls.cel_SKU_SEA__c != null) {
                ProductList.add(wls.cel_SKU_SEA__c);
            }
        }
        List<Product2> products = [SELECT id, cel_id_sku__c FROM product2 WHERE cel_id_sku__c IN :ProductList];
        Map<String, id> mapProduct = new Map<String, id>();
        for (Product2 aProduct : products) {
            mapProduct.put(aProduct.cel_id_sku__c, aProduct.id);
        }

        for (cel_wishlist_line__c wls : newItems) {
            if (mapProduct.get(wls.cel_SKU_SEA__c) != null) {
                wls.cel_product__c = mapProduct.get(wls.cel_SKU_SEA__c);
            } else {
                wls.cel_product__c = null;
            }
        }
    }

    public override void afterUpdate() {
        set<cel_wishlist__c> WishListToUpdate = new Set<cel_wishlist__c>();
        Set<id> WishListIDS = new Set<id>();
        for (cel_wishlist_line__c wl : newItems) {
            WishListIDS.add(wl.cel_related_wishlist__c);
        }
        Map<id, cel_wishlist__c> MapWhishList = new Map<id, cel_wishlist__c>(
            [SELECT id, cel_Last_Modified_Date__c FROM cel_wishlist__c WHERE id IN :WishListIDS]
        );

        if (MapWhishList.size() > 0) {
            for (cel_wishlist_line__c whl : newItems) {
                if (MapWhishList.get(whl.cel_related_wishlist__c) != null) {
                    cel_wishlist__c wltp = MapWhishList.get(whl.cel_related_wishlist__c);
                    wltp.cel_Last_Modified_Date__c = whl.LastModifiedDate.date();
                    WishListToUpdate.add(wltp);
                }
            }
        }

        if (WishListToUpdate.size() > 0) {
            update new List<cel_wishlist__c>(WishListToUpdate);
        }
    }

    public override void beforeDelete() {
        set<cel_wishlist__c> WishListToUpdate = new Set<cel_wishlist__c>();
        Set<id> WishListIDS = new Set<id>();
        for (cel_wishlist_line__c wl : oldItems) {
            WishListIDS.add(wl.cel_related_wishlist__c);
        }
        Map<id, cel_wishlist__c> MapWhishList = new Map<id, cel_wishlist__c>(
            [SELECT id, cel_Last_Modified_Date__c FROM cel_wishlist__c WHERE id IN :WishListIDS]
        );

        if (MapWhishList.size() > 0) {
            for (cel_wishlist_line__c whl : oldItems) {
                if (MapWhishList.get(whl.cel_related_wishlist__c) != null) {
                    cel_wishlist__c wltp = MapWhishList.get(whl.cel_related_wishlist__c);
                    wltp.cel_Last_Modified_Date__c = Date.Today();
                    WishListToUpdate.add(wltp);
                }
            }
        }
        if (WishListToUpdate.size() > 0) {
            update new List<cel_wishlist__c>(WishListToUpdate);
        }
    }
}