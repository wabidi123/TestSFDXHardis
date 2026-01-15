@isTest
public class CEL_Batch_SegmentationTrend_RecoveryTest {
	@isTest
    static void testBatch() {
        Account aCustomer = new Account(
                recordtypeid = CEL_Constants.peronAccountRtID,
                FirstName = 'AccountDetCont',
                LastName = 'Test',
                cel_ext_account_id__c = 'DIG0001XBB',
            	cel_segmentation__c = 'VIC'
            );
        insert aCustomer;
        aCustomer.cel_segmentation__c = 'FASHC';
        update aCustomer;
        Test.startTest();
        database.executeBatch(new CEL_Batch_SegmentationTrend_Recovery(DateTime.now().addDays(-1), DateTime.Now()));
        Test.stopTest();
    }
}