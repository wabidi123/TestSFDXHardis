public without sharing class CEL_UserMgr {
    static List<PermissionSet> psets = [SELECT id, label, PermissionSetGroupId FROM PermissionSet WHERE IsCustom = TRUE];
    static Map<id, user> mapUsers = getMapUsers();
    public static Map<id, Group> mapQueues = new Map<id, Group>(
        [SELECT id, developerName FROM Group WHERE type = 'Queue' AND developerName IN ('cel_cam_task_assignation', 'cel_ecom_task_assignation')]
    );
    
    /**
     * hasFieldEditAccess: return if user has edit access right on a field
     * @param {String} fieldName
     * @param {String} userId
     * @return {Boolean}
     */
    public static Boolean hasFieldEditAccess(String objectName, String fieldName) {
        Boolean accessResult = false;
        if (String.isNotBlank(objectName) && String.isNotBlank(fieldName) && Schema.getGlobalDescribe().get(objectName) != null) {
            Map<String, Schema.SObjectField> objectFields = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap();

            if (objectFields.get(fieldName) != null) {
                Schema.DescribeFieldResult parameterField = objectFields.get(fieldName).getDescribe();
                accessResult = parameterField.isUpdateable();
            }
        }

        return accessResult;
    }

    public static MAp<string, user> getMapContactsUsers() {
        Map<string, user> mapContactsUsers = new Map<string, user>();
        List<user> users = [
            SELECT
                id,
                Name,
                IsActive,
                cel_CEGID_Main_Store_Name__c,
                cel_Retail_User_Spoken_Language__c,
                cel_Code_CGID_of_store__c,
                cel_CEGID_Retail_User_Code__c,
                cel_CEGID_Secondary_Stores_Name__c,
                cel_Corporate_Email__c,
                ContactId,
                cel_Country_User_Retail__c,
                cel_user_employee_status__c,
                cel_Entry_Date__c,
                LanguageLocaleKey,
                cel_Main_SA_Contact__c,
                ProfileId,
                UserRoleId,
                cel_UserCube_ID__c
            FROM User
            WHERE IsActive = TRUE AND cel_Main_SA_Contact__c != NULL
        ];
        for (user u : users) {
            mapContactsUsers.put(u.cel_Main_SA_Contact__c, u);
        }
        return mapContactsUsers;
    }

    public static Map<Id, user> getSystemUsers() {
        Map<Id, user> mapAdministratorUsers = new Map<id, user>([SELECT id, profile.name FROM user WHERE profile.name = 'System administrator']);

        return mapAdministratorUsers;
    }

    public static MAp<id, user> getMapUsers() {
        Map<id, user> mapUsers = new Map<id, user>(
            [
                SELECT
                    id,
                    name,
                    FirstName,
                    LastName,
                    Email,
                    IsActive,
                    cel_CEGID_Main_Store_Name__c,
                    cel_Retail_User_Spoken_Language__c,
                    cel_Code_CGID_of_store__c,
                    cel_CEGID_Retail_User_Code__c,
                    cel_CEGID_Secondary_Stores_Name__c,
                    cel_Corporate_Email__c,
                    ContactId,
                    cel_Country_User_Retail__c,
                    cel_user_employee_status__c,
                    cel_Entry_Date__c,
                    LanguageLocaleKey,
                    TimeZoneSidKey,
                    cel_Main_SA_Contact__c,
                    ProfileId,
                    UserRoleId,
                    cel_UserCube_ID__c
                FROM user
                WHERE isactive = TRUE
            ]
        );

        return mapUsers;
    }

    public static PermissionSet getPsetForUser(String profileName) {
        for (PermissionSet pset : psets) {
            if (!String.isBlank(profileName) && !String.isBlank(pset.label) && pset.label == profileName) {
                return pset;
            }
        }
        return null;
    }

    public static PermissionSetAssignment getOldPsetAssignment(String profileName, List<PermissionSetAssignment> psetAssignments) {
        Map<Id, String> psetMap = new Map<Id, String>();
        for (PermissionSet pset : psets) {
            psetMap.put(pset.Id, pset.label);
        }

        for (PermissionSetAssignment psetAssignment : psetAssignments) {
            String psetLabel = psetMap.get(psetAssignment.PermissionSetId);
            if (!String.isBlank(profileName) && !String.isBlank(psetLabel) && psetLabel == profileName) {
                return psetAssignment;
            }
        }
        return null;
    }

    public static Boolean checkIfExists(Id userId, Id psetId, List<PermissionSetAssignment> psetAssignments) {
        for (PermissionSetAssignment psetAssignment : psetAssignments) {
            if (psetAssignment.PermissionSetId == psetId && psetAssignment.AssigneeId == userId) {
                return true;
            }
        }
        return false;
    }

    public static void createAsyncPsetAssignments(Map<Id, Set<PermissionSet>> psetAssignmentToCreate) {
        createAsyncPsetAssignments(JSON.serialize(psetAssignmentToCreate));
    }

    @future
    public static void createAsyncPsetAssignments(String psetAssignments) {
        Map<Id, Set<PermissionSet>> psetAssignmentToCreate = (Map<Id, Set<PermissionSet>>) JSON.deserialize(
            psetAssignments,
            Map<Id, Set<PermissionSet>>.class
        );
        createPsetAssignments(psetAssignmentToCreate);
    }

    public static void createPsetAssignments(Map<Id, Set<PermissionSet>> psetAssignmentToCreate) {
        List<PermissionSetAssignment> psetAssignments = [
            SELECT id, AssigneeId, PermissionSetId
            FROM PermissionSetAssignment
            WHERE PermissionSet.IsCustom = TRUE AND AssigneeId IN :psetAssignmentToCreate.keySet()
        ];
        List<Id> psetGroupId = new List<Id>();
        List<PermissionSetAssignment> assignments = new List<PermissionSetAssignment>();
        for (Id key : psetAssignmentToCreate.keySet()) {
            for (PermissionSet pset : psetAssignmentToCreate.get(key)) {
                if (!CEL_UserMgr.checkIfExists(key, pset.Id, psetAssignments)) {
                    if (pset.PermissionSetGroupId != null) {
                        psetGroupId.add(pset.PermissionSetGroupId);
                    }
                    assignments.add(new PermissionSetAssignment(AssigneeId = key, PermissionSetId = pset.Id));
                }
            }
        }
        if (Test.isRunningTest()) {
            Test.calculatePermissionSetGroup(psetGroupId);
        }
        insert assignments;
    }
    /**
     * getContactFromUser: get contact associated to user
     * @param  : map<string, Contact>,Id
     * @return : Contact
     */
    public static Contact getContactFromUser(map<string, Contact> mapContacts, Id userID) {
        if (mapUsers.containsKey(userId)) {
            User user = mapUsers.get(userId);
            if (!String.IsEmpty(user.cel_CEGID_Retail_User_Code__c)) {
                return mapContacts.get(user.cel_CEGID_Retail_User_Code__c);
            } else if (!String.IsEmpty(user.cel_UserCube_ID__c)) {
                return mapContacts.get(user.cel_UserCube_ID__c);
            }
        }
        return null;
    }
    /**
     * getMapContact: Check if there is a contact associated to user, create it otherwise
     * @param  : set<id>
     * @return :  map<string, Contact>
     */
    public static map<string, Contact> getMapContact(set<id> usersID) {
        Map<String, Contact> contactsToReturn = new Map<String, Contact>();
        Map<String, User> mapUserCegid = new Map<String, User>();
        mapUsers = getMapUsers();
        for (Id userId : usersID) {
            if (mapUsers.containsKey(userId)) {
                User user = mapUsers.get(userId);
                if (!String.isEmpty(user.cel_CEGID_Retail_User_Code__c)) {
                    mapUserCegid.put(user.cel_CEGID_Retail_User_Code__c, user);
                }
                if (!String.isEmpty(user.cel_UserCube_ID__c)) {
                    mapUserCegid.put(user.cel_UserCube_ID__c, user);
                }
            }
        }
        List<Contact> listContact = [
            SELECT Id, cel_UserCube_ID__c, cel_ext_sale_associate_code__c
            FROM Contact
            WHERE cel_ext_sale_associate_code__c IN :mapUserCegid.keyset() OR cel_UserCube_ID__c IN :mapUserCegid.keyset()
        ];
        //Get the list of existing contact associated with the user
        for (Contact aContact : listContact) {
            String userKey = !String.isEmpty(aContact.cel_ext_sale_associate_code__c)
                ? aContact.cel_ext_sale_associate_code__c
                : aContact.cel_UserCube_ID__c;

            if (!contactsToReturn.containsKey(userKey)) {
                contactsToReturn.put(userKey, aContact);
            }
        }

        //check if exist associated contact
        for (String UserKey : mapUserCegid.keySet()) {
            if (!contactsToReturn.containsKey(UserKey)) {
                Contact relatedContactWithCegidCode = contactsToReturn.get(mapUserCegid.get(UserKey).cel_CEGID_Retail_User_Code__c);
                Contact relatedgContactWithCubeID = contactsToReturn.get(mapUserCegid.get(UserKey).cel_UserCube_ID__c);

                if (relatedContactWithCegidCode != null) {
                    contactsToReturn.put(UserKey, relatedContactWithCegidCode);
                } else if (relatedgContactWithCubeID != null) {
                    contactsToReturn.put(UserKey, relatedgContactWithCubeID);
                }
            }
        }
        return contactsToReturn;
    }

    public static List<user> getMainSaEligible(List<String> storeCodes) {
        return [
            SELECT Id, cel_CEGID_Main_Store_Name__c
            FROM User
            WHERE cel_CEGID_Main_Store_Name__c IN :storeCodes AND cel_Main_SA_Eligible__c = TRUE
        ];
    }
}