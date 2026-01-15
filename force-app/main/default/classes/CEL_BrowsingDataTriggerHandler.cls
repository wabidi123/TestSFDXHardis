/**
 * @description       : 
 * @author            : Ahmed JOUINI
 * @group             : 
 * @last modified on  : 07-10-2025
 * @last modified by  : Ahmed JOUINI 
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   07-10-2025   Ahmed JOUINI   Initial Version
 * Ticket : CELRCU-3795: Add Browsing Data Trigger Handler with After Delete to Empty Recycle Bin
**/
public with sharing class CEL_BrowsingDataTriggerHandler extends TriggerHandler {
    private Map<Id, cel_browsing_data__c> oldItemMap;

    public CEL_BrowsingDataTriggerHandler() {
        this.oldItemMap = (Map<Id, cel_browsing_data__c>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_BrowsingDataTriggerHandler';
    }

    public override void afterDelete() {
        List<cel_browsing_data__c> relatedRecordsToDelete = new List<cel_browsing_data__c>();

        for (cel_browsing_data__c oldRecord : oldItemMap.values()) {
            relatedRecordsToDelete.add(oldRecord);
        }

        if (!relatedRecordsToDelete.isEmpty()) {
            try {
                Database.emptyRecycleBin(relatedRecordsToDelete);
            } catch (Exception e) {
                System.debug('Error while emptying recycle bin: ' + e.getMessage());
            }
        }
    }
}