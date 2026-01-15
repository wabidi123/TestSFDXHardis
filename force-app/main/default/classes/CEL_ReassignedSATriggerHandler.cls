public with sharing class CEL_ReassignedSATriggerHandler extends TriggerHandler {
    private List<cel_reassigned_SA__c> newList;
    private Map<Id, cel_reassigned_SA__c> oldMap;
    static Map<String, user> mapStoreManager = getStoreManager();
    static Map<String, user> mapDepStoreManager = getDepStoreManager();
    static Map<String, user> mapContactUser = CEL_UserMgr.getMapContactsUsers();
    public static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    Set<Id> accountsId = new Set<Id>();
    public CEL_ReassignedSATriggerHandler() {
        this.newList = (List<cel_reassigned_SA__c>) Trigger.new;
        this.oldMap = (Map<Id, cel_reassigned_SA__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_ReassignedSATriggerHandler';
    }

    public override void beforeInsert() {
        Map<Id, Account> customerList = getListAccount();
        for (cel_reassigned_SA__c rm : newList) {
            if (customerList.containskey(rm.cel_customer__c)) {
                Account aAccount = customerList.get(rm.cel_customer__c);
                if (!(aAccount.cel_segmentation__c == 'VIC' || aAccount.cel_segmentation__c == 'VVIC' || aAccount.cel_segmentation__c == 'PREREP'|| aAccount.cel_segmentation__c == 'ELITE' )) {
                    rm.cel_main_sa_final__c = rm.cel_main_sa_recommended__c;
                    rm.cel_reassignation_date__c = (date) date.today();
                }
            }
        }
    }

    public override void afterInsert() {
        Map<Id, Account> customerList = getListAccount();
        List<cel_reassigned_SA__c> listRSAToUpdate = new List<cel_reassigned_SA__c>();
        List<Task> listTaskToinsert = new List<Task>();
        Set<String> recommandedSA = getRecommandedCegidIds();
        Map<String, String> saContactMap = getSAContactFromUser(recommandedSA);
        for (cel_reassigned_SA__c rm : newList) {
            if (customerList.containskey(rm.cel_customer__c)) {
                Account aAccount = customerList.get(rm.cel_customer__c);
                user taskOwner = getSM(aAccount.cel_customer_main_store__c);
                if (aAccount.cel_segmentation__c == 'VIC' || aAccount.cel_segmentation__c == 'VVIC' || aAccount.cel_segmentation__c == 'PREREP' || aAccount.cel_segmentation__c == 'ELITE' || aAccount.cel_know_your_client__c == true) {
                    if (taskOwner != null) {
                        listTaskToinsert.add(
                            CEL_Task_Helper.createTask(
                                taskMetadataMap.get('tcr_meta'),
                                taskOwner.id,
                                'TCR',
                                date.today(),
                                rm.cel_customer__c,
                                aAccount.cel_main_SA__c,
                                null,
                                null,
                                CEL_Constants.TaskClientelingID,
                                rm.Id
                            )
                        );
                    } else {
                        listRSAToUpdate.add(closeRecommendation(rm));
                    }
                } else {
                    Id oldSa = aAccount.cel_main_SA__c;
                    String mainSaId = saContactMap.get(rm.cel_main_sa_recommended__c);
                    String segment = ';' + aAccount.cel_segmentation__c + ';';
                    if (
                        mapContactUser.containsKey(mainSaId) &&
                        aAccount.cel_PIPL_contactability__c &&
                        ((System.Label.CEL_NCR_SEGMENT_TOURIST.contains(segment) && !aAccount.cel_local_customer__c) ||
                        (aAccount.cel_local_customer__c && System.Label.CEL_NCR_SEGMENT_LOCAL.contains(segment)))
                    ) {
                        listTaskToinsert.add(
                            CEL_Task_Helper.createTask(
                                taskMetadataMap.get('ncr_meta'),
                                mapContactUser.get(mainSaId).Id,
                                'NCR',
                                date.today(),
                                rm.cel_customer__c,
                                oldSa,
                                null,
                                null,
                                CEL_Constants.TaskClientelingID,
                                rm.Id
                            )
                        );
                    } else {
                        listRSAToUpdate.add(closeRecommendation(rm));
                    }
                }
            }
        }
        insert listTaskToinsert;
        update listRSAToUpdate;
    }

    public override void beforeUpdate() {
        Map<Id, Account> customerList = getListAccount();

        List<Task> listTaskToinsert = new List<Task>();
        Set<String> finalSA = getFinalSACegidIds();
        Map<String, String> saContactMap = getSAContactFromUser(finalSA);

        for (cel_reassigned_SA__c rm : newList) {
            cel_reassigned_SA__c oldRm = oldMap.get(rm.Id);

            if (customerList.containskey(rm.cel_customer__c)) {
                Account aAccount = customerList.get(rm.cel_customer__c);
                if (aAccount.cel_segmentation__c == 'VIC' || aAccount.cel_segmentation__c == 'VVIC' || aAccount.cel_segmentation__c == 'PREREP' || aAccount.cel_segmentation__c == 'ELITE' || aAccount.cel_know_your_client__c == true) {
                    if ((oldRm.cel_main_sa_final__c == null) && (rm.cel_main_sa_final__c != null)) {
                        Id oldSa = aAccount.cel_main_SA__c;
                        String mainSaId = saContactMap.get(rm.cel_main_sa_final__c);
                        if (rm.cel_main_sa_recommended__c != rm.cel_main_sa_final__c) {
                            rm.cel_main_sa_not_approved__c = true;
                        }
                        rm.cel_reassignation_date__c = (date) date.today();
                        if (mapContactUser.containskey(mainSaId) && aAccount.cel_PIPL_contactability__c) {
                            listTaskToinsert.add(
                                CEL_Task_Helper.createTask(
                                    taskMetadataMap.get('ntcr_meta'),
                                    mapContactUser.get(mainSaId).Id,
                                    'NTCR',
                                    date.today(),
                                    rm.cel_customer__c,
                                    oldSa,
                                    null,
                                    null,
                                    CEL_Constants.TaskClientelingID,
                                    rm.Id
                                )
                            );
                        }
                    }
                }
            }
        }
        insert listTaskToinsert;
    }

    public Map<Id, Account> getListAccount() {
        for (cel_reassigned_SA__c c : newList) {
            accountsId.add(c.cel_customer__c);
        }
        Map<ID, Account> lsAccount = new Map<ID, Account>(
            [
                SELECT
                    Id,
                    cel_total_sales_12_months__c,
                    cel_main_SA__c,
                    cel_is_global_contactability__c,
                    cel_local_customer__c,
                    cel_segmentation__c,
                    cel_customer_main_store__c,
                    cel_PIPL_contactability__c,
                    Owner.profileId,
                    cel_know_your_client__c
                FROM Account
                WHERE Id IN :accountsId
            ]
        );
        return lsAccount;
    }

    public Map<String, String> getSAContactFromUser(Set<String> cegidRetailIds) {
        Map<String, String> userFromCegidID = new Map<String, String>();
        List<User> users = [
            SELECT cel_CEGID_Retail_User_Code__c, cel_Main_SA_Contact__c
            FROM User
            WHERE cel_CEGID_Retail_User_Code__c IN :cegidRetailIds
        ];
        for (User user : users) {
            userFromCegidID.put(user.cel_CEGID_Retail_User_Code__c, user.cel_Main_SA_Contact__c);
        }
        return userFromCegidID;
    }

    Set<String> getRecommandedCegidIds() {
        Set<String> listOfRecommanded = new Set<String>();
        for (cel_reassigned_SA__c c : newList) {
            listOfRecommanded.add(c.cel_main_sa_recommended__c);
        }
        return listOfRecommanded;
    }

    Set<String> getFinalSACegidIds() {
        Set<String> listOfFianlSA = new Set<String>();
        for (cel_reassigned_SA__c c : newList) {
            listOfFianlSA.add(c.cel_main_sa_final__c);
        }
        return listOfFianlSA;
    }

    public static map<String, user> getStoreManager() {
        Map<String, user> mapStoreManager = new Map<String, user>();
        List<user> users = [
            SELECT id, cel_Code_CGID_of_store__c, cel_Retail_User_Spoken_Language__c
            FROM User
            WHERE IsActive = TRUE AND profile.name = 'Store Manager' AND cel_Entry_Date__c != NULL
            ORDER BY cel_Code_CGID_of_store__c
        ];
        for (user u : users) {
            if (!mapStoreManager.containsKey(u.cel_Code_CGID_of_store__c)) {
                mapStoreManager.put(u.cel_Code_CGID_of_store__c, u);
            }
        }
        return mapStoreManager;
    }
    public static map<String, user> getDepStoreManager() {
        Map<String, user> mapDepStoreManager = new Map<String, user>();
        List<user> users = [
            SELECT id, cel_Code_CGID_of_store__c, cel_Retail_User_Spoken_Language__c
            FROM User
            WHERE IsActive = TRUE AND profile.name = 'Department Store Manager' AND cel_Entry_Date__c != NULL
            ORDER BY cel_Code_CGID_of_store__c
        ];
        for (user u : users) {
            if (!mapDepStoreManager.containsKey(u.cel_Code_CGID_of_store__c)) {
                mapDepStoreManager.put(u.cel_Code_CGID_of_store__c, u);
            }
        }
        return mapDepStoreManager;
    }
    public static user getSM(String customerMainStore) {
        if (mapStoreManager.containsKey(customerMainStore)) {
            return mapStoreManager.get(customerMainStore);
        } else {
            return mapDepStoreManager.get(customerMainStore);
        }
    }
    void updateAccounts(List<Account> accounts) {
        MAP<Id, Account> accMap = new Map<Id, Account>();
        accMap.putall(accounts);
        if (accmap.size() > 0) {
            update accmap.values();
        }
    }
    public static cel_reassigned_SA__c closeRecommendation(cel_reassigned_SA__c rm) {
        cel_reassigned_SA__c temp = new cel_reassigned_SA__c(
            Id = rm.Id,
            cel_main_sa_final__c = rm.cel_main_sa_recommended__c,
            cel_reassignation_date__c = (date) date.today()
        );
        return temp ;
    }
}