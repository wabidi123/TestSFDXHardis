@isTest
public class CEL_Batch_UpdateEventCampaignStatus_Test {
    public static Date today = Date.today();
    private static List<Campaign> createTestCampaigns(Integer numCampaigns, Date startDate, Date endDate, String status) {
        List<Campaign> campaigns = new List<Campaign>();
        for (Integer i = 0; i < numCampaigns; i++) {
            campaigns.add(new Campaign(
                Name = 'Test Campaign ' + i,
                Type = 'Event',
                StartDate = startDate,
                EndDate = endDate,
                Status = status
            ));
        }
        insert campaigns;
        return campaigns;
    }
    @isTest
    static void testCampaignsWithStartDateToday() {
        List<Campaign> testCampaigns = createTestCampaigns(3, today, today.addDays(1), 'Active');
        List<Campaign> campaignsToUpdate = [SELECT Id, status FROM CAMPAIGN WHERE Status ='Draft'];
        for (Campaign c : campaignsToUpdate) {
            c.Status = 'Active';
        }
        update campaignsToUpdate;
        Test.startTest();
        Database.executeBatch(new CEL_Batch_UpdateEventCampaignStatus());
        Test.stopTest();
        List<Campaign> updatedCampaigns = [SELECT Id, Status FROM Campaign WHERE Id IN :testCampaigns];
        for (Campaign camp : updatedCampaigns) {
            System.assertEquals('Check-In', camp.Status, 'Campaign status should be updated to Check-In');
        }
    }
    @isTest
    static void testCampaignsWithEndDatePlusOneDayToday() {
        List<Campaign> testCampaigns = createTestCampaigns(3, today.addDays(-2), today.addDays(-1), 'Check-In');
        List<Campaign> campaignsToUpdate = [SELECT Id, Status FROM Campaign WHERE Status ='Draft'];
        for (Campaign c : campaignsToUpdate) {
            c.Status = 'Check-In';
        }
        update campaignsToUpdate;
        Test.startTest();
		Database.executeBatch(new CEL_Batch_UpdateEventCampaignStatus());
        Test.stopTest();
        List<Campaign> updatedCampaigns = [SELECT Id, Status FROM Campaign WHERE Id IN :testCampaigns];
        for (Campaign camp : updatedCampaigns) {
            System.assertEquals('Inactive', camp.Status, 'Campaign status should be updated to Inactive');
        }
    }
    @isTest
    static void testCampaignsWithNoConditionMet() {
        Date today = Date.today();
        List<Campaign> testCampaigns = createTestCampaigns(5, today.addDays(1), today.addDays(2), 'Draft');
        Test.startTest();
        Database.executeBatch(new CEL_Batch_UpdateEventCampaignStatus());
        Test.stopTest();
        List<Campaign> updatedCampaigns = [SELECT Id, Status FROM Campaign WHERE Id IN :testCampaigns];
        for (Campaign camp : updatedCampaigns) {
            System.assertEquals('Draft', camp.Status, 'Campaign status should remain unchanged');
        }
    }
    @isTest
    static void testBulkCampaigns() {
        List<Campaign> testCampaigns = new List<Campaign>();
        testCampaigns.addAll(createTestCampaigns(2, today, today.addDays(1), 'Active'));
        testCampaigns.addAll(createTestCampaigns(3, today.addDays(-2), today.addDays(-1), 'Check-In'));
        testCampaigns.addAll(createTestCampaigns(5, today.addDays(1), today.addDays(2), 'Draft'));
        List<Campaign> campaignsToActive = [SELECT Id, Status FROM CAMPAIGN WHERE Status ='Draft' AND StartDate = :today];
        for (Campaign c : campaignsToActive) {
            c.Status = 'Active';
        }
        update campaignsToActive;
        List<Campaign> campaignsToCheckIn = [SELECT Id, Status FROM CAMPAIGN WHERE Status ='Draft' AND StartDate = :today.addDays(-2)];
        for (Campaign c : campaignsToCheckIn) {
            c.Status = 'Check-In';
        }
        update campaignsToCheckIn;
        Test.startTest();
        Database.executeBatch(new CEL_Batch_UpdateEventCampaignStatus());
        Test.stopTest();
        List<Campaign> updatedCampaignsToCheckIn = [SELECT Id, StartDate, EndDate, Status FROM Campaign WHERE Id IN :testCampaigns AND Status = 'Check-In'];
        List<Campaign> updatedCampaignsToInactive = [SELECT Id, StartDate, EndDate, Status FROM Campaign WHERE Id IN :testCampaigns AND Status = 'Inactive'];
        List<Campaign> campaignsNotUpdated = [SELECT Id, StartDate, EndDate, Status FROM Campaign WHERE Id IN :testCampaigns AND Status NOT IN ('Inactive', 'Check-In')];
		System.assertEquals(2, updatedCampaignsToCheckIn.size(), '2 campaigns status should be Check IN');
		System.assertEquals(3, updatedCampaignsToInactive.size(), '3 campaigns status should be Inactive');
		System.assertEquals(5, campaignsNotUpdated.size(), '5 campaigns status should remain unchanged');
    }
}