/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 15-04-2025
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   09-09-2024   Ahmed  Jouini   CELOMS-1290 : [TECH][TASK] Review Batch BAT007_FO_TASK_REMINDER
 * 1.1   10-03-2025   Ahmed  Jouini   CELOMS-1658 : [OMS X Seamless] Modify SEAMLESS TASK "ORDER CANCELED" wording**/

public with sharing class CEL_OMS_Task_Helper {
    public CEL_OMS_Task_Helper() {
    }
    static Map<String, CEL_OMS_Task_information__mdt> taskCustomMetadata = CEL_CustomMetadataMgr.getOmsTasksMetadatas();
    static Map<id, user> mapUsers = CEL_UserMgr.getMapUsers();
    static List<Account> purchaseStore = [
        SELECT id, cel_store_code_Y2__c, cel_store_manager_email__c
        FROM Account
        WHERE RecordType.Name = 'Store' AND cel_store_code_Y2__c != '' AND cel_store_manager_email__c != ''
    ];
    public static List<String> ListOfTaskWithoutOS = new List<String>{ 'MEF', 'MPE', 'MES', 'MER', 'MCR' };

    public static Task createTask(
        OrderSummary orderSum,
        FulfillmentOrder fo,
        String whatId,
        String whoId,
        String ownerId,
        String spokenLanguage,
        String actionType,
        String recordType,
        String orderDeliveryGroupSummaryId
    ) {
        Task aTask = new Task();
        try {
            Nebula.Logger.info('#### OMS CREATE TASK HELPER - params : ' + 'params');
            CEL_OMS_Task_information__mdt metadata = taskCustomMetadata.get(actionType);
            //Create Task

            aTask.OwnerId = (String.isBlank(ownerId)) ? UserInfo.getUserId() : (Id) ownerId;
            aTask.cel_action_type__c = (String.isBlank(actionType)) ? null : actionType;
            aTask.WhatId = (String.isBlank(whatId)) ? null : whatId;
            aTask.WhoId = (String.isBlank(whoId)) ? null : whoId;
            aTask.cel_omni_order_id__c = orderSum.OrderNumber;
            if (ListOfTaskWithoutOS.contains(actionType)) {
                aTask.cel_order_summary__c = null;
            } else {
                aTask.cel_order_summary__c = orderSum.Id;
            }
            if (fo == null) {
                aTask.cel_fulfillment_order__c = null;
            } else {
                aTask.cel_fulfillment_order__c = fo.Id;
            }
            // aTask.cel_fulfillment_order__c = (String.isBlank(fo.Id)) ? null : fo.Id;
            aTask.cel_order_delivery_group_summary__c = (String.isBlank(orderDeliveryGroupSummaryId)) ? null : orderDeliveryGroupSummaryId;
            aTask.Type = 'ADT';
            aTask.cel_owner_store__c = fo?.FulfilledFromLocation.cel_store_external_reference__c;
            aTask.CurrencyIsoCode = orderSum.CurrencyIsoCode;

            if (metadata != null) {
                aTask.ActivityDate = setDate(date.today(), metadata, 'cel_due_date__c');
                aTask.cel_End_Date__c = ConvertDateWhithinTimeZone(setDate(date.today(), metadata, 'cel_end_date__c'), aTask.OwnerId);
                translateTask(aTask, spokenLanguage, metadata, orderSum, fo);
            }

            // recordType
            if (!String.isBlank(recordType)) {
                if (recordType == 'cel_clienteling_task') {
                    aTask.recordtypeId = Schema.SObjectType.task.getRecordTypeInfosByDeveloperName().get('cel_clienteling_task').getRecordTypeId();
                    aTask.cel_origin__c = 'SOM';
                    aTask.cel_Customer_Task_Type__c = 'OMN';
                } else if (recordType == 'cel_som_monitoring') {
                    aTask.recordtypeId = Schema.SObjectType.task.getRecordTypeInfosByDeveloperName().get('cel_som_monitoring').getRecordTypeId();
                    aTask.cel_Activity_Status__c = 'DONE';
                    aTask.Status = 'CLOSED';
                }
            }
        } catch (Exception e) {
            Nebula.Logger.error(e.getMessage());
        }

        return aTask;
    }

    public static void translateTask(
        Task aTask,
        String spokenLanguage,
        CEL_OMS_Task_information__mdt metadata,
        OrderSummary orderSum,
        FulfillmentOrder fo
    ) {
        String spokenLang = (String.isBlank(spokenLanguage)) ? 'ENG' : spokenLanguage;

        aTask.Subject = translateTask('cel_subject_', spokenLang, metadata);
        aTask.Description = translateTask('cel_description_', spokenLang, metadata);
        String langCode = CEL_OMS_Utils.mapSpokenLangToSFLanguage(spokenLang);
        String entityLabel;

        if (aTask.cel_fulfillment_order__c != null) {
            // on fais pas le test avec Label.translationExists methode parce que si le trad n'existe pas il envoi la valeur par defaut qui est (fullfiment order)
            entityLabel = System.Label.get(null, CEL_OMS_Constants.LABEL_FULFIIMENT, langCode);
            aTask.Description = aTask.Description
                .replace('[ENTITY_TYPE]', entityLabel)
                .replace('[ENTITY_ID]', fo.cel_fulfillment_order_external_id__c)
                .replace('[AMOUNT]', String.valueOf(fo.GrandTotalAmount != null ? fo.GrandTotalAmount : 0))
                .replace('[DEVISE]', String.isNotBlank(fo.CurrencyIsoCode) ? fo.CurrencyIsoCode : 'EUR');
        } else {
            entityLabel = System.Label.get(null, CEL_OMS_Constants.LABEL_ORDER, langCode);
            aTask.Description = aTask.Description
                .replace('[ENTITY_TYPE]', entityLabel)
                .replace('[ENTITY_ID]', orderSum.OrderNumber)
                .replace('[AMOUNT]', String.valueOf(orderSum.GrandTotalAmount != null ? orderSum.GrandTotalAmount : 0))
                .replace('[DEVISE]', String.isNotBlank(orderSum.CurrencyIsoCode) ? orderSum.CurrencyIsoCode : 'EUR');
        }

        if (hasMultiFONotCanceled(orderSum.FulfillmentOrders, aTask.cel_action_type__c)) {
            aTask.Description = String.join(
                new List<String>{ aTask.Description, translateTask('cel_additional_description_', spokenLang, metadata) },
                ' '
            );
        }
    }
    public static String translateTask(String fieldName, String spokenLang, CEL_OMS_Task_information__mdt metadata) {
        String metadataField = (spokenLang == null || !hasSObjectField(fieldName + spokenLang + '__c', metadata))
            ? String.join(new List<String>{ fieldName, 'ENG__c' }, '')
            : String.join(new List<String>{ fieldName, spokenLang, '__c' }, '');
        return (String) metadata.get(metadataField);
    }

    public static void translateTaskFromList(List<Task> aTasks) {
        Set<Id> oslist = new Set<Id>();
        Set<Id> folist = new Set<Id>();
        Set<Id> ownerList = new Set<Id>();
        Map<Id, OrderSummary> orderSummaryMap = new Map<Id, OrderSummary>();
        Map<Id, FulfillmentOrder> fulfillmentOrderMap = new Map<Id, FulfillmentOrder>();
        Map<Id, User> ownerMap = new Map<Id, User>();
        for (Task task : aTasks) {
            oslist.add(task.cel_order_summary__c);
            folist.add(task.cel_fulfillment_order__c);
            ownerList.add(task.OwnerId);
        }
        //Get the map of OS
        for (OrderSummary os : CEL_DM001_OrderSummary.getByIds(oslist)) {
            orderSummaryMap.put(os.Id, os);
        }
        //Get the map of FO
        for (FulfillmentOrder fo : CEL_DM003_FulfillmentOrder.getByIds(folist)) {
            fulfillmentOrderMap.put(fo.Id, fo);
        }
        //Get the map of Users
        for (User user : [SELECT Id, Name, cel_Retail_User_Spoken_Language__c FROM User WHERE Id IN :ownerList]) {
            ownerMap.put(user.Id, user);
        }
        for (Task task : aTasks) {
            CEL_OMS_Task_information__mdt meta = taskCustomMetadata.get(task.cel_action_type__c);
            FulfillmentOrder fo = fulfillmentOrderMap.get(task.cel_fulfillment_order__c);
            OrderSummary os = orderSummaryMap.get(task.cel_order_summary__c);
            String spokenLang = ownerMap.get(task.OwnerId)?.cel_Retail_User_Spoken_Language__c;
            translateTask(task, spokenLang, meta, os, fo);
        }
    }

    public static boolean hasSObjectField(String fieldName, SObject sObj) {
        return sObj.getSobjectType().getDescribe().fields.getMap().keySet().contains(fieldName.toLowerCase());
    }

    public static date ConvertDateWhithinTimeZone(date dt, Id ownerId) {
        if (mapUsers.containsKey(ownerId) && dt != null) {
            Date ConvertedDate = Date.valueOf(
                Datetime.newInstanceGmt(dt.year(), dt.month(), dt.day(), 0, 0, 0)
                    .format('yyyy-MM-dd', String.valueof(mapUsers.get(ownerId).TimeZoneSidKey))
            );
            return ConvertedDate;
        }
        return dt;
    }

    public static Date setDate(Date taskDate, CEL_OMS_Task_information__mdt metadata, String apiName) {
        if (metadata != null && metadata.get(apiName) != null && taskDate != null) {
            return taskDate.adddays(Integer.valueOf(metadata.get(apiName)));
        }
        return null;
    }

    /**
     * @description
     * @author Ahmed JOUINI | 10-03-2025
     * @param List<FulfillmentOrder> fulfillmentOrders
     * @param String actionType
     * @return boolean
     **/
    public static boolean hasMultiFONotCanceled(List<FulfillmentOrder> fulfillmentOrders, String actionType) {
        if (fulfillmentOrders == null || fulfillmentOrders.isEmpty()) {
            return false;
        }

        Integer cancelledFulfillmentCount = 0;
        for (FulfillmentOrder fOrder : fulfillmentOrders) {
            if (fOrder.Status == CEL_OMS_Constants.status_canceled || fOrder.Status == CEL_OMS_Constants.status_rejected) {
                cancelledFulfillmentCount++;
            }
        }

        Integer remainingFOCount = fulfillmentOrders.size() - cancelledFulfillmentCount;

        // Check ActionType est 'COC'
        if (actionType == 'COC') {
            return remainingFOCount >= 1; // At least one non-canceled FO is enough
        }

        return remainingFOCount > 1;
    }

    static User getUserField(String fieldName, String fieldValue) {
        for (User aUser : mapUsers.values()) {
            if (aUser.get(fieldName) == fieldValue) {
                return aUser;
            }
        }
        return null;
    }

    /**
     * @description
     * @author Quentin Debauaudringhien | 10-04-2025
     * @param userId
     * @param orderSum
     * @return String
     **/
    public static User checkIfUserIsActive(String userId, String purshaseSACode, OrderSummary orderSum) {
        User aUser;
        if (!String.isEmpty(userId)) {
            aUser = mapUsers.get(userId);
        } else if (String.isEmpty(userId) && !String.isEmpty(purshaseSACode)) {
            aUser = getUserField('cel_CEGID_Retail_User_Code__c', purshaseSACode);
        }
        if (aUser != null) {
            return aUser;
        } else {
            return returnStoreManager(orderSum);
        }
    }

    public static User returnStoreManager(OrderSummary orderSum) {
        for (Account aStore : purchaseStore) {
            if (aStore.cel_store_code_Y2__c == orderSum.cel_purchase_store__c) {
                User aUser = getUserField('Email', aStore.cel_store_manager_email__c);
                if (aUser != null) {
                    return aUser;
                }
            }
        }
        Nebula.Logger.info('Inactive user and cel_store_manager_email__c not filled on the store, Task not created');
        return null;
    }
}