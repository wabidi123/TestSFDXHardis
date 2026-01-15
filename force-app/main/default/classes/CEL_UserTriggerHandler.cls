public class CEL_UserTriggerHandler extends TriggerHandler {
    private List<User> newItems;
    private Map<Id, User> oldMap;
    static Profile departementStoreManager = [SELECT id, name FROM profile WHERE name = 'Department Store Manager' LIMIT 1];
    static List<Territory2> allTerritories = [SELECT id, name, description FROM Territory2 WHERE description != NULL];
    static Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
    static Profile salesAssociate = [SELECT id, name FROM profile WHERE name ='sales Associate' LIMIT 1];
    static Map<Id, Profile> profiles = new Map<Id, Profile>([SELECT id, Name FROM Profile]);

    public CEL_UserTriggerHandler() {
        this.newItems = (List<User>) Trigger.new;
        this.oldMap = (Map<Id, User>) Trigger.oldMap;
    }

    public override String getHandlerName() {
        return 'CEL_UserTriggerHandler';
    }

    public override void afterInsert() {
        List<UserTerritory2Association> ListUserAssociationToInsert = new List<UserTerritory2Association>();
        for (User u : newItems) {
            if (u.cel_Code_CGID_of_store__c != null) {
                ListUserAssociationToInsert.addAll(AssignToTerritory(u));
            }
        }

        if (!ListUserAssociationToInsert.isempty() && ListUserAssociationToInsert.size() > 0) {
            insert ListUserAssociationToInsert;
        }
    }
    public override void beforeInsert() {
        Map<string, Contact> mapContact = getContactByCegidRetail(newItems);
        for (User u : newItems) {
            populateUserMainSaContact(u, mapContact);
        }
    }

    public override void beforeUpdate() {
        map<string, Contact> mapContact = getContactByCegidRetail(newItems);
        for (User u : newItems) {
            populateUserMainSaContact(u, mapContact);
            if (oldMap.get(u.Id).IsActive && u.IsActive == false && u.cel_user_employee_status__c != 'ICE') {
                u.cel_user_employee_status__c = 'ICE';
                u.cel_Out_Date__c = date.today();
            }
        }
    }

    public override void afterUpdate() {
        List<UserTerritory2Association> ListUserAssociationToDelete = new List<UserTerritory2Association>();
        List<UserTerritory2Association> ListUserAssociationToInsert = new List<UserTerritory2Association>();
        List<User> usersUpdated = [
            SELECT
                id,
                name,
                cel_Code_CGID_of_store__c,
                profileId,
                cel_CEGID_Secondary_Stores_Name__c,
                cel_Meta_Associated_Stores__c,
                (SELECT id, Territory2.name FROM userTerritory2associations)
            FROM user
            WHERE id IN :newItems
        ];
        for (user u : usersUpdated) {
            for (UserTerritory2Association ua : u.userTerritory2associations) {
                ListUserAssociationToDelete.add(ua);
            }
            ListUserAssociationToInsert.addAll(AssignToTerritory(u));
        }

        if (!ListUserAssociationToDelete.isempty() && ListUserAssociationToDelete.size() > 0) {
            delete ListUserAssociationToDelete;
        }

        if (!ListUserAssociationToInsert.isempty() && ListUserAssociationToInsert.size() > 0) {
            insert ListUserAssociationToInsert;
        }

    }

    public static list<id> getTerritoryByCodeStore(Set<String> CodeStores) {
        List<id> TerritoryIds = new List<id>();
        for (Territory2 ter : allTerritories) {
            String Description = ter.description;
            if (codestores.contains(description)) {
                TerritoryIds.add(ter.id);
            }
        }
        return TerritoryIds;
    }

    public List<UserTerritory2Association> AssignToTerritory(user u) {
        List<UserTerritory2Association> ListUserAssociationToInsert = new List<UserTerritory2Association>();

        if (u.ProfileId == storeManager.id || u.ProfileId == departementStoreManager.Id) {
            Set<String> codeStores = new Set<String>();

            codeStores.add(u.cel_Code_CGID_of_store__c);
            if (u.cel_CEGID_Secondary_Stores_Name__c != null) {
                for (String cd : u.cel_CEGID_Secondary_Stores_Name__c.split(';')) {
                    codeStores.add(cd);
                }
            }

            if (u.cel_Meta_Associated_Stores__c != null) {
                for (String cd : u.cel_Meta_Associated_Stores__c.split(';')) {
                    codeStores.add(cd);
                }
            }
            if (getTerritoryByCodeStore(codeStores) != null) {
                for (id territoryId : getTerritoryByCodeStore(codeStores)) {
                    UserTerritory2Association uta = new UserTerritory2Association(userid = u.id, Territory2id = territoryId);
                    ListUserAssociationToInsert.add(uta);
                }
            }
        }
        return ListUserAssociationToInsert;
    }

    public map<string, Contact> getContactByCegidRetail(List<User> usersUpdated) {
        List<string> listeCegid = new List<string>();
        map<string, Contact> mapCon = new Map<string, Contact>();
        for (user u : usersUpdated) {
            if (u.cel_CEGID_Retail_User_Code__c != null)
                listeCegid.add(u.cel_CEGID_Retail_User_Code__c);
        }
        List<Contact> listeCon = [SELECT Id, cel_ext_sale_associate_code__c FROM Contact WHERE cel_ext_sale_associate_code__c IN :listeCegid];
        for (Contact c : listeCon) {
            if (!mapCon.containsKey(c.cel_ext_sale_associate_code__c)) {
                mapCon.put(c.cel_ext_sale_associate_code__c, c);
            }
        }
        return mapCon;
    }

    @Future
    public static void updateAccounts(String accountsoUpdate){
        List<Account> accounts = (List<Account>) JSON.deserialize(accountsoUpdate, List<Account>.class);
        update accounts;
    }
    public static void populateUserMainSaContact(User aUser, Map<string, Contact> mapContact) {
        if (
            aUser.isActive &&
            aUser.cel_CEGID_Retail_User_Code__c != null &&
            (aUser.ProfileId == storeManager.id ||
            aUser.ProfileId == departementStoreManager.Id ||
            aUser.ProfileId == salesAssociate.Id) &&
            aUser.cel_Main_SA_Contact__c == null
        ) {
            if (mapContact.containsKey(aUser.cel_CEGID_Retail_User_Code__c))
                aUser.cel_Main_SA_Contact__c = mapContact.get(aUser.cel_CEGID_Retail_User_Code__c).Id;
        }
    }
}