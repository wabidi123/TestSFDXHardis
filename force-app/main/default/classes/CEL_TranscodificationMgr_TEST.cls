@isTest
public class CEL_TranscodificationMgr_TEST {
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<cel_transcodification__c> lst = new List<cel_transcodification__c>();
            cel_transcodification__c transco_1 = new cel_transcodification__c(Name = 'Transco1');
            cel_transcodification__c transco_2 = new cel_transcodification__c(Name = 'Transco2');
            cel_transcodification__c transco_3 = new cel_transcodification__c(Name = 'Transco3');

            lst.add(transco_1);
            lst.add(transco_2);
            lst.add(transco_3);

            insert lst;
        }
    }

    @isTest
    static void testGetTitles() {
        Cel_DataFactoryForTests.createTranscodifications(1, CEL_Constants.transcoTitleRtID);
        system.assertNotEquals(null, CEL_TranscodificationMgr.getTitles());
    }

    @isTest
    static void testGetFamilyStatus() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getFamilyStatus());
    }

    @isTest
    static void testGetChildrenNumber() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getChildrenNumber());
    }

    @isTest
    static void testGetCountries() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getCountries());
    }

    @isTest
    static void testGetPreferredContactMethod() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getPreferredContactMethod());
    }

    @isTest
    static void testGetSpokenLangage() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getSpokenLangage());
    }

    @isTest
    static void testGetPreferredAppointmentTime() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getPreferredAppointmentTime());
    }

    @isTest
    static void testGetTrousersSize() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getTrousersSize());
    }

    @isTest
    static void testGetTop() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getTop());
    }

    @isTest
    static void testGetDress() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getDress());
    }

    @isTest
    static void testGetKnitwear() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getKnitwear());
    }

    @isTest
    static void testGetShoes() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getShoes());
    }

    @isTest
    static void testGetGeneralStyle() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getGeneralStyle());
    }

    @isTest
    static void testGetWearing() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getWearing());
    }

    @isTest
    static void testGetColourTone() {
        system.assertNotEquals(null, CEL_TranscodificationMgr.getColourTone());
    }

    @isTest
    static void testGetTranscodificationBySetId() {
        List<cel_transcodification__c> transcoList = [
            SELECT Id, Name, cel_transcodification_code__c
            FROM cel_transcodification__c
            WHERE Name IN ('Transco1', 'Transco2', 'Transco3')
        ];
        Set<Id> transcoIds = new Set<Id>();
        for (cel_transcodification__c transco : transcoList) {
            transcoIds.add(transco.Id);
        }
        System.assertEquals(
            3,
            CEL_TranscodificationMgr.getTranscodificationBySetId(transcoIds).size(),
            'List size should be 3, Please verify your Data'
        );
    }

    @isTest
    static void testGetTranscodificationByCodes() {
        List<cel_transcodification__c> transcoList = [
            SELECT Id, Name, cel_transcodification_code__c
            FROM cel_transcodification__c
            WHERE Name IN ('Transco1', 'Transco2', 'Transco3')
        ];
        List<String> transcoCodes = new List<String>();
        for (cel_transcodification__c transco : transcoList) {
            transcoCodes.add(transco.cel_transcodification_code__c);
        }
        System.assertEquals(
            3,
            CEL_TranscodificationMgr.getTranscodificationByCodes(transcoCodes).size(),
            'List size should be 3, Please verify your Data'
        );
    }
}