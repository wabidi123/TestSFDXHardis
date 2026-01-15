@isTest
public class CEL_CustomMetadataMgr_TEST {
    @isTest
    static void testGetRelatedTaskCustomMetadata() {
        cel_email_task__mdt emailTaskTest = CEL_CustomMetadataMgr.getRelatedTaskCustomMetadata('cel_birthday_vip');
        System.assertNotEquals(null,emailTaskTest);
    }
    
    @isTest
    static void testGetConcernedSegmentSet() {
        cel_email_task__mdt emailTaskTest = CEL_CustomMetadataMgr.getRelatedTaskCustomMetadata('cel_birthday_vip');
        Set<String> segmentsSetTest = CEL_CustomMetadataMgr.getConcernedSegmentSet(emailTaskTest.Id);
        System.assertNotEquals(null,segmentsSetTest);
    }
    
        @isTest
    static void testGetMapMetadatas() {
        System.assertNotEquals(null, CEL_CustomMetadataMgr.getMapMetadatas());
    }
    
    @isTest
    static void testGetMapOmniMetadata() {
        System.assertNotEquals(null,CEL_CustomMetadataMgr.getMapOmniMetadata());
    }    
}