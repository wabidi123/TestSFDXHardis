@isTest
public class CEL_TheContactsController_TEST {
    static String textCLI = CEL_Constants.typeAccountKey;
    static Id personAccountRt = CEL_Constants.peronAccountRtID;
    @testSetup
    static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            Campaign c = new Campaign(Name = 'TEST');
            Campaign c1 = new Campaign(Name = 'TEST1');
            List<Campaign> cList = new List<Campaign>();
            cList.add(c);
            cList.add(c1);
            insert cList;

            Account a = new Account(Name = 'TEST', cel_ext_account_id__c = 'b');
            Account a1 = new Account(LastName = 'a', cel_ext_account_id__c = 'c', type = textCLI, recordTypeId = personAccountRt);
            List<Account> acctList = new List<Account>();
            acctList.add(a);
            acctList.add(a1);
            insert acctList;

            Contact ctt = new Contact(LastName = 'Test', firstName = 'a', AccountId = a.Id);
            Contact ctt1 = new Contact(LastName = 'Test1', firstName = 'a1');
            List<Contact> cttList = new List<Contact>();
            cttList.add(ctt);
            cttList.add(ctt1);
            insert cttList;

            List<cel_Campaign_Member_Status__c> cmsList = new List<cel_Campaign_Member_Status__c>();
            cel_Campaign_Member_Status__c cms = new cel_Campaign_Member_Status__c(cel_Campaign__c = c.Id, cel_Contact__c = ctt.Id);
            cel_Campaign_Member_Status__c cms1 = new cel_Campaign_Member_Status__c(cel_Campaign__c = c1.Id);

            cmsList.add(cms);
            cmsList.add(cms1);

            insert cmsList;
        }
    }

    @isTest
    static void testGetCampaignCurrency() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST' LIMIT 1];

        Campaign c = CEL_TheContactsController.getCampaignCurrency(String.valueOf(c0.Id));
        System.assertNotEquals(null, c);
    }

    @isTest
    static void testGetTotalCount() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE Name = 'TEST' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id AND cel_Contact__c = :ctt.Id
            LIMIT 1
        ];

        System.assertEquals(1, CEL_TheContactsController.getTotalCount(cms.cel_Campaign__c), 'Only 1 CampaignMemberStatus must be found');
    }

    @isTest
    static void testSearshCampaignMemberStatusList() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE Name = 'TEST' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id AND cel_Contact__c = :ctt.Id
            LIMIT 1
        ];

        List<cel_Campaign_Member_Status__c> allCms = CEL_TheContactsController.SearshCampaignMemberStatusList(String.valueOf(c0.Id), 'a', 'b');
        System.assertNotEquals(null, allCms);

        allCms = CEL_TheContactsController.SearshCampaignMemberStatusList(String.valueOf(c0.Id), 'a', '');
        System.assertNotEquals(null, allCms);

        allCms = CEL_TheContactsController.SearshCampaignMemberStatusList(String.valueOf(c0.Id), '', 'b');
        System.assertNotEquals(null, allCms);
    }

    @isTest
    static void testGetCampaignMemberStatusList() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE Name = 'TEST' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id AND cel_Contact__c = :ctt.Id
            LIMIT 1
        ];

        List<cel_Campaign_Member_Status__c> allCms = CEL_TheContactsController.getCampaignMemberStatusList(String.valueOf(c0.Id), 'a', 'b', 30, 30);
        System.assertNotEquals(null, allCms);

        allCms = CEL_TheContactsController.getCampaignMemberStatusList(String.valueOf(c0.Id), 'a', '', 30, 30);
        System.assertNotEquals(null, allCms);

        allCms = CEL_TheContactsController.getCampaignMemberStatusList(String.valueOf(c0.Id), '', 'b', 30, 30);
        System.assertNotEquals(null, allCms);
    }

    @isTest
    static void testUpdateTheCampaignMembersStatus() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE Name = 'TEST' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id AND cel_Contact__c = :ctt.Id
            LIMIT 1
        ];

        List<String> campaignMembersId = new List<String>();
        campaignMembersId.add(String.valueOf(cms.Id));
        List<Boolean> inviteds = new List<Boolean>();
        inviteds.add(true);
        List<Boolean> contacteds = new List<Boolean>();
        contacteds.add(true);
        List<Boolean> confirmeds = new List<Boolean>();
        confirmeds.add(true);
        List<Boolean> showups = new List<Boolean>();
        showups.add(true);
        List<Boolean> purchasings = new List<Boolean>();
        purchasings.add(true);
        List<Decimal> reswdeps = new List<Decimal>();
        reswdeps.add(12);
        List<Decimal> reswodeps = new List<Decimal>();
        reswodeps.add(7);

        Boolean result = CEL_TheContactsController.updateTheCampaignMembersStatus(
            campaignMembersId,
            inviteds,
            contacteds,
            confirmeds,
            showups,
            purchasings,
            reswdeps,
            reswodeps
        );

        System.assertNotEquals(false, result);
    }

    @isTest
    static void testGetContacts() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST1' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE LastName = 'a' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id
            LIMIT 1
        ];

        List<String> acctIds = new List<String>();
        acctIds.add(String.valueOf(ctt.Id));
        CEL_TheContactsController.addContactToCampaignmemberStatus(String.valueOf(c0.Id), acctIds);

        List<Account> accounts = CEL_TheContactsController.getContacts(String.valueOf(c0.Id), 'a', 'b');
        System.assertNotEquals(null, accounts);

        accounts = CEL_TheContactsController.getContacts(String.valueOf(c0.Id), '', 'b');
        System.assertNotEquals(null, accounts);

        accounts = CEL_TheContactsController.getContacts(String.valueOf(c0.Id), 'a', '');
        System.assertNotEquals(null, accounts);
    }

    @isTest
    static void testAddContactToCampaignmemberStatus() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST1' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE LastName = 'a' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id
            LIMIT 1
        ];

        List<String> acctIds = new List<String>();
        acctIds.add(String.valueOf(ctt.Id));
        CEL_TheContactsController.addContactToCampaignmemberStatus(String.valueOf(c0.Id), acctIds);
    }

    @isTest
    static void testGotoReportFolderCampaignAction() {
        String url = CEL_TheContactsController.gotoReportFolderCampaignAction();
        System.assertNotEquals(null, url);
        System.assertNotEquals('', url);
    }

    @isTest
    static void testdeleteCampaignMemberStatus() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST1' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE LastName = 'a' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id
            LIMIT 1
        ];

        CEL_TheContactsController.deleteCampaignMemberStatus(cms.id);
    }

    @isTest
    static void testdeleteCampaignMembersStatus() {
        Campaign c0 = [SELECT Id, Name FROM Campaign WHERE Name = 'TEST' LIMIT 1];
        Account a0 = [SELECT Id, Name FROM Account WHERE Name = 'TEST' LIMIT 1];
        Contact ctt = [SELECT Id FROM Contact WHERE AccountId = :a0.Id LIMIT 1];
        cel_Campaign_Member_Status__c cms = [
            SELECT Id, cel_Campaign__c, cel_Contact__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c = :c0.Id
            LIMIT 1
        ];

        List<id> Ids = new List<Id>();
        Ids.add(cms.id);
        List<cel_Campaign_Member_Status__c> cmps = new List<cel_Campaign_Member_Status__c>();
        cmps.add(cms);
        CEL_TheContactsController.updateCampaignMemberStatus(cmps);
        CEL_TheContactsController.deleteListCampaignMemberStatus(Ids);
    }
}