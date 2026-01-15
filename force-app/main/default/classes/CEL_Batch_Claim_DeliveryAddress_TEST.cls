@isTest
public with sharing class CEL_Batch_Claim_DeliveryAddress_TEST {
    @testsetup
    static void testSetup() {
        List<Account> accounts = new List<Account>();
        List<Case> claims = new List<Case>();
        Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
        insert aContact;

        Profile repaircenter = [SELECT id, name FROM profile WHERE name = 'Repair Center' LIMIT 1];
        User u = new User(
            alias = 'test123',
            email = 'test12345@celine.fr',
            cel_UserCube_ID__c = 'test25',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            ProfileId = repaircenter.id,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test123',
            cel_CEGID_Retail_User_Code__c = 'USER9.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = aContact.id
        );
        insert u;
        Account anAccountRC2 = new Account(
            OwnerId = u.Id,
            Name = 'RC xxx 2',
            RecordTypeID = CEL_Constants.RCRecordType,
            cel_ext_store_id__c = 'RCCA001',
            AccountSource = 'RCU',
            cel_Seamless_App__c = 'CTS',
            cel_addr_1_country__c = 'MYS'
        );
        insert anAccountRC2;
        Account anAccountRC1 = new Account(
            OwnerId = u.Id,
            Name = 'RC xxx 1',
            RecordTypeID = CEL_Constants.RCRecordType,
            cel_ext_store_id__c = 'RCAU001',
            AccountSource = 'RCU',
            cel_Seamless_App__c = 'CTS',
            cel_addr_1_country__c = 'MYS',
            cel_asq_office_store_code__c = anAccountRC2.id
        );
        insert anAccountRC1;
        Product2 product = new Product2(Name = 'lunettes');
        insert product;
        Case claim1 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = anAccountRC1.Id,
            cel_ccare_spare_part_destination__c = 'STE',
            cel_ccare_repair_center_location__c = 'RCCA002',
            cel_rc_location_sp_final_destination__c = 'RCCA002'
        );
        Case claim2 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = anAccountRC1.Id,
            cel_ccare_spare_part_destination__c = 'ASQ',
            cel_ccare_repair_center_location__c = 'RCCA002',
            cel_rc_location_sp_final_destination__c = 'RCCA002'
        );
        Case claim3 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = anAccountRC1.Id,
            cel_ccare_spare_part_destination__c = 'RCR',
            cel_rc_location_sp_final_destination__c = 'RCCA001',
            cel_ccare_repair_center_location__c = 'RCCA001'
        );
        Case claim4 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = anAccountRC1.Id,
            cel_ccare_spare_part_destination__c = 'RCR',
            cel_rc_location_sp_final_destination__c = 'RCAU001',
            cel_ccare_repair_center_location__c = 'RCCA001'
        );
        Case claim5 = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLSPS',
            cel_ccare_claim_source__c = anAccountRC1.Id,
            cel_ccare_spare_part_destination__c = 'RCR',
            cel_rc_location_sp_final_destination__c = 'RCCN006',
            cel_ccare_repair_center_location__c = 'RCCN006'
        );
        claims.add(claim1);
        claims.add(claim2);
        claims.add(claim3);
        claims.add(claim4);
        claims.add(claim5);
        insert claims;
    }

    @istest
    static void TestBatchWithoutStores() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Claim_DeliveryAddress());
        Test.stopTest();
        Case claim1 = [SELECT id, cel_ccare_claim_source__c, cel_final_delivery_addr__c FROM Case WHERE cel_ccare_spare_part_destination__c = 'STE'];
        Case claim2 = [SELECT id, cel_final_delivery_addr__c FROM Case WHERE cel_ccare_spare_part_destination__c = 'ASQ'];
        Case claim3 = [
            SELECT id, cel_final_delivery_addr__c
            FROM Case
            WHERE cel_ccare_spare_part_destination__c = 'RCR' AND cel_rc_location_sp_final_destination__c = 'RCCA001'
        ];
        Case claim4 = [
            SELECT id, cel_final_delivery_addr__c
            FROM Case
            WHERE cel_ccare_spare_part_destination__c = 'RCR' AND cel_rc_location_sp_final_destination__c = 'RCAU001'
        ];
        Case claim5 = [
            SELECT id, cel_final_delivery_addr__c
            FROM Case
            WHERE cel_ccare_spare_part_destination__c = 'RCR' AND cel_rc_location_sp_final_destination__c = 'RCCN006'
        ];
        Account anAccount1 = [SELECT Id, cel_asq_office_store_code__c FROM Account WHERE Name = 'RC xxx 1'];
        Account anAccount2 = [SELECT Id FROM Account WHERE Name = 'RC xxx 2'];
        System.assertEquals(
            claim1.cel_ccare_claim_source__c,
            claim1.cel_final_delivery_addr__c,
            'claim 1 : cel_final_delivery_addr__c should have same value as cel_ccare_claim_source__c !'
        );
        System.assertEquals(
            anAccount1.cel_asq_office_store_code__c,
            claim2.cel_final_delivery_addr__c,
            'claim 2 : cel_final_delivery_addr__c should have same value as cel_asq_office_store_code__c !!'
        );
        System.assertEquals(
            anAccount2.Id,
            claim3.cel_final_delivery_addr__c,
            'claim 3 : cel_final_delivery_addr__c should have same value as acc2 id !!!'
        );
        System.assertEquals(null, claim4.cel_final_delivery_addr__c, 'claim 4 : cel_final_delivery_addr__c should have a value !!!!');
        System.assertEquals(
            null,
            claim5.cel_final_delivery_addr__c,
            'claim  : restricted location value , cel_final_delivery_addr__c should be empty !!!!!'
        );
    }

    @istest
    static void TestBatchWithLocations() {
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Claim_DeliveryAddress(new List<String>{ 'RCCA001', 'RCCA002' }));
        Test.stopTest();
        Case claim1 = [SELECT id, cel_ccare_claim_source__c, cel_final_delivery_addr__c FROM Case WHERE cel_ccare_spare_part_destination__c = 'STE'];
        Case claim2 = [SELECT id, cel_final_delivery_addr__c FROM Case WHERE cel_ccare_spare_part_destination__c = 'ASQ'];
        Case claim3 = [
            SELECT id, cel_final_delivery_addr__c
            FROM Case
            WHERE cel_ccare_spare_part_destination__c = 'RCR' AND cel_rc_location_sp_final_destination__c = 'RCCA001'
        ];
        Case claim4 = [
            SELECT id, cel_final_delivery_addr__c
            FROM Case
            WHERE cel_ccare_spare_part_destination__c = 'RCR' AND cel_rc_location_sp_final_destination__c = 'RCAU001'
        ];
        Case claim5 = [
            SELECT id, cel_final_delivery_addr__c
            FROM Case
            WHERE cel_ccare_spare_part_destination__c = 'RCR' AND cel_rc_location_sp_final_destination__c = 'RCCN006'
        ];
        Account anAccount1 = [SELECT Id, cel_asq_office_store_code__c FROM Account WHERE Name = 'RC xxx 1'];
        Account anAccount2 = [SELECT Id FROM Account WHERE Name = 'RC xxx 2'];
        System.assertEquals(
            claim1.cel_ccare_claim_source__c,
            claim1.cel_final_delivery_addr__c,
            'claim 1 : cel_final_delivery_addr__c should have same value as cel_ccare_claim_source__c !'
        );
        System.assertEquals(
            anAccount1.cel_asq_office_store_code__c,
            claim2.cel_final_delivery_addr__c,
            'claim 2 : cel_final_delivery_addr__c should have same value as cel_asq_office_store_code__c !!'
        );
        System.assertEquals(
            anAccount2.Id,
            claim3.cel_final_delivery_addr__c,
            'claim 3 : cel_final_delivery_addr__c should have same value as acc2 id !!!'
        );
        System.assertEquals(null, claim4.cel_final_delivery_addr__c, 'claim 4 : cel_final_delivery_addr__c should have a value !!!!');
        System.assertEquals(
            null,
            claim5.cel_final_delivery_addr__c,
            'claim  : forbedden location value , cel_final_delivery_addr__c should be empty !!!!!'
        );
    }
}