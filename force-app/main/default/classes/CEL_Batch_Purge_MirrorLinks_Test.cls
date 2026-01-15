@istest
public class CEL_Batch_Purge_MirrorLinks_Test {
    @TestSetup
    static void setup() {
        List<et4ae5__Automated_Send__c> ListTriggerSends = new List<et4ae5__Automated_Send__c>();
        List<et4ae5__IndividualEmailResult__c> ListIMR = new List<et4ae5__IndividualEmailResult__c>();
        et4ae5__Automated_Send__c atriggerSend = new et4ae5__Automated_Send__c();
        et4ae5__Automated_Send__c btriggerSend = new et4ae5__Automated_Send__c();
        et4ae5__Automated_Send__c ctriggerSend = new et4ae5__Automated_Send__c();
        ListTriggerSends.add(atriggerSend);
        ListTriggerSends.add(btriggerSend);
        ListTriggerSends.add(ctriggerSend);
        insert ListTriggerSends;

        et4ae5__IndividualEmailResult__c aIMR = new et4ae5__IndividualEmailResult__c(
            et4ae5__DateOpened__c = datetime.now().addhours(-24),
            et4ae5__TriggeredSendDefinition__c = atriggerSend.id,
            cel_mirror_link__c = 'https://viewA.communication.celine.com',
            et4ae5__DateSent__c = datetime.now().AddDays(-1),
            et4ae5__SubjectLine__c = 'Atest'
        );
        et4ae5__IndividualEmailResult__c bIMR = new et4ae5__IndividualEmailResult__c(
            et4ae5__DateOpened__c = datetime.now().addhours(-24),
            et4ae5__DateSent__c = datetime.now().AddDays(-92),
            cel_mirror_link__c = 'https://viewB.communication.celine.com',
            et4ae5__TriggeredSendDefinition__c = btriggerSend.id,
            et4ae5__SubjectLine__c = 'Btest'
        );
        et4ae5__IndividualEmailResult__c cIMR = new et4ae5__IndividualEmailResult__c(
            et4ae5__DateOpened__c = datetime.now().addhours(-24),
            et4ae5__DateSent__c = datetime.now().AddDays(-100),
            cel_mirror_link__c = 'https://viewC.communication.celine.com',
            et4ae5__TriggeredSendDefinition__c = ctriggerSend.id,
            et4ae5__SubjectLine__c = 'Ctest'
        );

        ListIMR.add(aIMR);
        ListIMR.add(bIMR);
        ListIMR.add(cIMR);
        insert ListIMR;
    }
    @isTest
    static void testBatch() {
        List<et4ae5__IndividualEmailResult__c> IMRS = [
            SELECT Id, et4ae5__SubjectLine__c, et4ae5__DateOpened__c
            FROM et4ae5__IndividualEmailResult__c
        ];
        Assert.areEqual(3, IMRS.size(), '3 email result should be inserted !!!');
        Test.startTest();
        database.executeBatch(new CEL_Batch_Purge_MirrorLinks());
        Test.stopTest();
        et4ae5__IndividualEmailResult__c aIMR = [
            SELECT id, cel_mirror_link__c
            FROM et4ae5__IndividualEmailResult__c
            WHERE et4ae5__SubjectLine__c = 'Atest'
        ];
        Assert.isNotNull(aIMR.cel_mirror_link__c, 'Mirror Link should not be deleted !!!');
        et4ae5__IndividualEmailResult__c BIMR = [
            SELECT id, cel_mirror_link__c
            FROM et4ae5__IndividualEmailResult__c
            WHERE et4ae5__SubjectLine__c = 'Btest'
        ];
        Assert.isNull(BIMR.cel_mirror_link__c, 'Mirror Link should  be deleted !!!');
        et4ae5__IndividualEmailResult__c CIMR = [
            SELECT id, cel_mirror_link__c
            FROM et4ae5__IndividualEmailResult__c
            WHERE et4ae5__SubjectLine__c = 'Ctest'
        ];
        Assert.isNull(CIMR.cel_mirror_link__c, 'Mirror Link should  be deleted !!!');
    }
}