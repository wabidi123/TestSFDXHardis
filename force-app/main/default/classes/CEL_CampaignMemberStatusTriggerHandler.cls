public class CEL_CampaignMemberStatusTriggerHandler extends TriggerHandler {
    private List<cel_Campaign_Member_Status__c> newItems;
    private Map<Id, cel_Campaign_Member_Status__c> oldItemMap;
    private Map<Id, cel_Campaign_Member_Status__c> itemMap;

    public CEL_CampaignMemberStatusTriggerHandler() {
        this.newItems = (List<cel_Campaign_Member_Status__c>) Trigger.new;
        this.oldItemMap = (Map<Id, cel_Campaign_Member_Status__c>) Trigger.oldMap;
        this.itemMap = (Map<Id, cel_Campaign_Member_Status__c>) Trigger.newMap;
    }

    public override String getHandlerName() {
        return 'CEL_CampaignMemberStatusTriggerHandler';
    }

    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        Set<String> customerCodeList = new Set<String>();
        Set<String> accoutList = new Set<String>();
        Id personAccounRtID = CEL_Constants.peronAccountRtID;
        for (cel_Campaign_Member_Status__c c : newItems) {
            if (c.cel_ext_account_id__c != null && c.cel_Contact__c == null && c.cel_Member_Name__c == null) {
                customerCodeList.add(c.cel_ext_account_id__c);
            }
        }
        if (!customerCodeList.isEmpty()) {
            List<Account> clients = [
                SELECT Id, cel_ext_account_id__c, cel_main_store__r.cel_store_code_Y2__c, cel_main_SA__r.Name, PersonContactId
                FROM Account
                WHERE cel_ext_account_id__c IN :customerCodeList AND RecordtypeId = :personAccounRtID
            ];
            Map<String, Account> mapCustomerCodeAccount = new Map<String, Account>();
            for (Account a : clients) {
                mapCustomerCodeAccount.put(a.cel_ext_account_id__c, a);
            }
            for (cel_Campaign_Member_Status__c c : newItems) {
                if (c.cel_ext_account_id__c != null && c.cel_Contact__c == null && c.cel_Member_Name__c == null) {
                    Account client = mapCustomerCodeAccount.get(c.cel_ext_account_id__c);
                    c.cel_Contact__c = client?.PersonContactId;
                    c.cel_Member_Name__c = client?.Id;
                }
                String defaultCurrency = UserInfo.getDefaultCurrency();
                if (c.CurrencyIsoCode != defaultCurrency) {
                    c.CurrencyIsoCode = defaultCurrency;
                }
            }
        }
        for (cel_Campaign_Member_Status__c c : newItems) {
            accoutList.add(c.cel_Member_Name__c);
        }
        if (!accoutList.isEmpty()) {
            Map<Id, Account> mapclients = new Map<Id, Account>(
                [
                    SELECT Id, cel_ext_account_id__c, cel_main_store__r.cel_store_code_Y2__c, cel_main_SA__r.Name, PersonContactId
                    FROM Account
                    WHERE Id IN :accoutList AND RecordtypeId = :personAccounRtID
                ]
            );

            for (cel_Campaign_Member_Status__c cm : newItems) {
                Account client = mapclients.get(cm.cel_Member_Name__c);
                if (cm.cel_client_store__c == null) {
                    cm.cel_client_store__c = client?.cel_main_store__r?.cel_store_code_Y2__c;
                }
                if (cm.cel_client_sa__c == null) {
                    cm.cel_client_sa__c = client?.cel_main_SA__r?.Name;
                }
            }
        }
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        Set<Id> setCamp = new Set<Id>();
        Set<Id> membersIds = new Set<Id>();
        for (cel_Campaign_Member_Status__c c : newItems) {
            setCamp.add(c.cel_campaign__c);
            membersIds.add(c.id);
        }
        List<cel_Campaign_Member_Status__c> activeEventCampaignsMembers = [
            SELECT Id, cel_Member_Name__c, cel_Member_Name__r.OwnerId, cel_Campaign__c, cel_Campaign__r.Name
            FROM cel_Campaign_Member_Status__c
            WHERE
                ID IN :membersIds
                AND cel_Campaign__c IN :setCamp
                AND cel_Campaign__r.Type = 'Event'
                AND cel_Campaign__r.Status IN ('Active', 'Check-In')
        ];
        //Update all the campaign associated to get the result
        List<Campaign> listCamp = [SELECT id, recordtypeid, parentid FROM campaign WHERE id IN :setCamp];
        set<String> setCampaignParent = new Set<String>();
        String campaignParentRecordType = CEL_Constants.campaignParentRecordType;

        if (!listCamp.isempty()) {
            update listCamp;
        }

        //Parents
        for (Campaign cp : listCamp) {
            if (cp.recordtypeId == campaignParentRecordType) {
                setCampaignParent.add(cp.parentId);
            }
        }
        //Then the Parents Campaigns !
        List<Campaign> listParents = [SELECT id FROM campaign WHERE id IN :setCampaignParent];
        if (!listParents.isempty()) {
            update listParents;
        }

        if (activeEventCampaignsMembers.size() > 0) {
            CEL_TaskMgr.createEventTaskFromCampaign(activeEventCampaignsMembers);
        }
    }

    /**
     * Trigger handle on before update
     */
    public override void beforeUpdate() {
        set<String> setidCampas = new Set<String>();
        Map<String, decimal> map_curr_rate = CEL_DatedConversionRateMgr.getMapCurrentConversionRate();

        //Affectations
        for (cel_Campaign_Member_Status__c c : newItems) {
            setidCampas.add(c.cel_Campaign__c);
            if (c.CurrencyIsoCode != UserInfo.getDefaultCurrency()) {
                c.CurrencyIsoCode = UserInfo.getDefaultCurrency();
            }
        }
    }

    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
        Set<Id> setCamp = new Set<Id>();
        for (cel_Campaign_Member_Status__c c : newItems) {
            setCamp.add(c.cel_campaign__c);
        }

        //Update all the campaign associated to get the result
        List<Campaign> listCamp = [SELECT id, recordtypeid, parentid FROM campaign WHERE id IN :setCamp];
        set<String> setCampaignParent = new Set<String>();
        String campaignParentRecordType = CEL_Constants.campaignParentRecordType;

        if (!listCamp.isempty()) {
            update listCamp;
        }

        //Parents
        for (Campaign cp : listCamp) {
            if (cp.recordtypeId == campaignParentRecordType) {
                setCampaignParent.add(cp.parentId);
            }
        }

        //Then the Parents Campaigns
        List<Campaign> listParents = [SELECT id FROM campaign WHERE id IN :setCampaignParent];
        if (!listParents.isempty()) {
            update listParents;
        }
    }
}