public class Cel_LookupMerge {
    private static String slaveRecordType = CEL_Constants.slavePersonAccountRtID;
    private static map<id, Sobject> AccountToUpdate = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListCases = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListTRS = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListEvents = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListVOC = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListDueFeedbacks = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListTasks = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListCMS = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListCampaigns = new Map<id, Sobject>();
    private static map<id, Sobject> LookUpListIMR = new Map<id, Sobject>();
    static List<Sobject> WholeListAccountsToUpdate = new List<Sobject>();
    static Set<String> TaskTypes = new Set<String>();
    static map<id, List<cel_Transaction__c>> mapAccTransaction = new Map<id, List<cel_Transaction__c>>();
    static map<id, List<et4ae5__IndividualEmailResult__c>> mapAccIndivEmail = new Map<id, List<et4ae5__IndividualEmailResult__c>>();

    static public Void LookupMergeFromSlaveToMaster(List<String> AccountToMerge, Account Master1) {
        String MergedSlavesIDsString = '';
        String MergedSlavesCegidIDsString = '';

        List<Account> AccountsToProcced = [
            SELECT
                id,
                FirstName,
                PersonHomePhone,
                PersonMobilePhone,
                PersonOtherPhone,
                cel_segmentation__c,
                LastName,
                cel_lastname_2__c,
                cel_firstname_2__c,
                cel_optin_sms__c,
                cel_food_beverage_preferences__c,
                cel_Gender__c,
                cel_line_id__c,
                cel_wechat_id__c,
                cel_id_check__c,
                cel_leisure__c,
                cel_MTO__c,
                cel_nationality__c,
                cel_other_phone__c,
                cel_personal_assistant__c,
                cel_passeport_number__c,
                cel_personal_shopper_1__c,
                cel_personal_shopper_3__c,
                cel_preferred_appointment_time__c,
                cel_preferred_brands__c,
                cel_Preferred_Channel1__c,
                cel_addr_1_country__c,
                cel_addr_1_city__c,
                cel_addr_1_zipcode__c,
                cel_addr_1_validity__c,
                cel_addr_1_region__c,
                cel_addr_1_line_4__c,
                cel_addr_1_line_3__c,
                cel_addr_1_line_2__c,
                cel_addr_1_line_1__c,
                cel_Preferred_Channel2__c,
                cel_preferred_contact_method__c,
                cel_professional_activity__c,
                cel_Retail_Notes__c,
                cel_rtw_bottom__c,
                cel_addr_2_zipcode__c,
                cel_addr_2_region__c,
                cel_addr_2_line_3__c,
                cel_addr_2_line_2__c,
                cel_addr_2_line_1__c,
                cel_addr_2_country__c,
                cel_addr_2_city__c,
                cel_rtw_bottom_denim__c,
                cel_rtw_shirt_men__c,
                cel_rtw_top__c,
                cel_shoes_size__c,
                cel_style__c,
                cel_top_shirt_size__c,
                cel_trousers_skirt_size__c,
                cel_potential_master__c,
                cel_potential_related_master__c,
                cel_written_language__c,
                cel_age_range__c,
                cel_celine_wearing_style__c,
                cel_Client_Is_Company__c,
                cel_Client_Signature__c,
                cel_colourtone__c,
                cel_comment_pref__c,
                cel_comment_size_style__c,
                cel_communication_language__c,
                cel_company_name__c,
                cel_discount_comment__c,
                cel_Discount_Country__c,
                cel_discount_rate__c,
                cel_discount_reason__c,
                cel_distant_sales__c,
                cel_dress_jacketcoat_size__c,
                cel_optin_postal_mail__c,
                cel_do_not_email__c,
                cel_salutation_label__c,
                PersonDoNotCall,
                Salutation,
                cel_nb_transactions_12_months__c,
                cel_origine__c,
                createddate,
                cel_personemail__c,
                cel_email_2__c,
                cel_total_sales_12_months__c,
                cel_creation_date__c,
                cel_desactivation_date__c,
                cel_active_customer__c,
                PersonContactId,
                cel_customer_date_of_merge__c,
                cel_FLEN__c,
                cel_FLEN_Active__c,
                cel_passeport_expiry_date__c,
                cel_ext_account_id__c,
                cel_merged_slaves_CEGID__c,
                cel_merged_slaves_salesforce__c,
                cel_birthdate_day__c,
                cel_birthdate_month__c,
                cel_birthdate_year__c,
                cel_homephone_validity__c,
                cel_mobile_validity__c,
                cel_otherphone_validity__c,
                cel_master_account_id__c,
                cel_homephone_mailable__c,
                cel_mobile_mailable__c,
                cel_otherphone_mailable__c,
                (SELECT id, Clienteling_Actions_History__c FROM Campaigns__r),
                (SELECT id, cel_Member_Name__c FROM Campaign_Member_Statuses__r),
                (SELECT id, WhatId FROM Events),
                (SELECT id, AccountId FROM cases),
                (SELECT id FROM VOC_Feedback_Customer__r),
                (SELECT id FROM due__Diduenjoy_Feedbacks__r),
                (SELECT id, whatid, Cel_do_not_display__c, cel_Customer_Task_Type__c FROM Tasks)
            FROM Account
            WHERE id IN :AccountToMerge
        ];

        prepareMapsRelObjs(AccountToMerge, AccountsToProcced);
        prepareMapsRelObjsIndivEmail(AccountToMerge, AccountsToProcced);

        for (Account SlaveAccount : AccountsToProcced) {
            for (Task TaskToMerge : SlaveAccount.Tasks) {
                if (Master1.Tasks.size() > 0) {
                    for (Task MasterTask : Master1.Tasks) {
                        TaskTypes.add(MasterTask.cel_Customer_Task_Type__c);
                        if (!TaskTypes.contains(TaskToMerge.cel_Customer_Task_Type__c)) {
                            TaskTypes.add(MasterTask.cel_Customer_Task_Type__c);
                            LookUpListTasks.put(TaskToMerge.id, new task(WhatID = Master1.id, Cel_do_not_display__c = true, id = TaskToMerge.id));
                        }
                    }
                } else {
                    if (TaskTypes.size() == 0) {
                        TaskTypes.add(TaskToMerge.cel_Customer_Task_Type__c);
                        LookUpListTasks.put(TaskToMerge.id, new task(WhatID = Master1.id, Cel_do_not_display__c = true, id = TaskToMerge.id));
                    }
                    if (!TaskTypes.contains(TaskToMerge.cel_Customer_Task_Type__c)) {
                        TaskTypes.add(TaskToMerge.cel_Customer_Task_Type__c);
                        LookUpListTasks.put(TaskToMerge.id, new task(WhatID = Master1.id, Cel_do_not_display__c = true, id = TaskToMerge.id));
                    }
                }
            }

            // Merge Transactions
            if (mapAccTransaction.get(SlaveAccount.id) != null) {
                for (cel_Transaction__c TransactionToMerge : mapAccTransaction.get(SlaveAccount.id)) {
                    LookUpListTRS.put(TransactionToMerge.id, new cel_Transaction__c(cel_AccountId__c = Master1.id, id = TransactionToMerge.id));
                }
            }

            // Merge VOC
            for (cel_VOC_Feedback__c VOCFeedbackToMerge : SlaveAccount.VOC_Feedback_Customer__r) {
                LookUpListVOC.put(VOCFeedbackToMerge.id, new cel_VOC_Feedback__c(cel_customer__c = Master1.id, id = VOCFeedbackToMerge.id));
            }

            // Merge DUE feedbacks
            for (due__Diduenjoy_Feedback__c aFeedback : SlaveAccount.due__Diduenjoy_Feedbacks__r) {
                LookUpListDueFeedbacks.put( aFeedback.id , new due__Diduenjoy_Feedback__c (due__Account__c  = Master1.id , id = aFeedback.id));
            }

            // Merge Case
            for (Case CaseToMerge : SlaveAccount.cases) {
                LookUpListCases.put(CaseToMerge.id, new case(AccountId = Master1.id, id = CaseToMerge.id));
            }

            // Merge Events
            for (Event EventToMerge : SlaveAccount.Events) {
                LookUpListEvents.put(EventToMerge.id, new Event(WhatId = Master1.id, id = EventToMerge.id));
            }

            // Merge Campaign Member Status
            for (cel_Campaign_Member_Status__c CompaignToMerge : SlaveAccount.Campaign_Member_Statuses__r) {
                LookUpListCMS.put(
                    CompaignToMerge.id,
                    new cel_Campaign_Member_Status__c(
                        cel_Member_Name__c = Master1.id,
                        id = CompaignToMerge.id,
                        cel_Contact__c = Master1.PersonContactId
                    )
                );
            }

            // Merge Clienteling_Actions_History__c from Campaign
            for (Campaign CompaignToMerge : SlaveAccount.Campaigns__r) {
                LookUpListCampaigns.put(CompaignToMerge.id, new Campaign(Clienteling_Actions_History__c = Master1.id, id = CompaignToMerge.id));
            }


            // Merge SFMC et4ae5__IndividualEmailResults__c
            if (mapAccIndivEmail.get(SlaveAccount.id) != null) {
                for (et4ae5__IndividualEmailResult__c IMRToMerge : mapAccIndivEmail.get(SlaveAccount.id)) {
                    LookUpListIMR.put(
                        IMRToMerge.id,
                        new et4ae5__IndividualEmailResult__c(et4ae5__Contact__c = Master1.PersonContactId, id = IMRToMerge.id)
                    );
                }
            }

            //Update Slaves
            SlaveAccount.RecordTypeId = slaveRecordType;

            if (
                SlaveAccount.cel_merged_slaves_salesforce__c != null &&
                SlaveAccount.cel_merged_slaves_salesforce__c != '' &&
                !MergedSlavesIDsString.contains((string) SlaveAccount.cel_merged_slaves_salesforce__c) &&
                SlaveAccount.id != Master1.id
            ) {
                MergedSlavesIDsString += (string) SlaveAccount.cel_merged_slaves_salesforce__c + ';';
            }
            if (!MergedSlavesIDsString.contains((string) SlaveAccount.id) && SlaveAccount.id != Master1.id) {
                MergedSlavesIDsString += (string) SlaveAccount.id + ';';
            }
            if (MergedSlavesIDsString.contains((string) SlaveAccount.id)) {
                SlaveAccount.cel_master_account_id__c = Master1.id;
            }

            // Merge Cegid Ids in master
            if (SlaveAccount.cel_ext_account_id__c != null) {
                if (!MergedSlavesCegidIDsString.contains((string) SlaveAccount.cel_ext_account_id__c) && SlaveAccount.id != Master1.id) {
                    MergedSlavesCegidIDsString += (string) SlaveAccount.cel_ext_account_id__c + ';';
                }
            }
            if (
                SlaveAccount.id != Master1.id &&
                SlaveAccount.cel_merged_slaves_CEGID__c != null &&
                SlaveAccount.cel_merged_slaves_CEGID__c != '' &&
                !MergedSlavesCegidIDsString.contains((string) SlaveAccount.cel_merged_slaves_CEGID__c)
            ) {
                MergedSlavesCegidIDsString += (string) SlaveAccount.cel_merged_slaves_CEGID__c + ';';
            }

            //Merge Creation Date and Source

            if (SlaveAccount.cel_creation_date__c != null && SlaveAccount.cel_creation_date__c < Master1.cel_creation_date__c) {
                Master1.cel_creation_date__c = SlaveAccount.cel_creation_date__c;
                if (SlaveAccount.cel_origine__c != null) {
                    Master1.cel_origine__c = SlaveAccount.cel_origine__c;
                }
            }

            // Put date of merge

            SlaveAccount.cel_customer_date_of_merge__c = dateTime.now();
            SlaveAccount.cel_desactivation_date__c = Date.today();

            Master1.cel_merged_slaves_salesforce__c = MergedSlavesIDsString;
            Master1.cel_merged_slaves_CEGID__c = MergedSlavesCegidIDsString;

            AccountToUpdate.put(Master1.id, Master1);
            AccountToUpdate.put(SlaveAccount.id, SlaveAccount);
        }

        if (AccountToUpdate.size() > 0) {
            WholeListAccountsToUpdate.addAll(AccountToUpdate.values());
        }
        if (LookUpListCases.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListCases.values());
        }
        if (LookUpListTRS.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListTRS.values());
        }
        if (LookUpListEvents.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListEvents.values());
        }
        if (LookUpListVOC.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListVOC.values());
        }
        if (LookUpListDueFeedbacks.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListDueFeedbacks.values());
        }
        if (LookUpListTasks.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListTasks.values());
        }
        if (LookUpListCMS.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListCMS.values());
        }
        if (LookUpListCampaigns.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListCampaigns.values());
        }
        if (LookUpListIMR.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListIMR.values());
        }

        if (WholeListAccountsToUpdate.size() > 0) {
            Database.update(WholeListAccountsToUpdate, false);
        }
    }

    public static void prepareMapsRelObjs(List<String> accountToMerge, List<Account> accountsToProcced) {
        List<cel_Transaction__c> listAllTR = [SELECT id, cel_AccountId__c FROM cel_Transaction__c WHERE cel_AccountId__c IN :accountToMerge];
        for (Account account : AccountsToProcced) {
            List<cel_Transaction__c> listTRS = new List<cel_Transaction__c>();
            for (cel_Transaction__c tr : listAllTR) {
                if (account.Id == tr.cel_AccountId__c) {
                    listTRS.add(new cel_Transaction__c(cel_AccountId__c = account.id, id = tr.id));
                }
            }
            mapAccTransaction.put(account.id, listTRS);
        }
    }
    private static void prepareMapsRelObjsIndivEmail(List<String> accountToMerge, List<Account> accountsToProcced) {
        Set<Id> personContactIDS = new Set<Id>();
        for (Account act : accountsToProcced) {
            personContactIDS.add(act.PersonContactId);
        }
        List<et4ae5__IndividualEmailResult__c> listeIndivEmail = [
            SELECT id, et4ae5__Contact__c
            FROM et4ae5__IndividualEmailResult__c
            WHERE et4ae5__Contact__c IN :personContactIDS
        ];
        for (Account account : AccountsToProcced) {
            List<et4ae5__IndividualEmailResult__c> listIE = new List<et4ae5__IndividualEmailResult__c>();
            for (et4ae5__IndividualEmailResult__c ie : listeIndivEmail) {
                if (account.PersonContactId == ie.et4ae5__Contact__c) {
                    listIE.add(new et4ae5__IndividualEmailResult__c(et4ae5__Contact__c = account.PersonContactId, id = ie.Id));
                }
            }
            mapAccIndivEmail.put(account.id, listIE);
        }
    }
}