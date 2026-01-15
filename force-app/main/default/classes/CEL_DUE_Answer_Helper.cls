public class CEL_DUE_Answer_Helper {
    static List<User> activeUsersList = [
        SELECT Id, cel_CEGID_Retail_User_Code__c, cel_Retail_User_Spoken_Language__c
        FROM User
        WHERE IsActive = TRUE AND cel_user_employee_status__c = 'ATE' AND (NOT NAME LIKE '%Interface User%') AND (NOT NAME LIKE '%ssis%')
    ];    
    static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    public CEL_DUE_Answer_Helper() {
    }

    public static void getRelatedFeedbacks(Set<Id> idsFeedbacks) {
        Set<Id> accountIds = new Set<Id>();
        set<id> usersID = new Set<Id>();
        List<Task> tasksToInsert = new List<Task>();
        List<due__Diduenjoy_Feedback__c> updateRetailBadGradeDate = new List<due__Diduenjoy_Feedback__c>();
        List<due__Diduenjoy_Feedback__c> updateASQBadGradeDate = new List<due__Diduenjoy_Feedback__c>();
        List<due__Diduenjoy_Feedback__c> feedbacks = getFeedbacks(idsFeedbacks); 
        Map<String, User> mapUsers = new Map<String, User>();
        Map<Id, User> getActiveUsersMap = new Map<Id, User>();
        for (User aUser : activeUsersList) {
            mapUsers.put(aUser.cel_CEGID_Retail_User_Code__c, aUser);
            getActiveUsersMap.put(aUser.Id, aUser);
        }
        for (due__Diduenjoy_Feedback__c aFeedback : feedbacks) {
            Double score = aFeedback.due__Diduenjoy_Answers__r.get(0).due__Score__c;
            if (aFeedback.RecordTypeId == CEL_Constants.dueAfterSalesRecordTypeId && score <= 6) {
                usersID.add(aFeedback.due__Case__r.CreatedById);
            } else if (aFeedback.RecordTypeId == CEL_Constants.dueRetailRecordTypeId && score <= 6) {
                usersID.add(aFeedback.due__Account__r.OwnerId);
            }
        }
        Map<String, Contact> mapContacts = CEL_UserMgr.getMapContact(usersID);
        for (due__Diduenjoy_Feedback__c aFeedback : feedbacks) {
            Id anOwerId;
            Id aWhoId;
            String taskType;
            Double score = aFeedback.due__Diduenjoy_Answers__r.get(0).due__Score__c;
            if (aFeedback.RecordTypeId == CEL_Constants.dueAfterSalesRecordTypeId) {
                if (score >= 9) {
                    taskType = 'VOC-GG-DUE-ASQ';
                    anOwerId = getActiveUsersMap.get(aFeedback.due__Case__r.CreatedById)?.Id;
                } else if (score <= 6 && aFeedback.due__Case__r.cel_ccare_claim_source__r?.cel_store_code_Y2__c != null) {
                    taskType = 'VOC-BG-DUE-ASQ';
                    //Task's owner is the store manager or the departement store manage of the case's creation store
                    anOwerId = CEL_ReassignedSATriggerHandler.getSM(aFeedback.due__Case__r.cel_ccare_claim_source__r.cel_store_code_Y2__c)?.Id;
                    //the contact associated with the Case's createdBy
                    Contact aContact = CEL_UserMgr.getContactFromUser(mapContacts, aFeedback.due__Case__r?.CreatedById);
                    if (aContact != null) {
                        aWhoId = aContact.Id;
                    }
                    //Used to fill last after sales bad grade date on Account
                    updateASQBadGradeDate.add(aFeedback);
                }
            } else if (aFeedback.RecordTypeId == CEL_Constants.dueRetailRecordTypeId) {
                if (score >= 9 && !String.isEmpty(aFeedback.due__Custom_2__c) && mapUsers.containsKey(aFeedback.due__Custom_2__c)) {
                    taskType = 'VOC-GG-DUE-RET';
                    anOwerId = mapUsers.get(aFeedback.due__Custom_2__c)?.Id;
                } else if (score <= 6 && aFeedback.cel_transaction_id__r.cel_store__r?.cel_store_code_Y2__c != null) {
                    taskType = 'VOC-BG-DUE-RET';
                    //Task's owner is the store manager or the departement store manage of the transaction's store
                    anOwerId = CEL_ReassignedSATriggerHandler.getSM(aFeedback.cel_transaction_id__r.cel_store__r.cel_store_code_Y2__c)?.Id;
                    //the contact associated with the account's owner (SA)
                    if (mapUsers.containsKey(aFeedback.due__Custom_2__c)){
                        Contact aContact = CEL_UserMgr.getContactFromUser(mapContacts, mapUsers.get(aFeedback.due__Custom_2__c)?.Id);
                        if (aContact != null) {
                            aWhoId = aContact.Id;
                        }
                    }
                    
                    //Used to fill last retail bad grade date on Account
                    updateRetailBadGradeDate.add(aFeedback);
                }
            }
            if (anOwerId != null) {
                Task taskToAdd = CEL_Task_Helper.createTask(
                    taskMetadataMap.get(taskType),
                    anOwerId,
                    taskType,
                    date.newinstance(aFeedback.Createddate.year(), aFeedback.Createddate.month(), aFeedback.Createddate.day()),
                    aFeedback.due__Account__c,
                    aWhoId,
                    aFeedback.cel_transaction_id__c,
                    null,
                    CEL_Constants.TaskClientelingID,
                    null
                );
                taskToAdd.cel_ccare_case__c = aFeedback.due__Case__c;
                taskToAdd.cel_diduenjoy_feedback__c = aFeedback.Id;
                tasksToInsert.add(taskToAdd);
            }
        }

        if (updateRetailBadGradeDate.size() > 0) {
            updateBadGradeDate(json.Serialize(updateRetailBadGradeDate), 'cel_last_retail_voc_bad_grade_date__c');
        }
        if (updateASQBadGradeDate.size() > 0) {
            updateBadGradeDate(json.Serialize(updateASQBadGradeDate), 'cel_last_after_sales_voc_bad_grade_date__c');
        }
        if (tasksToInsert.size() > 0) {
            insertFeedbackTasks(json.Serialize(tasksToInsert));
        }
    }

    @Future
    public static void updateBadGradeDate(String ListFeedbacks, String dateApiName) {
        List<due__Diduenjoy_Feedback__c> feedbacks = (List<due__Diduenjoy_Feedback__c>) JSON.deserialize(
            ListFeedbacks,
            List<due__Diduenjoy_Feedback__c>.class
        );
        Set<Id> accountsID = new Set<Id>();
        for (due__Diduenjoy_Feedback__c aFeedback : feedbacks) {
            accountsID.add(aFeedback.due__Account__c);
        }
        Map<Id, Account> mapAccount = getMapAccounts(accountsID);
        List<Account> accounts = new List<Account>();
        for (due__Diduenjoy_Feedback__c aFeedback : feedbacks) {
            Date myDate = date.newinstance(aFeedback.Createddate.year(), aFeedback.Createddate.month(), aFeedback.Createddate.day());
            if (mapAccount.containsKey(aFeedback.due__Account__c)) {
                Account aAccount = mapAccount.get(aFeedback.due__Account__c);

                if (
                    aAccount != null &&
                    (aAccount.get(dateApiName) == null || (aAccount.get(dateApiName) != null && (date) aAccount.get(dateApiName) < myDate))
                ) {
                    aAccount.put(dateApiName, myDate);
                    accounts.add(aAccount);
                }
            }
        }
        if (accounts.size() > 0) {
            ObjectUtilDuplicated.UpdateComingFromInsert = true;
            update accounts;
        }
    }

    @future
    public static void insertFeedbackTasks(String tasksToInsert) {
        List<Task> tasks = (List<Task>) JSON.deserialize(tasksToInsert, List<Task>.class);
        insert tasks;
    }

    public static Map<Id, Account> getMapAccounts(Set<Id> accountIds) {
        return new Map<Id, Account>(
            [SELECT id, cel_last_after_sales_voc_bad_grade_date__c, cel_last_retail_voc_bad_grade_date__c FROM account WHERE id IN :accountIds]
        );
    }

    public static List<due__Diduenjoy_Feedback__c> getFeedbacks(Set<Id> idsFeedbacks) {
        return [
            SELECT
                Id,
                RecordTypeId,
                CreatedDate,
                due__Case__c,
                due__Case__r.CreatedById,
                due__Case__r.cel_ccare_claim_source__r.cel_store_code_Y2__c,
                (SELECT Id, due__Score__c FROM due__Diduenjoy_Answers__r WHERE due__Step__c = 0 AND due__Position__c = 0),
                cel_NPS_score__c,
                cel_bad_grade__c,
                due__Account__c,
                due__Account__r.cel_customer_main_store__c,
                due__Account__r.OwnerId,
                cel_transaction_id__c,
                cel_transaction_id__r.cel_store__r.cel_store_code_Y2__c,
                due__Custom_2__c
            FROM due__Diduenjoy_Feedback__c
            WHERE
                Id IN :idsFeedbacks
                AND due__Account__r.RecordTypeId = :CEL_Constants.peronAccountRtID
                AND due__Account__r.OwnerId IN :activeUsersList
        ];
    }
}