public with sharing class CEL_TrackingLineTriggerHandler extends TriggerHandler {
    private List<cel_tracking_line__c> newList;
    private Map<Id, cel_tracking_line__c> oldMap;
    Set<String> productSKU = new Set<String>();
    Set<String> trakingLineKeys = new Set<String>();
    Set<String> taskTrakingLineKeys = new Set<String>();
    private Map<String, cel_task_tracking_line__c> taskTrackingLineMap = new Map<String, cel_task_tracking_line__c>();
    private Map<String, Boolean> hasActiveTrackingLines = new Map<String, Boolean>();
    List<cel_task_tracking_line__c> taskTrackingLineToCreate = new List<cel_task_tracking_line__c>();
    List<String> activeTrackingStatus = new List<String>{ 'ACT', 'ALE' };
    List<String> cancelledTrackingStatus = new List<String>{ 'AUT', 'MAN' };
    Map<String, Task> taskToUpsert = new Map<String, Task>();
    Map<String, Task> taskToUpdate = new Map<String, Task>();
    static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    static Map<id, user> mapUsers = CEL_UserMgr.getMapUsers();
    static cel_content_omni_task__mdt taskBisSubject = [
        SELECT cel_subject_EN__c, cel_subject_CHI_S__c, cel_subject_CHI_TR__c, cel_subject_JP__c, cel_subject_KOR__c
        FROM cel_content_omni_task__mdt
        WHERE DeveloperName = 'Task_BIS_Translation'
    ];

    public CEL_TrackingLineTriggerHandler() {
        this.newList = (List<cel_tracking_line__c>) Trigger.new;
        this.oldMap = (Map<Id, cel_tracking_line__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_TrackingLineTriggerHandler';
    }

    public override void beforeInsert() {
        initKeys();
        linkProductIfFoundToTrakingLine();
        createTaskTraking();
        updateTaskTrakingOnTrakingLine();
        updateExternalId();
        initCustomerCreatedDate();
        updateCurrency();
        CEL_SRV014_PreOrder_Helper.linkTrackingListToPreOrdrCampaign(this.newList);
    }

    public override void afterInsert() {
        createWishLists();
        populateCustomerLastTrakCreationDate();
        createGNOTask();
        CEL_SRV014_PreOrder_Helper.checkPreOrderCampaign(this.newList);
    }

    public override void beforeUpdate() {
        initAlertDate();
        updateTrakingLineStatus();
        updateExternalId();
        updateCurrency();
    }

    public override void afterUpdate() {
        initKeys();
        manageTaskCreation();
    }

    private void initKeys() {
        Set<Id> taskTrakingIds = new Set<Id>();
        for (cel_tracking_line__c trakingLine : newList) {
            if (!String.isEmpty(trakingLine.cel_sku__c)) {
                productSKU.add(trakingLine.cel_sku__c);
            }
            taskTrakingLineKeys.add(getTaskTrakingKeyFromTrackingLine(trakingLine));
            trakingLineKeys.add(getKeyFromTrackingLine(trakingLine));
        }
        for (cel_task_tracking_line__c taskTrakingLine : [
            SELECT Id, cel_sku__c, cel_product__c, cel_store_code__c, ownerId, cel_external_id__c
            FROM cel_task_tracking_line__c
            WHERE cel_external_id__c IN :taskTrakingLineKeys
        ]) {
            taskTrackingLineMap.put(taskTrakingLine.cel_external_id__c, taskTrakingLine);
            taskTrakingIds.add(taskTrakingLine.Id);
        }
        for (AggregateResult ar : [
            SELECT cel_task_tracking_line__c
            FROM cel_tracking_line__c
            WHERE cel_tracking_status__c = 'ALE' AND cel_task_tracking_line__c IN :taskTrakingIds
            GROUP BY cel_task_tracking_line__c
            HAVING count(ID) > 0
        ]) {
            hasActiveTrackingLines.put(String.valueOf(ar.get('cel_task_tracking_line__c')), true);
        }
    }

    private void linkProductIfFoundToTrakingLine() {
        if (!productSKU.isEmpty()) {
            Map<String, ID> products = new Map<String, ID>();
            for (Product2 product : [SELECT Id, cel_id_sku__c FROM Product2 WHERE cel_id_sku__c IN :productSKU]) {
                products.put(product.cel_id_sku__c, product.Id);
            }
            for (cel_tracking_line__c trakingLine : newList) {
                trakingLine.cel_product__c = products.get(trakingLine.cel_sku__c);
            }
        }
    }

    private void createTaskTraking() {
        try {
            for (cel_tracking_line__c trakingLine : newList) {
                String key = getTaskTrakingKeyFromTrackingLine(trakingLine);
                cel_task_tracking_line__c taskTrakingLine = taskTrackingLineMap.get(key);
                if (taskTrakingLine == null) {
                    taskTrakingLine = new cel_task_tracking_line__c(
                        cel_sku__c = trakingLine.cel_sku__c,
                        cel_product__c = trakingLine.cel_product__c,
                        cel_store_code__c = trakingLine.cel_store_code__c,
                        ownerId = trakingLine.ownerId,
                        cel_external_id__c = key
                    );
                    taskTrackingLineMap.put(key, taskTrakingLine);
                    taskTrackingLineToCreate.add(taskTrakingLine);
                }
            }
            if (!taskTrackingLineToCreate.isEmpty()) {
                Database.UpsertResult[] ur = Database.upsert(taskTrackingLineToCreate, cel_task_tracking_line__c.Fields.cel_external_id__c, false);
            }
        } catch (Exception exp) {
            System.debug(LoggingLevel.WARN, exp.getMessage());
        }
    }

    private void updateTaskTrakingOnTrakingLine() {
        for (cel_tracking_line__c trakingLine : newList) {
            String key = getTaskTrakingKeyFromTrackingLine(trakingLine);
            cel_task_tracking_line__c taskTrakingLine = taskTrackingLineMap.get(key);
            if (taskTrakingLine != null) {
                trakingLine.cel_task_tracking_line__c = taskTrakingLine.Id;
            }
        }
    }

    private void updateTrakingLineStatus() {
        for (cel_tracking_line__c trakingLine : newList) {
            //Back in Stock
            if (backInStock(trakingLine)) {
                trakingLine.cel_tracking_status__c = 'ALE';
                if (trakingLine.cel_tracking_line_alert_date__c == null) {
                    trakingLine.cel_tracking_line_alert_date__c = Date.today();
                }
            }
            //Out of stock
            if (outOfStock(trakingLine)) {
                //SWITCH TRACKING LINE STATUS FROM ALERT TO ACTIVE
                if (trakingLine.cel_tracking_status__c == 'ALE') {
                    trakingLine.cel_tracking_status__c = 'ACT';
                }
            }
            if (trakingLine.cel_tracking_status__c == 'ALE' && trakingLine.cel_channel__c == 'ECO') {
                trakingLine.cel_tracking_status__c = 'CLS';
            }
        }
    }
    public void initCustomerCreatedDate() {
        for (cel_tracking_line__c trakingLine : newList) {
            if (trakingLine.cel_customer_creation_date__c == null) {
                trakingLine.cel_customer_creation_date__c = Datetime.now();
            }
        }
    }
    private void updateExternalId() {
        for (cel_tracking_line__c trakingLine : newList) {
            if (trakingLine.cel_tracking_status__c != null && activeTrackingStatus.contains(trakingLine.cel_tracking_status__c)) {
                trakingLine.cel_external_id__c = getKeyFromTrackingLine(trakingLine);
            } else {
                trakingLine.cel_external_id__c = null;
            }
        }
    }

    public static String getTaskTrakingKeyFromTrackingLine(cel_tracking_line__c trakingLine) {
        List<String> keyFields = new List<String>{ trakingLine.cel_sku__c, trakingLine.cel_store_code__c, trakingLine.ownerId };
        return String.join(keyFields, '-');
    }

    public static String getKeyFromTrackingLine(cel_tracking_line__c trakingLine) {
        List<String> keyFields = new List<String>{
            trakingLine.cel_sku__c,
            trakingLine.cel_store_code__c,
            trakingLine.ownerId,
            trakingLine.cel_customer__c
        };
        return String.join(keyFields, '-');
    }

    private void manageTaskCreation() {
        Map<String, Task> pendingTask = new Map<String, Task>();
        for (Task activeTask : [SELECT Id, cel_external_id__c FROM Task WHERE Status = 'OPEN' AND cel_external_id__c IN :taskTrakingLineKeys]) {
            pendingTask.put(activeTask.cel_external_id__c, activeTask);
        }
        for (cel_tracking_line__c trakingLine : newList) {
            if (trakingLine.cel_channel__c == 'ECO') {
                continue;
            }
            Task activeTask = pendingTask.get(getTaskTrakingKeyFromTrackingLine(trakingLine));
            //Back in Stock
            if (backInStock(trakingLine)) {
                if (activeTask == null) {
                    createTask(trakingLine);
                }
            }
            //Out of stock or Cancelled Traking Line
            if (outOfStock(trakingLine) || cancelledTrackingStatus.contains(trakingLine.cel_tracking_status__c)) {
                //IS THERE ACTIVE TASK
                if (activeTask != null) {
                    //IS THERE ACTIVE TRACKING LINES
                    if (hasActiveTrackingLines.get(trakingLine.cel_task_tracking_line__c) == null) {
                        //NO MORE ACTIVE TRACKING LINES
                        closeTask(activeTask);
                    } //ELSE DO NOTHING
                }
            }
        }
        if (!taskToUpsert.values().isEmpty()) {
            Database.UpsertResult[] ur = Database.upsert(taskToUpsert.values(), Task.Fields.cel_external_id__c, false);
        }
        if (!taskToUpdate.values().isEmpty()) {
            update taskToUpdate.values();
        }
    }

    private void createTask(cel_tracking_line__c trakingLine) {
        Task aTask;

        if (trakingLine.cel_channel__c == 'SPO') {
            aTask = CEL_Task_Helper.createTask(
                taskMetadataMap.get('bis_preorder_meta'),
                trakingLine.OwnerId,
                'BIS-PR',
                Date.today(),
                null,
                null,
                null,
                null,
                CEL_Constants.TaskClientelingID,
                null
            );
            aTask.cel_external_id__c = getTaskTrakingKeyFromTrackingLine(trakingLine);
            aTask.cel_tracking_line__c = trakingLine.cel_task_tracking_line__c;
            aTask.cel_product_sku__c = trakingLine.cel_sku__c;
        } else {
            aTask = CEL_TaskMgr.createTrackingLineTask(trakingLine);
            aTask.Subject = getSubject(trakingLine.OwnerId);
        }
        taskToUpsert.put(aTask.cel_external_id__c, aTask);
    }

    private void closeTask(Task taskToClose) {
        Task aTask = CEL_TaskMgr.closeTrackingLineTask(taskToClose);
        taskToUpdate.put(aTask.Id, aTask);
    }

    private Boolean backInStock(cel_tracking_line__c trakingLine) {
        return oldMap.get(trakingLine.Id).cel_quantity__c == 0 &&
            trakingLine.cel_quantity__c > 0 &&
            activeTrackingStatus.contains(trakingLine.cel_tracking_status__c);
    }

    private Boolean outOfStock(cel_tracking_line__c trakingLine) {
        return oldMap.get(trakingLine.Id).cel_quantity__c > 0 &&
            trakingLine.cel_quantity__c == 0 &&
            activeTrackingStatus.contains(trakingLine.cel_tracking_status__c);
    }

    private void createWishLists() {
        List<Id> trackingLineIds = new List<Id>();
        for (cel_tracking_line__c trakingLine : newList) {
            if (trakingLine.cel_channel__c == 'ECO') {
                continue;
            }
            trackingLineIds.add(trakingLine.Id);
        }
        if (!trackingLineIds.isEmpty()) {
            createWishListFromTrackingLine(trackingLineIds);
        }
    }
    private void createGNOTask() {
        Set<Id> customerIds = new Set<Id>();
        List<Task> tasksList = new List<Task>();
        for (cel_tracking_line__c trackingLine : newList) {
            if (trackingLine.cel_customer__c != null) {
                customerIds.add(trackingLine.cel_customer__c);
            }
        }
        Map<Id, Account> mapAccounts = getContactableAccountwithEligibleMainSA(customerIds);
        for (cel_tracking_line__c trakingLine : newList) {
            if (
                trakingLine.cel_channel__c == 'ECO' &&
                trakingLine.cel_customer__c != null &&
                mapAccounts.containsKey(trakingLine.cel_customer__c)
            ) {
                Task taskToAdd = CEL_Task_Helper.createTask(
                    taskMetadataMap.get('get_notified_meta'),
                    mapAccounts.get(trakingLine.cel_customer__c).OwnerId,
                    'GNO',
                    Date.today(),
                    trakingLine.cel_customer__c,
                    null,
                    null,
                    null,
                    null,
                    null
                );
                taskToAdd.cel_tracking_line__c = trakingLine.cel_task_tracking_line__c;
                tasksList.add(taskToAdd);
            }
        }
        if (tasksList.size() > 0) {
            insert tasksList;
        }
    }
    @future
    public static void createWishListFromTrackingLine(List<Id> trackingLineIds) {
        Map<String, cel_wishlist__c> wishListToCreate = new Map<String, cel_wishlist__c>();
        Map<String, cel_wishlist_line__c> wishListLineToCreate = new Map<String, cel_wishlist_line__c>();
        //Create Wishlist
        List<cel_tracking_line__c> trackingLines = [
            SELECT id, OwnerId, cel_store_code__c, cel_customer__c, cel_sku__c,cel_channel__c
            FROM cel_tracking_line__c
            WHERE id IN :trackingLineIds
        ];
        for (cel_tracking_line__c trackingLine : trackingLines) {
            cel_wishlist__c wishlist = new cel_wishlist__c(
                OwnerId = trackingLine.OwnerId,
                cel_customer__c = trackingLine.cel_customer__c,
                cel_store__c = trackingLine.cel_store_code__c,
                cel_whishlist_name__c = 'Tracking Line',
                recordTypeId = trackingLine.cel_channel__c == 'SPO' ? CEL_Constants.WishlistPreOrderRecordTypeID : CEL_Constants.WishlistBISRecordTypeID
            );
            wishListToCreate.put(getKeyFromTrackingLine(trackingLine), wishlist);
        }
        insert wishListToCreate.values();

        //Create Wishlist Line
        for (cel_tracking_line__c trackingLine : trackingLines) {
            cel_wishlist_line__c wishlistLine = new cel_wishlist_line__c(
                cel_SKU_SEA__c = trackingLine.cel_sku__c,
                recordTypeId = CEL_Constants.WishlistLineBISRecordTypeID,
                cel_related_wishlist__c = wishListToCreate.get(getKeyFromTrackingLine(trackingLine))?.Id
            );
            wishListLineToCreate.put(getKeyFromTrackingLine(trackingLine), wishlistLine);
        }
        insert wishListLineToCreate.values();
    }
    private Map<String, Account> getCustomers() {
        Set<String> trackCustomers = new Set<String>();
        for (cel_tracking_line__c trakingLine : newList) {
            trackCustomers.add(trakingLine.cel_customer__c);
        }
        Map<String, Account> accountMap = new Map<String, Account>(
            [SELECT ID, cel_sync_with_sfmc_exp_limit_date__c FROM Account WHERE ID IN :trackCustomers]
        );
        return accountMap;
    }
    private void populateCustomerLastTrakCreationDate() {
        List<Account> accountsToUpdate = new List<Account>();
        Map<String, Account> accountMap = getCustomers();
        for (cel_tracking_line__c trakingLine : newList) {
            Date trakCustomerDate = trakingLine.cel_customer_creation_date__c?.date();
            Account aAccount = accountMap.get(trakingLine.cel_customer__c);
            if (
                trakingLine.cel_channel__c == 'ECO' &&
                (aAccount.cel_sync_with_sfmc_exp_limit_date__c == null ||
                trakCustomerDate > aAccount.cel_sync_with_sfmc_exp_limit_date__c)
            ) {
                aAccount.cel_sync_with_sfmc_exp_limit_date__c = trakCustomerDate.addDays(40);
                accountsToUpdate.add(aAccount);
            }
        }
        update accountsToUpdate;
    }
    public void initAlertDate() {
        for (cel_tracking_line__c trakingLine : newList) {
            if (trakingLine.cel_tracking_status__c == 'ALE' && oldMap.get(trakingLine.Id).cel_tracking_line_alert_date__c == null)
                trakingLine.cel_tracking_line_alert_date__c = Date.today();
        }
    }

    public static String getSubject(Id ownerId) {
        String userSpokenLanguage = null;
        if (mapUsers.containskey(ownerId)) {
            userSpokenLanguage = mapUsers.get(ownerId).cel_Retail_User_Spoken_Language__c;
        }
        if (userSpokenLanguage == 'ZHO') {
            return taskBisSubject.cel_subject_CHI_S__c;
        } else if (userSpokenLanguage == 'CHT') {
            return taskBisSubject.cel_subject_CHI_TR__c;
        } else if (userSpokenLanguage == 'JPN') {
            return taskBisSubject.cel_subject_JP__c;
        } else if (userSpokenLanguage == 'KOR') {
            return taskBisSubject.cel_subject_KOR__c;
        } else {
            return taskBisSubject.cel_subject_EN__c;
        }
    }
    private void updateCurrency() {
        for (cel_tracking_line__c trakingLine : newList) {
            if (trakingLine.CurrencyIsoCode != 'EUR') {
                trakingLine.CurrencyIsoCode = 'EUR';
            }
        }
    }
    /**
     * get accounts that have main SA eligible true
     */
    public static Map<id, Account> getContactableAccountwithEligibleMainSA(Set<Id> ids) {
        return new Map<id, Account>([SELECT id, OwnerId, Owner.cel_Main_SA_Eligible__c FROM Account WHERE id IN :ids AND Owner.cel_Main_SA_Eligible__c = true AND cel_is_global_contactability__c = true]);
    }
}