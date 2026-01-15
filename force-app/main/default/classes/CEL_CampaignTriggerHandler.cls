public class CEL_CampaignTriggerHandler extends TriggerHandler {
    private List<Campaign> newItems;
    private List<Campaign> oldItems;
    private Map<Id, Campaign> oldItemMap;

    public CEL_CampaignTriggerHandler() {
        this.newItems = (List<Campaign>) Trigger.new;
        this.oldItems = (List<Campaign>) Trigger.old;
        this.oldItemMap = (Map<Id, Campaign>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_CampaignTriggerHandler';
    }

    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        String campaignEnfantRecordType = CEL_Constants.campaignEnfantRecordType;
        String campaignParentRecordType = CEL_Constants.campaignParentRecordType;
        Map<String, decimal> mapCurrentRate = new Map<String, decimal>();
        mapCurrentRate = CEL_DatedConversionRateMgr.getMapCurrentConversionRate();
        Set<Id> parentChildIds = new Set<Id>();
        Set<Id> parentIds = new Set<Id>();

        for (Campaign c : newItems) {
            if (c.ParentId != null && c.RecordTypeId == campaignEnfantRecordType) {
                parentChildIds.add(c.ParentId);
            }
        }

        // Map of parents
        Map<Id, Campaign> parentChildMap = new Map<Id, Campaign>([SELECT Id, ParentId, RecordTypeId FROM Campaign WHERE Id IN :parentChildIds]);

        for (Campaign parent : parentChildMap.values()) {
            if (parent.ParentId != null && parent.RecordTypeId == campaignEnfantRecordType) {
                parentIds.add(parent.ParentId);
            }
        }
        // Map of parents of parents
        Map<Id, Campaign> parentMap = new Map<Id, Campaign>([SELECT Id, RecordTypeId FROM Campaign WHERE Id IN :parentIds]);

        for (campaign c : newItems) {
            // Test if c is a child
            if (c.ParentId != null && c.RecordTypeId == campaignEnfantRecordType && parentChildMap.containsKey(c.ParentId)) {
                Campaign parentChild = parentChildMap.get(c.ParentId);

                // Test if his parent is a child
                if (parentChild != null && parentChild.ParentId != null && parentChild.RecordTypeId == campaignEnfantRecordType) {
                    // Get the parent of his parent
                    Campaign parent = parentMap.get(parentChild.ParentId);

                    // Test if the parent of his parent is a child, if true, return error
                    if (parent != null && parent.RecordTypeId == campaignEnfantRecordType) {
                        c.addError(System.Label.cel_campaign_ErrorMessageBeforeInsertChild);
                    }
                }
            }

            //Set level Campaign
            if (c.cel_region_all__c) {
                c.cel_level__c = CEL_Constants.levelsCampaign.get('Level_1');
            } else if (!c.cel_region_all__c && c.RecordTypeId == campaignParentRecordType) {
                c.cel_level__c = CEL_Constants.levelsCampaign.get('Level_2');
            } else if (c.ParentId != null && c.RecordTypeId == campaignEnfantRecordType && parentChildMap.containsKey(c.ParentId)) {
                if (parentChildMap.get(c.ParentId).RecordTypeId == campaignParentRecordType) {
                    c.cel_level__c = CEL_Constants.levelsCampaign.get('Level_3');
                } else {
                    c.cel_level__c = CEL_Constants.levelsCampaign.get('Level_4');
                }
            }
            if (c.ParentId != null && c.RecordTypeId == campaignEnfantRecordType) {
                c = CEL_CampaignMgr.fillingChildFieldsWithParent(c);
            }
            c = CEL_CampaignMgr.convertAmount(c, mapCurrentRate);

            if (c.Type == 'Event') {
                c.status = 'Draft';
            }
        }
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        // If campaign is type Parent and has Region : ALL
        // Creating a child by Region ( Type Parent )
        // Create CEL_Campaign_RegionCountryStore__c for the ALL campaign
        for (Campaign c : newItems) {
            if (c.cel_region_all__c) {
                CEL_CampaignMgr.createChildForCampaignAll(c);
            }
        }
    }

    /**
     * Trigger handle on before update
     */
    public override void beforeUpdate() {
        Map<String, decimal> mapCurrentRate = CEL_DatedConversionRateMgr.getMapCurrentConversionRate();
        for (Campaign c : newItems) {
            if (oldItemMap.containsKey(c.Id)) {
                Campaign oldCampaign = oldItemMap.get(c.Id);
                // Return error if startDate and EndDate modified and if c is parent and Has children
                if (oldCampaign != null && oldCampaign.IsActive && c.IsActive) {
                    Date oldStartDate = oldCampaign.StartDate;
                    Date oldEndDate = oldCampaign.EndDate;
                    if (oldStartDate != c.StartDate || oldEndDate != c.EndDate) {
                        Integer nbChilds = 0;
                        nbChilds = CEL_CampaignMgr.getNumberOfChilren(c);
                        if (nbChilds != 0) {
                            c.addError(System.Label.cel_campaign_ErrorMessageBeforeUpdateParentDate);
                        }
                    }
                }
                // Return error if c is active updated and one of his child startDate et endDate are not on Parent Range
                if (oldCampaign != null && !oldCampaign.IsActive && c.IsActive) {
                    List<String> namesChild = CEL_CampaignMgr.getNameChildrenOutRangeDate(c);
                    if (namesChild != null && !namesChild.isEmpty()) {
                        String names = ' ' + string.join(namesChild, ',') + ' ';
                        c.addError(
                            System.Label.cel_campaign_ErrorMessageBeforeActiveParentStart +
                            names +
                            System.Label.cel_campaign_ErrorMessageBeforeActiveParentEnd
                        );
                    }
                }
            }
            c = CEL_CampaignMgr.convertAmount(c, mapCurrentRate);
        }
    }
    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
        Set<Id> activeEventCampaigns = new Set<Id>();
        for (Campaign aCamp : newItems) {
            if (
                aCamp.Type == 'Event' &&
                oldItemMap.get(aCamp.Id).Status == 'Draft' &&
                aCamp.Status != null &&
                (aCamp.Status == 'Active' ||
                aCamp.Status == 'Check-In')
            ) {
                activeEventCampaigns.add(aCamp.Id);
            }
        }
        List<cel_Campaign_Member_Status__c> activeEventCampaignsMembers = [
            SELECT Id, cel_Member_Name__c, cel_Member_Name__r.OwnerId, cel_Campaign__c, cel_Campaign__r.Name
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c IN :activeEventCampaigns
        ];
        if (activeEventCampaigns.size() > 0) {
            CEL_TaskMgr.createEventTaskFromCampaign(activeEventCampaignsMembers);
        }
    }

    /**
     * Trigger handle on before delete
     */
    public override void beforeDelete() {
        Set<Id> memberStatusIds = new Set<Id>();
        Set<Id> accountsIds = new Set<Id>();
        List<cel_Campaign_Member_Status__c> members = [
            SELECT Id, cel_Campaign__r.name, cel_Member_Name__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Campaign__c IN :oldItemMap.keySet()
        ];
        if (members.size() > 0) {
            for (cel_Campaign_Member_Status__c myMember : members) {
                memberStatusIds.add(myMember.Id);
                accountsIds.add(myMember.cel_Member_Name__c);
            }
            deleteCampaignTasks(memberStatusIds, accountsIds, members[0].cel_Campaign__r.name);
        }
    }

    @Future
    public static void deleteCampaignTasks(Set<Id> memberStatusIds, Set<Id> accountsIds, String campName) {
        List<Task> tasksToDelete = [
            SELECT Id
            FROM Task
            WHERE
                WhatId IN :accountsIds
                AND Subject = :campName
                AND cel_CAM_ID__c IN :memberStatusIds
                AND cel_CAM__c = TRUE
                AND cel_Customer_Task_Type__c = 'CAM'
        ];
        if (tasksToDelete.size() > 0) {
            delete (tasksToDelete);
        }
    }
}