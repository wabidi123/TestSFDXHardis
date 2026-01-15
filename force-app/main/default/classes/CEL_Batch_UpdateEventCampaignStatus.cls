/**
 * @File Name          : CEL_Batch_UpdateEventCampaignStatus.cls
 * @Description        : This Class is used to  update campaign status based to the start date & end date fields
 * @Author             : Omar CHAARI
 * @Group              : SFSC
 * @Last Modified By   : Omar CHAARI
 * @Last Modified On   : 11-02-2025
 * @Jira               : CELRCU-3537
 */
global class CEL_Batch_UpdateEventCampaignStatus implements Database.Batchable<sObject>, Schedulable {
    private Date today = Date.today();
    private Date campaignEndDate = Date.today().addDays(-1);
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, StartDate, EndDate, Status
                FROM Campaign
                WHERE Type = 'Event' AND ((Status = 'Active' AND StartDate = :today) OR (Status = 'Check-In' AND EndDate = :campaignEndDate))
            ]
        );
    }
    global void execute(Database.BatchableContext BC, List<Campaign> scope) {
        List<Campaign> campaignsToUpdate = new List<Campaign>();
        for (Campaign camp : scope) {
            if (camp.Status == 'Active') {
                camp.Status = 'Check-In';
            } else if (camp.Status == 'Check-In') {
                camp.Status = 'Inactive';
            }
            campaignsToUpdate.add(camp);
        }
        if (campaignsToUpdate.size() > 0) {
            update campaignsToUpdate;
        }
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_UpdateEventCampaignStatus());
    }

    global static void schedule() {
        System.schedule('Batch to update event campaigns status', '0 3 0 * * ? *', new CEL_Batch_UpdateEventCampaignStatus());
    }
    global void finish(Database.BatchableContext BC) {
    }
}