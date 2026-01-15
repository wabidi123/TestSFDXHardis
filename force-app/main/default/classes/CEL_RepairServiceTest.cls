@isTest
public with sharing class CEL_RepairServiceTest {
    @TestSetup
    static public void CreateTestData() {
        List<cel_repair_list__c> repairList = new List<cel_repair_list__c>();
        cel_repair_list__c rsActivity = new cel_repair_list__c(cel_code__c = '1', cel_type__c = 'AT', Name = 'LEATHER GOODS');
        repairList.add(rsActivity);
        cel_repair_list__c rsSubActivity = new cel_repair_list__c(cel_code__c = '11', cel_type__c = 'ST', Name = 'BAGS');
        repairList.add(rsSubActivity);
        cel_repair_list__c rsDP = new cel_repair_list__c(cel_code__c = '111ORN1', cel_type__c = 'DP', Name = 'ORNAMENTS');
        repairList.add(rsDP);
        cel_repair_list__c rsRS = new cel_repair_list__c(cel_code__c = '111ORN1TUD1', cel_type__c = 'RS', Name = 'REATTACH/REPLACE STUD');
        repairList.add(rsRS);
        cel_repair_list__c rsDT = new cel_repair_list__c(cel_code__c = '111ORN1TUD1MET6', cel_type__c = 'DT', Name = 'METAL PART ISSUE');
        repairList.add(rsDT);
        cel_repair_list__c rsDD = new cel_repair_list__c(cel_code__c = '111ORN1TUD1MET6PAD1', cel_type__c = 'DD', Name = 'PADLOCK - BROKEN');
        repairList.add(rsDD);
        insert repairList;

        List<cel_repair_service_price__c> repairListPrices = new List<cel_repair_service_price__c>();
        cel_repair_service_price__c rsPriceEUR = new cel_repair_service_price__c(
            CurrencyIsoCode = 'EUR',
            cel_price__c = 100,
            cel_repair_list__c = rsRS.Id
        );
        repairListPrices.add(rsPriceEUR);
        cel_repair_service_price__c rsPriceAUD = new cel_repair_service_price__c(
            CurrencyIsoCode = 'AUD',
            cel_price__c = 100,
            cel_repair_list__c = rsRS.Id
        );
        repairListPrices.add(rsPriceAUD);
        insert repairListPrices;

        List<cel_repair_service_translation__c> repairListTrans = new List<cel_repair_service_translation__c>();
        cel_repair_service_translation__c rsTransFR = new cel_repair_service_translation__c(
            cel_label__c = 'MAROQUINERIE',
            cel_language__c = 'FR',
            cel_code__c = 'TRANS_LG'
        );
        repairListTrans.add(rsTransFR);
        cel_repair_service_translation__c rsTransGER = new cel_repair_service_translation__c(
            cel_label__c = 'LEDERWAREN',
            cel_language__c = 'DE',
            cel_code__c = 'TRANS_LG'
        );
        repairListTrans.add(rsTransGER);
        insert repairListTrans;

        List<cel_repair_service_trans_assignation__c> repairListTransAss = new List<cel_repair_service_trans_assignation__c>();
        cel_repair_service_trans_assignation__c rsTransAssignation1 = new cel_repair_service_trans_assignation__c(
            cel_repair_service_translation__c = rsTransFR.Id,
            cel_repair_list__c = rsActivity.Id
        );
        repairListTransAss.add(rsTransAssignation1);
        cel_repair_service_trans_assignation__c rsTransAssignation2 = new cel_repair_service_trans_assignation__c(
            cel_repair_service_translation__c = rsTransGER.Id,
            cel_repair_list__c = rsActivity.Id
        );
        repairListTransAss.add(rsTransAssignation2);
        insert repairListTransAss;
    }

    @isTest
    static void testAfterInsert() {
        Test.startTest();
        List<cel_repair_service_price__c> rsPrices = [
            SELECT id, CurrencyIsoCode, cel_price__c, cel_code__c, cel_external_id__c
            FROM cel_repair_service_price__c
        ];
        List<cel_repair_service_translation__c> rsTrans = [
            SELECT id, cel_label__c, cel_language__c, cel_code__c, cel_external_id__c
            FROM cel_repair_service_translation__c
        ];
        Test.stopTest();
        System.assertEquals(2, rsPrices.size(), 'rsPrices size should be 2 !!!');
        System.assertEquals(2, rsTrans.size(), 'rsTrans size should be 2 !!!');
    }

    @isTest
    static void testAfterUpdate() {
        Test.startTest();
        cel_repair_service_price__c rsPrice = [
            SELECT id, CurrencyIsoCode, cel_price__c, cel_code__c, cel_external_id__c
            FROM cel_repair_service_price__c
            WHERE CurrencyIsoCode = 'EUR'
        ];
        rsPrice.CurrencyIsoCode = 'CAD';
        update rsPrice;
        rsPrice = [SELECT id, CurrencyIsoCode, cel_price__c, cel_code__c, cel_external_id__c FROM cel_repair_service_price__c WHERE id = :rsPrice.Id];

        cel_repair_service_translation__c rsTrans = [
            SELECT id, cel_label__c, cel_language__c, cel_code__c, cel_external_id__c
            FROM cel_repair_service_translation__c
            WHERE cel_language__c = 'FR'
        ];
        rsTrans.cel_language__c = 'JA';
        update rsTrans;
        rsTrans = [
            SELECT id, cel_label__c, cel_language__c, cel_code__c, cel_external_id__c
            FROM cel_repair_service_translation__c
            WHERE id = :rsTrans.Id
        ];

        Test.stopTest();
        System.assertEquals(
            String.join(new List<String>{ rsTrans.cel_code__c, 'JA' }, '_'),
            rsTrans.cel_external_id__c,
            'rsTrans.cel_external_id__c mismatch'
        );
        System.assertEquals(
            String.join(new List<String>{ rsPrice.cel_code__c, 'CAD' }, '_'),
            rsPrice.cel_external_id__c,
            'rsPrice.cel_external_id__c mismatch'
        );
    }
}