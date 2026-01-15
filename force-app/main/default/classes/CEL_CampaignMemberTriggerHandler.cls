public class CEL_CampaignMemberTriggerHandler extends TriggerHandler {
    private List<CampaignMember> newList;

    public CEL_CampaignMemberTriggerHandler() {
        this.newList = (List<CampaignMember>) Trigger.new;
    }

    public override String getHandlerName() {
        return 'CEL_CampaignMemberTriggerHandler';
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        //Get the Campaigns of type Parent or Child
        List<CampaignMember> theCampaignMembers = new List<CampaignMember>();
        Set<String> setIdContacts = new Set<String>();
        String devRecordTypeChildActionId = CEL_Constants.campaignEnfantRecordType;
        String devRecordTypeParentActionId = CEL_Constants.campaignParentRecordType;

        List<String> listStringCampaign = new List<String>();
        List<Id> listIdCampaignMemberToDelete = new List<Id>();
        Map<String, Campaign> Map_idCamp_campaign = new Map<String, Campaign>();
        List<String> listidContacts = new List<String>();

        for (CampaignMember cm : newList) {
            listStringCampaign.add(cm.CampaignId);
            listidContacts.add(cm.contactId);
        }

        List<cel_Campaign_Member_Status__c> resultExistingOnes = [
            SELECT id, cel_Contact__c, cel_campaign__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_contact__c IN :listidContacts AND cel_campaign__c IN :listStringCampaign
        ];

        Set<String> toExcludeContact = new Set<String>();
        Map<String, String> MaptoExcludeCampaign = new Map<String, String>();
        for (cel_Campaign_Member_Status__c c : resultExistingOnes) {
            toExcludeContact.add(c.cel_Contact__c);
            MaptoExcludeCampaign.put(c.cel_Contact__c, c.cel_campaign__c);
        }

        List<Campaign> theCampaigns = [SELECT id, recordtypeId FROM Campaign WHERE id IN :listStringCampaign];

        for (Campaign cp : theCampaigns) {
            Map_idCamp_campaign.put(cp.id, cp);
        }

        for (CampaignMember cm : newList) {
            if (Map_idCamp_campaign.containsKey(cm.campaignId)) {
                String recordTypeCampaign = Map_idCamp_campaign.get(cm.campaignId).recordtypeId;

                if (recordTypeCampaign == devRecordTypeChildActionId) {
                    if (!toExcludeContact.isempty()) {
                        if (!toExcludeContact.contains(cm.contactId)) {
                            theCampaignMembers.add(cm);
                            setIdContacts.add(cm.contactId);
                        }
                    } else {
                        theCampaignMembers.add(cm);
                        setIdContacts.add(cm.contactId);
                    }
                }

                // Delete campaign members object for campaign clienteling only
                if (recordTypeCampaign == devRecordTypeParentActionId || recordTypeCampaign == devRecordTypeChildActionId) {
                    listIdCampaignMemberToDelete.add(cm.id);
                }
            }
        }

        if (!theCampaignMembers.isEmpty()) {
            CreateCampaignMemberStatus(theCampaignMembers, setIdContacts);
        }
        if (!listIdCampaignMemberToDelete.isEmpty()) {
            DeleteCampaignMembers(listIdCampaignMemberToDelete);
        }
    }

    /**
     * CreateCampaignMemberStatus : create campaign members status with campaign members and contacts Ids
     * @param {List<CampaignMember>} theCampaignMembers
     * @param {Set<String>} setIdContacts
     * @return {List<cel_Campaign_Member_Status__c>} newList
     */
    public List<cel_Campaign_Member_Status__c> CreateCampaignMemberStatus(List<CampaignMember> theCampaignMembers, Set<String> setIdContacts) {
        List<cel_Campaign_Member_Status__c> lstCampMemberStatus = new List<cel_Campaign_Member_Status__c>();
        List<contact> listContacts = [SELECT id, accountid FROM contact WHERE id IN :setIdContacts];
        Map<String, String> map_idContact_idAccount = new Map<string, String>();

        for (contact c : listContacts) {
            map_idContact_idAccount.put(c.id, c.accountId);
        }
        for (CampaignMember cm : theCampaignMembers) {
            //afect members to Campaign member Status
            cel_Campaign_Member_Status__c cmpMemStatus = new cel_Campaign_Member_Status__c(
                cel_Member_Name__c = map_idContact_idAccount.get(cm.ContactId),
                cel_Campaign__c = cm.CampaignId,
                cel_Contact__c = cm.ContactId
            );
            lstCampMemberStatus.add(cmpMemStatus);
        }
        if (!lstCampMemberStatus.isEmpty()) {
            insert lstCampMemberStatus;
        }
        return lstCampMemberStatus;
    }

    /**
     * DeleteCampaignMembers : delete campaign memebrs for clienteling campaign
     * @param {List<Id>} listIdCampaignMemberToDelete
     */
    public void DeleteCampaignMembers(List<Id> listIdCampaignMemberToDelete) {
        if (!listIdCampaignMemberToDelete.isempty()) {
            Database.delete(listIdCampaignMemberToDelete);
        }
    }
}