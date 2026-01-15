@isTest
public with sharing class CEL_Batch_Purge_IndividualEmail_Test {
    @TestSetup
    static void setup() {
        List<et4ae5__Automated_Send__c> ListTriggerSends = new List<et4ae5__Automated_Send__c>();
        List<et4ae5__IndividualEmailResult__c> ListIMR = new List<et4ae5__IndividualEmailResult__c>();
        List<et4ae5__IndividualLink__c> individualLinks = new List<et4ae5__IndividualLink__c>();

        et4ae5__Automated_Send__c atriggerSend = new et4ae5__Automated_Send__c();
        et4ae5__Automated_Send__c btriggerSend = new et4ae5__Automated_Send__c();
        et4ae5__Automated_Send__c ctriggerSend = new et4ae5__Automated_Send__c();
        ListTriggerSends.add(atriggerSend);
        ListTriggerSends.add(btriggerSend);
        ListTriggerSends.add(ctriggerSend);
        insert ListTriggerSends;

        et4ae5__IndividualEmailResult__c aIMR = new et4ae5__IndividualEmailResult__c(
            et4ae5__TriggeredSendDefinition__c = atriggerSend.id,
            et4ae5__SubjectLine__c = 'Atest'
        );
        et4ae5__IndividualEmailResult__c bIMR = new et4ae5__IndividualEmailResult__c(
            et4ae5__TriggeredSendDefinition__c = btriggerSend.id,
            et4ae5__SubjectLine__c = 'Btest'
        );
        et4ae5__IndividualEmailResult__c cIMR = new et4ae5__IndividualEmailResult__c(
            et4ae5__TriggeredSendDefinition__c = ctriggerSend.id,
            et4ae5__SubjectLine__c = 'Ctest'
        );

        ListIMR.add(aIMR);
        ListIMR.add(bIMR);
        ListIMR.add(cIMR);
        insert ListIMR;
        Test.setCreatedDate(aIMR.Id, Date.today().addMonths(-5));
        Test.setCreatedDate(bIMR.Id, Date.today().addMonths(-6));

        et4ae5__IndividualLink__c link = new et4ae5__IndividualLink__c(
            et4ae5__Individual_Email_Result__c = aIMR.Id,
            et4ae5__Unique_Link_ID__c = 'test'
        );
        et4ae5__IndividualLink__c link2 = new et4ae5__IndividualLink__c(
            et4ae5__Individual_Email_Result__c = bIMR.Id,
            et4ae5__Unique_Link_ID__c = '2552255'
        );
        individualLinks.add(link);
        individualLinks.add(link2);
        insert individualLinks;

        Test.setCreatedDate(link.Id, Date.today().addMonths(-5));
        Test.setCreatedDate(link2.Id, Date.today().addMonths(-4));
    }
    @isTest
    static void testBatch() {
        Date datebefore = Date.today().addMonths(-4);

        Test.startTest();
        Database.executeBatch(new CEL_Batch_Purge_IndividualEmailResult(datebefore, 3));
        Test.stopTest();

        List<et4ae5__IndividualEmailResult__c> emails = [SELECT id FROM et4ae5__IndividualEmailResult__c WHERE createdDate < :datebefore];
        List<et4ae5__IndividualEmailResult__c> emailsafter = [SELECT id FROM et4ae5__IndividualEmailResult__c WHERE createdDate > :datebefore];
        List<et4ae5__IndividualLink__c> links = [SELECT Id FROM et4ae5__IndividualLink__c];
        System.assertEquals(0, emails.size(), 'IndividuamEmail with createdDate older than 4 month or more muste be deleted');
        System.assertEquals(1, emailsafter.size(), 'IndividuamEmail with newer date must not be deleted ');
        System.assertEquals(0, links.size(), 'Related Individual Link records must be deleted');
    }
    @isTest
    static void testDefaultConstructor() {
        Date datebefore = Date.newInstance(2023, 7, 1);
        Test.startTest();
        Database.executeBatch(new CEL_Batch_Purge_IndividualEmailResult());
        Test.stopTest();

        System.assert(true, 'Le batch avec constructeur par défaut s’est exécuté sans erreur');
        List<et4ae5__IndividualEmailResult__c> emails = [SELECT id FROM et4ae5__IndividualEmailResult__c WHERE createdDate < :datebefore];
        List<et4ae5__IndividualEmailResult__c> emailsafter = [SELECT id FROM et4ae5__IndividualEmailResult__c WHERE createdDate > :datebefore];
        List<et4ae5__IndividualLink__c> links = [SELECT Id FROM et4ae5__IndividualLink__c];
        System.assertEquals(0, emails.size(), 'IndividuamEmail with createdDate older than "2023, 7, 1" or more muste be deleted');
        System.assertEquals(3, emailsafter.size(), 'IndividuamEmail with newer date must not be deleted ');
        System.assertEquals(2, links.size(), 'Related Individual Link records must be deleted');
    }
}