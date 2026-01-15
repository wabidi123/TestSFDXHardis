public with sharing class CEL_ContactTriggerHandler extends TriggerHandler {
    private List<Contact> newItems;
    private Map<Id, Contact> oldItemMap;
    private List<Contact> oldItems;
    private Map<Id, Contact> itemMap;

    public CEL_ContactTriggerHandler() {
        this.newItems = (List<Contact>) Trigger.new;
        this.oldItemMap = (Map<Id, Contact>) Trigger.oldMap;
        this.oldItems = (List<Contact>) Trigger.old;
        this.itemMap = (Map<Id, Contact>) Trigger.newMap;
    }

    public override void afterUpdate() {
        Set<String> cegidCodes = new Set<String>();
        List<User> usersToUpdate = new List<User>();
        for (Contact aContact : newItems) {
            if (
                !String.isEmpty(aContact.cel_ext_sale_associate_code__c) &&
                (aContact.cel_local_CRM_manager__c != oldItemMap.get(aContact.Id).cel_local_CRM_manager__c)
            ) {
                cegidCodes.add(aContact.cel_ext_sale_associate_code__c);
            }
        }
        map<string, User> mapUsers = CEL_TaskMgr.getMapUsersFromCegid(cegidCodes);
        for (Contact aContact : newItems) {
            if (
                !String.isEmpty(aContact.cel_ext_sale_associate_code__c) &&
                mapUsers.containsKey(aContact.cel_ext_sale_associate_code__c) &&
                (aContact.cel_local_CRM_manager__c != oldItemMap.get(aContact.Id).cel_local_CRM_manager__c) &&
                (mapUsers.get(aContact.cel_ext_sale_associate_code__c).cel_local_CRM_manager__c != aContact.cel_local_CRM_manager__c)
            ) {
                mapUsers.get(aContact.cel_ext_sale_associate_code__c).cel_local_CRM_manager__c = aContact.cel_local_CRM_manager__c;
                usersToUpdate.add(mapUsers.get(aContact.cel_ext_sale_associate_code__c));
            }
        }
        if (!usersToUpdate.isEmpty()) {
            updateUsers(JSON.serialize(usersToUpdate));
        }
    }

    @Future
    public static void updateUsers(String users) {
        List<User> usersToUpdate = (List<User>) JSON.deserialize(users, List<User>.class);
        update usersToUpdate;
    }
}