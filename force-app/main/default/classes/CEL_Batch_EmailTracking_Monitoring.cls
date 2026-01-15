global class CEL_Batch_EmailTracking_Monitoring implements Schedulable {
    static Date monitoringDate = Date.today().addDays(-1);
    static Date monitoringDateDueRetail = Date.today().addDays(-3);
    static Date monitoringDateDueAfterSales = Date.today().addDays(-2);

    public CEL_Batch_EmailTracking_Monitoring() {
    }
    public CEL_Batch_EmailTracking_Monitoring(Date endDateIn) {
        monitoringDate = endDateIn;
        monitoringDateDueRetail = endDateIn;
        monitoringDateDueAfterSales = endDateIn;
    }
    global void execute(SchedulableContext sc) {
        SendEmailTrackingMonitoringEmail();
    }
    public static void SendEmailTrackingMonitoringEmail() {
        List<cel_email_tracking__c> emailTracking = new List<cel_email_tracking__c>();

        emailTracking = [
            SELECT
                Id,
                CreatedDate,
                cel_case_id__c,
                toLabel(cel_template__c),
                cel_status__c,
                cel_error_description__c,
                cel_case_id__r.CaseNumber,
                cel_case_id__r.cel_ccare_client_email__c,
                cel_case_id__r.Owner.Name,
                RecordtypeId,
                cel_fulfillment_order__c,
                cel_fulfillment_order__r.FulfillmentOrderNumber,
                cel_order_summary__c,
                cel_feedback_due_id__c,
                cel_account__c,
                cel_account__r.PersonContactId
            FROM cel_email_tracking__c
            WHERE
                ((RecordType.Name = 'EMAIL DUE'
                AND ((cel_template__c IN ('TEMPLATE_DUE_RETAIL', 'TEMPLATE_DUE_REMOTE_PURCHASE')
                AND DAY_ONLY(cel_transaction_id__r.Createddate) = :monitoringDateDueRetail)
                OR (cel_template__c IN ('TEMPLATE_DUE_AFTER_SALES', 'TEMPLATE_DUE_PROSPECT')
                AND DAY_ONLY(CreatedDate) = :monitoringDateDueAfterSales)))
                OR (RecordType.Name != 'EMAIL DUE'
                AND DAY_ONLY(CreatedDate) = :monitoringDate))
                AND cel_status__c NOT IN ('CANCELLED', 'SENT')
            ORDER BY cel_template__c DESC
        ];
        if (emailTracking.size() > 0) {
            CEL_Send_Monitoring_Email.sendEmailTrackingMonitoring(emailTracking);
        }
    }
    global static void schedule() {
        CEL_Batch_EmailTracking_Monitoring batchSch = new CEL_Batch_EmailTracking_Monitoring();
        String cronExp = '0 0 10 * * ?';
        System.schedule('Batch Email Tracking Monitoring', cronExp, batchSch);
    }
}