public class CEL_BatchBirthdateTasks {
    public CEL_BatchBirthdateTasks(List<Account> items, cel_email_task__mdt taskCustomMetadata) {
        List<Account> birthdayVipAccounts = new List<Account>();
        List<String> segments = new List<String>{ 'FASHR', 'COREREP' };
        List<String> segmentsCSC = new List<String>{ 'VIC', 'VVIC','ELITE' };
        for (Account account : items) {
            if (
                account.cel_birthdate_day__c != null &&
                account.cel_birthdate_month__c != null &&
                account.cel_birthdate_day__c == Date.today().addDays(Integer.valueOf(taskCustomMetadata.cel_start_date__c)).day() &&
                account.cel_birthdate_month__c == Date.today().addDays(Integer.valueOf(taskCustomMetadata.cel_start_date__c)).month() &&
                CEL_CustomMetadataMgr.getConcernedSegmentSet(taskCustomMetadata.Id).contains(account.cel_segmentation__c) &&
                account.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c) &&
                account.cel_PIPL_contactability__c
            ) {
                birthdayVipAccounts.add(account);
            }
        }
        for (Integer i = birthdayVipAccounts.size() - 1; i >= 0; i--) {
            Account anAccount = birthdayVipAccounts.get(i);
            if (
                (anAccount.Owner.ProfileId != CEL_Constants.cscProfileID &&
                (!anAccount.cel_local_customer__c && anAccount.cel_segmentation__c.equals('PREREP') ||
                segments.contains(anAccount.cel_segmentation__c) && anAccount.cel_total_sales_12_months__c < 3000)) ||
                (anAccount.Owner.ProfileId == CEL_Constants.cscProfileID && !segmentsCSC.contains(anAccount.cel_segmentation__c))
            ) {
                birthdayVipAccounts.remove(i);
            }
        }

        List<Task> tasksList = new List<Task>();
        Map<Id, Task> mapOfTaskRelatedToAccount = new Map<Id, Task>();
        List<Task> existingTasks = [
            SELECT Id, OwnerId, WhatId, Subject, Status, Description, cel_Activity_Closure_Reason__c, cel_Activity_Status__c, createdDate
            FROM Task
            WHERE
                WhatId IN :birthdayVipAccounts
                AND (Subject = :taskCustomMetadata.cel_task__c
                OR cel_Customer_Task_Type__c = 'TCB')
                AND createdDate > :System.now().AddDays(-300)
                AND createdDate < :System.now()
        ];
        for (Task t : existingTasks) {
            mapOfTaskRelatedToAccount.put(t.WhatId, t);
        }

        if (birthdayVipAccounts != null && !birthdayVipAccounts.isEmpty()) {
            for (Account a : birthdayVipAccounts) {
                if (!mapOfTaskRelatedToAccount.containsKey(a.Id)) {
                    Date birthdateOfCurrentYear;
                    Integer lastAllowedDay = 31 - Integer.valueOf(taskCustomMetadata.cel_start_date__c);
                    if (Date.today().month() == 12 && Date.today().day() > lastAllowedDay) {
                        birthdateOfCurrentYear = Date.newInstance(
                            Date.today().Year() + 1,
                            Integer.valueOf(a.cel_birthdate_month__c),
                            Integer.valueOf(a.cel_birthdate_day__c)
                        );
                    } else {
                        birthdateOfCurrentYear = Date.newInstance(
                            Date.today().Year(),
                            Integer.valueOf(a.cel_birthdate_month__c),
                            Integer.valueOf(a.cel_birthdate_day__c)
                        );
                    }
                    if (birthdateOfCurrentYear > Date.today()) {
                        Integer daysDifference = Date.today().daysBetween(birthdateOfCurrentYear);
                        if (daysDifference <= Integer.valueOf(taskCustomMetadata.cel_start_date__c)) {
                            Task taskToAdd = CEL_Task_Helper.createTask(
                                taskCustomMetadata,
                                a.OwnerId,
                                'TCB',
                                birthdateOfCurrentYear,
                                a.Id,
                                null,
                                null,
                                null,
                                null,
                                null
                            );
                            tasksList.add(taskToAdd);
                        }
                    }
                }
            }
            Database.insert(tasksList);
        }
    }
}