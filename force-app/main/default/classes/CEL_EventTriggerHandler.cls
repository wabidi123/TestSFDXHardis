public class CEL_EventTriggerHandler extends TriggerHandler {
    private List<Event> newItems;
    private Map<Id, Event> oldItemMap;

    public CEL_EventTriggerHandler() {
        this.newItems = (List<Event>) Trigger.new;
        this.oldItemMap = (Map<Id, Event>) Trigger.oldMap;
    }
    public override String getHandlerName() {
        return 'CEL_EventTriggerHandler';
    }

    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        Map<Id, Account> accountsListToUpdate = new Map<Id, Account>();
        Set<id> AccountIds = new Set<Id>();
        for (Event aEvent : newItems) {
            if (aEvent.whatid != null) {
                AccountIds.add(aEvent.whatid);
            }
        }

        if (AccountIds.size() > 0) {
            Map<id, Account> accounts = new Map<id, Account>(
                [
                    SELECT id, cel_local_customer__c, cel_customer_main_store__c, cel_main_SA__c, cel_segmentation__c
                    FROM account
                    WHERE id IN :AccountIds
                ]
            );
            for (Event aEvent : newItems) {
                Account aAccount = accounts.get(aEvent.whatid);

                if (aEvent.whatid == aAccount.Id) {
                    aEvent.cel_ms_tracking__c = aAccount.cel_customer_main_store__c;
                    aEvent.cel_msa_tracking__c = aAccount.cel_main_SA__c;
                    aEvent.cel_segmentation_tracking__c = aAccount.cel_segmentation__c;
                    aEvent.cel_local_tourist_tracking__c = aAccount.cel_local_customer__c;
                }
            }
        }
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        List<Event> eventsToInsert = [SELECT Id, CreatedDate, ActivityDateTime, EndDateTime, Type, cel_end_Date__c FROM Event WHERE Id IN :newItems];

        if (eventsToInsert != null && eventsToInsert.size() > 0) {
            for (Event evt : eventsToInsert) {
                evt.cel_End_Date__c = evt.EndDateTime.date().addDays(2);
                if (evt.type != null && evt.type != 'CIN' && evt.type != 'SWP') {
                    // Set Type to SWR when difference between activity and created date less than 2h
                    // else set default value as OTO
                    Long diffMilliseconds = evt.EndDateTime.getTime() - evt.ActivityDateTime.getTime();
                    if (diffMilliseconds / 3600000 < 2) {
                        evt.Type = 'SWR';
                    } else if (diffMilliseconds / 3600000 > 2) {
                        evt.Type = 'OTO';
                    }
                }
            }
            update eventsToInsert;
        }
        set<id> AccountIds = new Set<Id>();

        for (Event aEvent : newItems) {
            if (aEvent.AccountId != null && aEvent.cel_Activity_Status__c == 'DONE') {
                AccountIds.add(aEvent.AccountId);
            }
        }
        if (AccountIds.size() > 0) {
            updateLastOutreach_LastInteractionDate(AccountIds, newItems);
        }
    }

    /**
     * Trigger handle on before update
     */
    public override void beforeUpdate() {
        // update event Type
        if (newItems != null && newItems.size() > 0) {
            for (Event evt : newItems) {
                evt.cel_End_Date__c = evt.EndDateTime.date().addDays(2);
                if (evt.type != null && evt.type != 'CIN' && evt.type != 'SWP') {
                    // Set Type to SWR when difference between activity and created date less than 2h
                    // Else set default value OTO
                    Long diffMilliseconds = evt.EndDateTime.getTime() - evt.ActivityDateTime.getTime();
                    if (diffMilliseconds / 3600000 < 2) {
                        evt.Type = 'SWR';
                    } else if (diffMilliseconds / 3600000 > 2) {
                        evt.Type = 'OTO';
                    }
                }
            }
        }
    }
    /**
     * Trigger handle on before update
     */
    public override void afterUpdate() {
        set<id> AccountIds = new Set<Id>();
        Map<Id, Account> accountsListToUpdate = new Map<Id, Account>();

        for (Event aEvent : newItems) {
            if (aEvent.AccountId != null && oldItemMap.get(aEvent.ID).cel_Activity_Status__c != 'DONE' && aEvent.cel_Activity_Status__c == 'DONE') {
                AccountIds.add(aEvent.AccountId);
            }
        }
        if (AccountIds.size() > 0) {
            updateLastOutreach_LastInteractionDate(AccountIds, newItems);
        }
    }

    /**
     * updateLastOutreach_LastInteractionDate : Update last Outreach date and last interaction date based on Event EndDateTime
     * @param {Set<Id>} accountIds
     * @param {List<Event>} events
     */
    public static void updateLastOutreach_LastInteractionDate(Set<Id> accountIds, List<Event> events) {
        Map<Id, Account> accountsListToUpdate = new Map<Id, Account>();
        Map<id, Account> accounts = new Map<id, Account>(
            [SELECT id, cel_Last_interaction_Date__c, cel_last_outreach_date__c FROM account WHERE id IN :accountIds]
        );
        for (Event aEvent : events) {
            Account aAccount = accounts.get(aEvent.whatid);
            if (aAccount != null) {
                CEL_Utils.checkDate(
                    aAccount,
                    aEvent.cel_Activity_Status__c == 'DONE' ? aEvent.EndDateTime?.date() : null,
                    'cel_last_outreach_date__c',
                    accountsListToUpdate
                );
            }
        }
        if (accountsListToUpdate.size() > 0) {
            ObjectUtilDuplicated.UpdateComingFromInsert = true;
            CEL_Utils.updateLastOutreachDate(accountsListToUpdate);

        }
    }
}