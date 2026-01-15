@istest
public class CEL_WishlistLineTriggerHandler_Test {
    public static ID salesMovementRtID = CEL_Constants.salesMovementRtID;
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Product2> listP = new List<Product2>();
            List<cel_wishlist__c> listWishs = new List<cel_wishlist__c>();
            List<cel_wishlist_line__c> listWishLine = new List<cel_wishlist_line__c>();
            List<product2> products = new List<product2>();
            product2 pr1 = new product2(Name = 'p1', cel_id_sku__c = '111');
            product2 pr2 = new product2(Name = 'p2', cel_id_sku__c = '222');
            products.add(pr1);
            products.add(pr2);
            insert products;
            Account testStore = new Account(
                RecordTypeId = CEL_Constants.storeRtID, 
                name = 'YTS01',
                cel_store_code_Y2__c = 'YTS01'
            );
            insert testStore;
            Account testAccount = new Account(
                LastName = 'Test',
                cel_ext_account_id__c = 'b',
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_customer_main_store__c ='YTS01' 
            );
            insert testAccount;
            cel_wishlist__c testWishlist = new cel_wishlist__c(
                cel_whishlist_name__c = 'testWishlist', 
                cel_customer__c = testAccount.Id
            );
            cel_wishlist__c wishlist = new cel_wishlist__c(cel_whishlist_name__c = 'wishlist', cel_customer__c =testAccount.Id);
            cel_wishlist__c wishlist1 = new cel_wishlist__c(cel_whishlist_name__c = 'wishlist1', cel_customer__c =testAccount.Id);
            listWishs.add(wishlist);
            listWishs.add(wishlist1);
            listWishs.add(testWishlist);
            insert listWishs;
            cel_wishlist_line__c wsline1 = new cel_wishlist_line__c(cel_SKU_SEA__c = '111', cel_related_wishlist__c = wishlist.id);
            cel_wishlist_line__c wsline2 = new cel_wishlist_line__c(cel_SKU_SEA__c = '555', cel_related_wishlist__c = wishlist1.id);
            cel_wishlist_line__c testwsline1 = new cel_wishlist_line__c(
                cel_SKU_SEA__c = '111', 
                cel_related_wishlist__c = testWishlist.id
            );
            cel_wishlist_line__c testwsline2 = new cel_wishlist_line__c(
                cel_SKU_SEA__c = '222', 
                cel_related_wishlist__c = testWishlist.id
            );
            listWishLine.add(wsline1);
            listWishLine.add(wsline2);
            listWishLine.add(testwsline1);
            listWishLine.add(testwsline2);
            insert listWishLine;
        }
    }
    @isTest
    static void testInsertData() {
        List<Product2> listP = [SELECT id FROM Product2];
        List<cel_wishlist__c> listWish = [SELECT id FROM cel_wishlist__c WHERE cel_whishlist_name__c = 'wishlist'];
        List<cel_wishlist_line__c> listWishLine = [SELECT id FROM cel_wishlist_line__c];
        System.assertEquals(2, listP.size(), 'Size of products list should be 2 !!!');
        System.assertEquals(1, listWish.size(), 'Size of wishlists should 1 !!!');
        System.assertEquals(4, listWishLine.size(), 'Size of wishlist line should be 4 !!!');
    }
    @isTest
    static void testBeforeInsert() {
        Product2 pr1 = [SELECT Id, cel_id_sku__c FROM Product2 LIMIT 1];
        cel_wishlist_line__c Wishlist1 = [SELECT id, cel_product__c FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '111' LIMIT 1];
        cel_wishlist_line__c Wishlist2 = [SELECT id, cel_product__c FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '555' LIMIT 1];
        System.assertEquals(null, Wishlist2.cel_product__c, 'cel_product should be null !!!');
        System.assertEquals(pr1.Id, Wishlist1.cel_product__c, 'cel_product should be equal to product id !!!');
    }
    @isTest
    static void testAfterInsert() {
        test.startTest();
        cel_wishlist__c listWish = [SELECT id, cel_Last_Modified_Date__c FROM cel_wishlist__c WHERE cel_whishlist_name__c = 'wishlist' LIMIT 1];
        cel_wishlist_line__c Wishlist1 = [SELECT id, LastModifiedDate FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '111' LIMIT 1];
        System.assertEquals(listWish.cel_Last_Modified_Date__c, Wishlist1.LastModifiedDate.Date(), 'Both dates should be equal !!!');
	        
        Account teStore = [ SELECT id, name, cel_store_code_Y2__c From Account WHERE cel_store_code_Y2__c ='YTS01'];
        Account teAccount = [ SELECT id, cel_ext_account_id__c FROM Account WHERE cel_ext_account_id__c = 'b'];
        product2 pro = [SELECT id, Name, cel_id_sku__c FROM product2 WHERE Name = 'p1' AND cel_id_sku__c = '111'];
        product2 pro2 = [SELECT id, Name, cel_id_sku__c FROM product2 WHERE Name = 'p2' AND cel_id_sku__c = '222'];
        cel_Transaction__c testTransaction = new cel_Transaction__c(
                cel_AccountId__c = teAccount.Id,
                cel_store__c = teStore.Id,
                cel_transaction_accounting_date__c = Date.today(),
                recordTypeId = salesMovementRtID
        );
        insert testTransaction;
        cel_Transaction_Line__c line = new cel_Transaction_Line__c(
            cel_transaction__c = testTransaction.Id,
            cel_Product2Id__c = pro.Id,
            cel_net_value_local_tax_inc_eur__c = 100
        );
        insert line;
        cel_Transaction_Line__c line2 = new cel_Transaction_Line__c(
            cel_transaction__c = testTransaction.Id,
            cel_Product2Id__c = pro2.Id,
            cel_net_value_local_tax_inc_eur__c = 200
        );
        insert line2;
        System.debug('hello '+testTransaction.cel_Total_Net_Value_local_tax_inc_EUR__c );
        test.stopTest();
        cel_wishlist__c tewishlist = [ SELECT id, cel_whishlist_name__c,cel_ms_tracking__c,cel_customer__c,cel_total_related_wishlist_lines__c 
        FROM cel_wishlist__c
        WHERE cel_whishlist_name__c = 'testWishlist' AND cel_customer__c =: teAccount.Id AND cel_ms_tracking__c ='YTS01' ];
       
        cel_wishlist_line__c tewsline = [SELECT id, cel_SKU_SEA__c,cel_related_wishlist__c, cel_wishlist_line_turnover__c, cel_related_wishlist__r.cel_ms_tracking__c,cel_related_wishlist__r.cel_customer__c
        FROM cel_wishlist_line__c 
        WHERE  cel_SKU_SEA__c = '111' AND cel_related_wishlist__c =: tewishlist.id];
        
        cel_wishlist_line__c tewsline2 = [SELECT id, cel_SKU_SEA__c,cel_related_wishlist__c, cel_wishlist_line_turnover__c, cel_related_wishlist__r.cel_ms_tracking__c,cel_related_wishlist__r.cel_customer__c
        FROM cel_wishlist_line__c
        WHERE  cel_SKU_SEA__c = '222' AND cel_related_wishlist__c =: tewishlist.id];
        
        cel_Transaction__c trantest = [SELECT id, cel_AccountId__c,cel_Total_Net_Value_local_tax_inc_EUR__c FROM  cel_Transaction__c WHERE cel_AccountId__c =:teAccount.Id ];
        
        cel_Transaction_Line__c tltest = [SELECT cel_transaction__r.cel_AccountId__c, cel_transaction__c, cel_transaction_record_type__c ,cel_id_sku__c, cel_customer_ID__c, cel_store_name__c, cel_net_value_local_tax_inc_eur__c
        FROM cel_Transaction_Line__c
        WHERE cel_net_value_local_tax_inc_eur__c =100  AND cel_transaction__c =:trantest.Id ];
        
        cel_Transaction_Line__c tltest2 = [SELECT cel_transaction__r.cel_AccountId__c, cel_transaction__c, cel_transaction_record_type__c ,cel_id_sku__c, cel_customer_ID__c, cel_store_name__c, cel_net_value_local_tax_inc_eur__c
        FROM cel_Transaction_Line__c
        WHERE cel_net_value_local_tax_inc_eur__c =200  AND cel_transaction__c =:trantest.Id ];
       
		System.assertEquals(tltest.cel_net_value_local_tax_inc_eur__c, tewsline.cel_wishlist_line_turnover__c,'The first wishlist line turnover should be 100');
        System.assertEquals(tltest2.cel_net_value_local_tax_inc_eur__c, tewsline2.cel_wishlist_line_turnover__c,'The second wishlist line turnover should be 200');
        System.assertEquals(trantest.cel_Total_Net_Value_local_tax_inc_EUR__c, tewishlist.cel_total_related_wishlist_lines__c,'The total of the transaction and wishlist line must equal');


    }
    @isTest
    static void testBeforeUpdate() {
        Test.startTest();
        cel_wishlist_line__c Wishlist1 = [SELECT id, cel_is_liked__c FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '111' LIMIT 1];
        Wishlist1.cel_is_liked__c = true;
        update Wishlist1;
        Test.stopTest();
        Product2 pr1 = [SELECT Id, cel_id_sku__c FROM Product2 LIMIT 1];
        cel_wishlist_line__c Wishlist2 = [SELECT id, cel_product__c FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '111' LIMIT 1];
        System.assertEquals(pr1.Id, Wishlist2.cel_product__c, 'cel_product should be equal to product id !!!');
    }
    @isTest
    static void testAfterUpdate() {
        Test.startTest();
        cel_wishlist_line__c Wishlist1 = [SELECT id, cel_is_liked__c FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '111' LIMIT 1];
        Wishlist1.cel_is_liked__c = true;
        update Wishlist1;
        Test.stopTest();
        cel_wishlist__c listWish = [SELECT id, cel_Last_Modified_Date__c FROM cel_wishlist__c WHERE cel_whishlist_name__c = 'wishlist' LIMIT 1];
        cel_wishlist_line__c Wishlist2 = [SELECT id, LastModifiedDate FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '111' LIMIT 1];
        System.assertEquals(listWish.cel_Last_Modified_Date__c, Wishlist2.LastModifiedDate.Date(), 'Both dates should be equal !!!');
    }
    @isTest
    static void testBeforeDelete() {
        Test.startTest();
        cel_wishlist_line__c Wishlist1 = [SELECT id, cel_is_liked__c FROM cel_wishlist_line__c WHERE cel_SKU_SEA__c = '111' LIMIT 1];
        delete Wishlist1;
        Test.stopTest();
        cel_wishlist__c listWish = [SELECT id, cel_Last_Modified_Date__c FROM cel_wishlist__c WHERE cel_whishlist_name__c = 'wishlist' LIMIT 1];
        System.assertEquals(listWish.cel_Last_Modified_Date__c, Date.today(), 'Wishlist last modified date should be equal to today date !!!');
    }
}