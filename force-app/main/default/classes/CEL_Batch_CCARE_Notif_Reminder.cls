/**
 * @description       : [AFTER SALES] SEAMLESS TASKS : RESEND NOTIFICATIONS FOR
 * @author            : Olfa MASMOUDI
 * @group             : CELINE
 * @last modified on  :
 * @last modified by  :
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   22-10-2024   Olfa MASMOUDI     CELRCU-3362 : [AFTER SALES] SEAMLESS TASKS : RESEND NOTIFICATIONS FOR
 **/
global class CEL_Batch_CCARE_Notif_Reminder implements Database.Batchable<sObject>, Schedulable {
    private static final Set<String> claim_status_three_days = new Set<String>{ 'CLDTC', 'CLDTR', 'CLSRC', 'CLSAT', 'CLIDY' };
    private static final Set<String> claim_status_fifteen_days = new Set<String>{ 'CLCPD', 'CLCCD' };

    public Date before_three_days = Date.today().addDays(-3);
    public Date before_fifteen_days = Date.today().addDays(-15);

    public CEL_Batch_CCARE_Notif_Reminder() {
    }

    // Query to fetch tasks to process
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    OwnerId,
                    cel_customer_task_type__c,
                    cel_ccare_case__r.cel_ccare_claim_status__c,
                    cel_ccare_case__r.CaseNumber,
                    cel_ccare_case__r.cel_ccare_claim_source__c,
                    cel_ccare_case__r.cel_ccare_claim_source__r.cel_ext_account_id__c,
                    cel_product_sku__c,
                    cel_ccare_case__r.Account.cel_ext_account_id__c,
                    AccountId,
                    cel_ccare_case__c,
                    cel_claim_status__c,
                    CreatedDate,
                    cel_Activity_Status__c,
                    cel_omni_order_id__c,
                    ReminderDateTime
                FROM Task
                WHERE
                    RecordTypeId = :CEL_Constants.TaskCCareID
                    AND ((cel_claim_status__c IN :claim_status_three_days
                    AND DAY_ONLY(CreatedDate) = :before_three_days)
                    OR (cel_claim_status__c IN :claim_status_fifteen_days
                    AND DAY_ONLY(CreatedDate) <= :before_fifteen_days))
                    AND cel_Activity_Status__c = 'TODO'
                    AND cel_ccare_case__c != NULL
                    AND cel_claim_status__c != NULL
                    AND ReminderDateTime = NULL
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<Task> items) {
        Set<Id> accountIds = new Set<Id>();
        for (Task aTask : items) {
            if (claim_status_fifteen_days.contains(aTask.cel_claim_status__c)) {
                accountIds.add(aTask.accountId);
            }
        }

        Map<String, Task> mapTasksCLC = getLatestContactClientTaskPerAccount(accountIds);
        List<Task> tasksToResend = new List<Task>();
        for (Task aTask : items) {
            if (claim_status_three_days.contains(aTask.cel_claim_status__c)) {
                tasksToResend.add(aTask);
                aTask.ReminderDateTime = Datetime.now();
            } else if (claim_status_fifteen_days.contains(aTask.cel_claim_status__c)) {
                if (mapTasksCLC.containsKey(aTask.AccountId)) {
                    Task latestCLC = mapTasksCLC.get(aTask.AccountId);
                    if (latestCLC != null && latestCLC.CreatedDate.date() == before_fifteen_days) {
                        aTask.ReminderDateTime = Datetime.now();
                        tasksToResend.add(aTask);
                    }
                } else if (!mapTasksCLC.containsKey(aTask.AccountId) && (aTask.CreatedDate.date() == before_fifteen_days)) {
                    aTask.ReminderDateTime = Datetime.now();
                    tasksToResend.add(aTask);
                }
            }
        }

        if (!tasksToResend.isEmpty()) {
            CEL_PlatformEvent_Helper.sendSeamlessNotifications(tasksToResend);
            update tasksToResend;
        }
    }

    public Map<String, Task> getLatestContactClientTaskPerAccount(Set<Id> Ids) {
        Map<String, Task> latestTaskPerAccount = new Map<String, Task>();
        List<Task> tasks = [
            SELECT Id, AccountId, cel_ccare_case__c, CreatedDate
            FROM Task
            WHERE AccountId IN :Ids AND cel_Customer_Task_Type__c = 'CLC'
            ORDER BY CreatedDate DESC
        ];

        for (Task aTask : tasks) {
            if (!latestTaskPerAccount.containsKey(aTask.AccountId)) {
                latestTaskPerAccount.put(aTask.AccountId, aTask);
            }
        }
        return latestTaskPerAccount;
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_Batch_CCARE_Notif_Reminder());
    }

    global static void schedule() {
        System.schedule('Batch to resend CCARE tasks notifications ', '0 0 10 * * ? *', new CEL_Batch_CCARE_Notif_Reminder());
    }

    global void finish(Database.BatchableContext BC) {
    }
}