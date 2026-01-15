@isTest
private class CEL_Batch_Purge_RecommendedProduct_Test {

    @TestSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);

        System.runAs(owner) {
            List<cel_recommended_product__c> recosList = new List<cel_recommended_product__c>();

            Account account = new Account(
                FirstName = 'Customer',
                LastName = 'test',
                RecordTypeID = CEL_Constants.peronAccountRtID
            );
            insert account;

            cel_recommended_product__c aRecomend = new cel_recommended_product__c(
                cel_category__c = 'SHOES',
                cel_client__c = account.id,
                cel_external_Id__c = 'RP001',
                cel_product_macro_activity__c = 'RTW',
                cel_product_rank__c = 1,
                cel_recommendation_probability__c = 0.1,
                cel_source_algo__c = 'style_clustering_xsell_rtw',
                cel_recommended_product__c = '2Y321052H.24NO'
            );
            cel_recommended_product__c aRecomend2 = new cel_recommended_product__c(
                cel_category__c = 'SHOES',
                cel_client__c = account.id,
                cel_external_Id__c = 'RP002',
                cel_product_macro_activity__c = 'RTW',
                cel_product_rank__c = 1,
                cel_recommendation_probability__c = 0.1,
                cel_source_algo__c = 'style_clustering_xsell_rtw',
                cel_recommended_product__c = '2Y321052H.24NO'
            );
            cel_recommended_product__c aRecomend3 = new cel_recommended_product__c(
                cel_category__c = 'SHOES',
                cel_client__c = account.id,
                cel_external_Id__c = 'RP003',
                cel_product_macro_activity__c = 'RTW',
                cel_product_rank__c = 1,
                cel_recommendation_probability__c = 0.1,
                cel_source_algo__c = 'be_a_stylist',
                cel_recommended_product__c = '2Y321052H.24NO'
            );
            recosList.add(aRecomend);
            recosList.add(aRecomend2);
            recosList.add(aRecomend3);
            insert recosList;
        }
    }

    @isTest
    static void batchTestMethod() {
        Date datePurge = Date.today();

        Test.startTest();
        Database.executeBatch(new CEL_Batch_Purge_RecommendedProduct(datePurge, 3));
        Test.stopTest();

        Integer remainingProductsToPurge = [
            SELECT COUNT()
            FROM cel_recommended_product__c
            WHERE DAY_ONLY(LastModifiedDate) <= :datePurge
        ];

        System.assertEquals(0, remainingProductsToPurge, 'TheRecommended Products must be deleted.');
    }
}