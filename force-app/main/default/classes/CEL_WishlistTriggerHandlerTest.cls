@isTest
public with sharing class CEL_WishlistTriggerHandlerTest {
    @testSetup
    static void setupData() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Contact aContact = new Contact(LastName = 'test');
            insert aContact;
            Account aAccount = new Account(
                Name = 'test',
                cel_customer_main_store__c = 'AE002',
                cel_main_SA__c = aContact.id,
                cel_segmentation__c = 'VVIC'
            );

            insert aAccount;
        }
    }

    @istest
    public static void onInsertTest() {
        Account a = [SELECT id, cel_customer_main_store__c, cel_main_SA__c, cel_last_outreach_date__c FROM account WHERE name = 'test' LIMIT 1];
        cel_wishlist__c wl = new cel_wishlist__c();
        wl.cel_customer__c = a.id;
        wl.cel_shared__c = true;
        wl.cel_shared_date__c = Date.today().addDays(+4);
        Test.startTest();
        insert wl;
        Test.stopTest();
        cel_wishlist__c wishl = [
            SELECT id, cel_customer__c, cel_ms_tracking__c, cel_msa_tracking__c, cel_segmentation_tracking__c, cel_shared_date__c
            FROM cel_wishlist__c
            WHERE cel_customer__c = :a.id
        ];
        Account a2 = [
            SELECT id, cel_customer_main_store__c, cel_main_SA__c, cel_last_outreach_date__c, cel_Last_interaction_Date__c
            FROM account
            WHERE name = 'test'
            LIMIT 1
        ];
        System.assertEquals(a2.cel_last_outreach_date__c, wishl.cel_shared_date__c, 'Last outreach date must be equal to Shared Date of Whishlist');
        System.assertEquals(a.cel_customer_main_store__c, wishl.cel_ms_tracking__c, 'Diffrent Tracking Main store');
        System.assertNotEquals(null, wishl.cel_msa_tracking__c, 'Diffrent Tracking SA Main store');
        System.assertEquals('VVIC', wishl.cel_segmentation_tracking__c, 'Diffrent Tracking Segmentation');
    }
    @istest
    public static void onUpdateTest() {
        Account a = [SELECT id, cel_customer_main_store__c, cel_main_SA__c, cel_last_outreach_date__c FROM account WHERE name = 'test' LIMIT 1];
        cel_wishlist__c wl = new cel_wishlist__c();
        wl.cel_customer__c = a.id;
        wl.cel_shared__c = true;
        wl.cel_shared_date__c = Date.today().addDays(+4);
        insert wl;
        wl.cel_shared_date__c = Date.today().addDays(+7);
        Test.startTest();
        update wl;
        Test.stopTest();
        cel_wishlist__c wishl = [
            SELECT id, cel_customer__c, cel_ms_tracking__c, cel_msa_tracking__c, cel_segmentation_tracking__c, cel_shared_date__c
            FROM cel_wishlist__c
            WHERE cel_customer__c = :a.id
        ];
        Account a2 = [
            SELECT id, cel_customer_main_store__c, cel_main_SA__c, cel_last_outreach_date__c, cel_Last_interaction_Date__c
            FROM account
            WHERE name = 'test'
            LIMIT 1
        ];
        System.assertEquals(a2.cel_last_outreach_date__c, wishl.cel_shared_date__c, 'Last outreach date must be equal to Shared Date of Whishlist');
    }
}