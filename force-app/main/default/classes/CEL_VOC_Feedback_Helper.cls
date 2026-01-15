public with sharing class CEL_VOC_Feedback_Helper {
    public CEL_VOC_Feedback_Helper() {
    }

    public static void salesBeforeInsert(List<cel_VOC_Feedback__c> newItems) {
        List<cel_VOC_Feedback__c> listFeedbackToUpdate = new List<cel_VOC_Feedback__c>();
        Map<String, cel_VOC_Feedback__c> mapExtAccountVOC = new Map<String, cel_VOC_Feedback__c>();
        Map<String, String> mapExtAccountIdAccount = new Map<String, string>();
        Set<Id> acountsID = new Set<Id>();
        Set<String> saleAssociateID = new Set<String>();
        for (cel_VOC_Feedback__c aVOC : newItems) {
            if (aVoc.cel_sale_associate_login__c != null) {
                saleAssociateID.add(aVoc.cel_sale_associate_login__c);
            }
        }
        Map<String, Id> mapCEGID_RetailUsers = getMapCEGID_RetailUsers(saleAssociateID);
        for (cel_VOC_Feedback__c aVOC : newItems) {
            if (aVoc.cel_sale_associate_login__c != null) {
                if (mapCEGID_RetailUsers.get(aVoc.cel_sale_associate_login__c) != null) {
                    aVoc.OwnerId = mapCEGID_RetailUsers.get(aVoc.cel_sale_associate_login__c);
                }
            }
            if (aVOC.cel_customer__c == null) {
                mapExtAccountVOC.put(aVOC.cel_related_customer__c, aVOC);
                acountsID.add(aVOC.cel_related_customer__c);
            } else {
                acountsID.add(aVOC.cel_customer__c);
            }
        }
        List<Account> Accounts = getAccounts(mapExtAccountVOC);
        Map<Id, Account> mapAccount = getMapAccounts(acountsID);
        for (Account aAccount : Accounts) {
            if (aAccount.recordtypeid == CEL_Constants.peronAccountRtID) {
                mapExtAccountIdAccount.put(aAccount.id, aAccount.id);
            } else {
                mapExtAccountIdAccount.put(aAccount.id, aAccount.cel_master_account_id__c);
            }
        }
        for (cel_VOC_Feedback__c bVOC : newItems) {
            bVOC.cel_customer__c = mapExtAccountIdAccount.get(bVOC.cel_related_customer__c);
            bVOC.cel_local_tourist_tracking__c = bVOC.cel_is_local_customer__c;
            Account relatedCustomer = mapAccount.get(bVOC.cel_related_customer__c);
            if (relatedCustomer != null) {
                bVOC.cel_segmentation_tracking__c = relatedCustomer.cel_segmentation__c;
            }
        }
    }

    public static void cscBeforeInsert(List<cel_VOC_Feedback__c> newItems) {
        Set<Id> casesID = new Set<Id>();
        Set<String> userNames = new Set<String>();
        for (cel_VOC_Feedback__c aVoc : newItems) {
            if (aVoc.cel_case__c != null) {
                casesID.add(aVoc.cel_case__c);
                userNames.add(aVoc.cel_advisor_name__c);
            }
        }
        Map<String, Id> mapUsers = getUserFromName(userNames);
        Map<Id, Case> mapCases = getMapCases(casesID);
        Map<Id, Account> mapAccount = getAccountsFirst(casesID);
        for (cel_VOC_Feedback__c aVoc : newItems) {
            //Fill VOC customer & related customer :  through the CaseId / Type : Account
            if (mapCases.containskey(aVoc.cel_case__c)) {
                Case aCase = mapCases.get(aVoc.cel_case__c);
                if (aCase.AccountId != null) {
                    aVoc.cel_customer__c = aCase.AccountId;
                    aVoc.cel_related_customer__c = aCase.AccountId;
                    //Fill VOC segmentation : retrieve the segmentation through the client account
                    if (mapAccount.containskey(aCase.AccountId)) {
                        Account aAccount = mapAccount.get(aCase.AccountId);
                        aVoc.cel_segmentation_tracking__c = aAccount.cel_segmentation__c;
                    }
                }
            }
            //fill VOS OwnerId : retrieve the User ID through the cel_advisor_name
            if (mapUsers.containskey(aVoc.cel_advisor_name__c))
                aVoc.OwnerId = mapUsers.get(aVoc.cel_advisor_name__c);
        }
    }

    public static void salesAfterInsert(List<cel_VOC_Feedback__c> newItems) {
        updateBadGradeDate(newItems, 'cel_last_retail_voc_bad_grade_date__c');
    }
    public static void cscAfterInsert(List<cel_VOC_Feedback__c> newItems) {
        updateBadGradeDate(newItems, 'cel_last_csc_voc_bad_grade_date__c');
    }

    public static MAp<string, Id> getMapCEGID_RetailUsers(Set<String> saleAssociateID) {
        Map<string, Id> mapCEGID_RetailUsers = new Map<string, Id>();
        List<user> users = [
            SELECT id, cel_CEGID_Retail_User_Code__c
            FROM user
            WHERE isactive = TRUE AND cel_CEGID_Retail_User_Code__c IN :saleAssociateID
        ];
        for (user u : users) {
            mapCEGID_RetailUsers.put(u.cel_CEGID_Retail_User_Code__c, u.Id);
        }
        return mapCEGID_RetailUsers;
    }
    public static List<Account> getAccounts(Map<String, cel_VOC_Feedback__c> mapExtAccountVOC) {
        return [SELECT id, recordtypeid, cel_ext_account_id__c, cel_master_account_id__c FROM account WHERE id IN :mapExtAccountVOC.keySet()];
    }

    public static Map<Id, Account> getMapAccounts(Set<Id> accountIds) {
        return new Map<Id, Account>(
            [
                SELECT
                    id,
                    cel_local_customer__c,
                    cel_customer_main_store__c,
                    cel_main_SA__c,
                    cel_segmentation__c,
                    cel_Last_interaction_Date__c,
                    cel_last_voc_responsed__c,
                    cel_sales_associate_voc__c,
                    cel_last_csc_voc_bad_grade_date__c,
                    cel_last_retail_voc_bad_grade_date__c
                FROM account
                WHERE id IN :accountIds
            ]
        );
    }
    public static Map<String, Id> getUserFromName(Set<String> userNames) {
        Map<String, List<User>> mapUsers = new Map<String, List<User>>();
        Map<String, Id> mapFinalUsers = new Map<String, Id>();
        List<User> listeUsers = [SELECT Id, Name FROM User WHERE Name IN :userNames];

        for (User user : listeUsers) {
            if (mapUsers.containsKey(user.Name)) {
                List<User> users = mapUsers.get(user.Name);
                users.add(user);
            } else {
                mapUsers.put(user.Name, new List<User>{ user });
            }
        }

        for (String userName : mapUsers.keySet()) {
            List<User> userList = mapUsers.get(userName);
            if (userList.size() == 1) {
                mapFinalUsers.put(userName, userList.get(0).Id);
            }
        }
        return mapFinalUsers;
    }

    public static Map<Id, Case> getMapCases(Set<Id> casesID) {
        return new Map<Id, Case>([SELECT id, AccountId FROM Case WHERE id IN :casesID]);
    }
    public static Map<Id, Account> getAccountsFirst(Set<Id> casesID) {
        return new Map<Id, Account>([SELECT id, cel_segmentation__c FROM Account WHERE id IN (SELECT accountid FROM case WHERE id IN :casesID)]);
    }

    public static void updateBadGradeDate(List<cel_VOC_Feedback__c> newItems, String dateApiName) {
        Set<Id> accountsID = new Set<Id>();
        for (cel_VOC_Feedback__c aVOC : newItems) {
            if (aVOC.cel_bad_grade__c == true && aVOC.cel_answer_date__c != null) {
                accountsID.add(aVOC.cel_customer__c);
            }
        }
        Map<Id, Account> mapAccount = getMapAccounts(accountsID);
        List<Account> accounts = new List<Account>();
        for (cel_VOC_Feedback__c aVOC : newItems) {
            if (aVOC.cel_bad_grade__c == true && aVOC.cel_answer_date__c != null) {
                Account aAccount = mapAccount.get(aVOC.cel_customer__c);
                if (
                    aAccount != null &&
                    (aAccount.get(dateApiName) == null ||
                    (aAccount.get(dateApiName) != null &&
                    (date) aAccount.get(dateApiName) < aVOC.cel_answer_date__c))
                ) {
                    aAccount.put(dateApiName, aVOC.cel_answer_date__c);
                    accounts.add(aAccount);
                }
            }
        }
        if (accounts.size() > 0) {
            ObjectUtilDuplicated.UpdateComingFromInsert = true;
            update accounts;
        }
    }
}