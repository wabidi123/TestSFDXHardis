global with sharing class CEL_BatchAssigneUserPermissionSet implements Database.Batchable<sObject>, Schedulable {
    static List<Id> usersId = new List<Id>();
    static Map<Id, Profile> profiles = new Map<Id, Profile>([SELECT id, Name FROM Profile]);
    static List<string> listeProfilesName = new List<string>{ '', 'cel-scheduler Profile', 'Sales Insights Integration User' };

    public CEL_BatchAssigneUserPermissionSet() {
    }

    public CEL_BatchAssigneUserPermissionSet(Set<Id> users) {
        usersId.addAll(users);
    }

    public void execute(SchedulableContext context) {
        Database.executeBatch(this);
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query =
            'SELECT Id, Profile.Name ' +
            '  FROM User ' +
            '  WHERE ' +
            '      Profile.Name NOT IN (\'' +
            String.join(listeProfilesName, '\',\'') +
            '\') ' +
            '      AND IsActive = TRUE ' +
            '      AND Id NOT IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSetGroupId != NULL) ';
        if (!usersId.isEmpty()) {
            query += ' AND Id IN (\'' + String.join(usersId, '\',\'') + '\')';
        }

        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<User> scope) {
        Map<Id, Set<PermissionSet>> psetAssignmentToCreate = new Map<Id, Set<PermissionSet>>();
        for (User user : scope) {
            Set<PermissionSet> psetList = new Set<PermissionSet>();
            PermissionSet pset = CEL_UserMgr.getPsetForUser(profiles.get(user.profileId)?.Name);
            PermissionSet psetGRP = CEL_UserMgr.getPsetForUser(String.join(new List<String>{ profiles.get(user.profileId)?.Name, 'GRP' }, ' '));
            if (pset != null) {
                psetList.add(pset);
            }
            if (psetGRP != null) {
                psetList.add(psetGRP);
            }

            if (!psetList.isEmpty()) {
                psetAssignmentToCreate.put(user.Id, psetList);
            }
        }
        if (!psetAssignmentToCreate.keySet().isEmpty()) {
            CEL_UserMgr.createPsetAssignments(psetAssignmentToCreate);
        }
    }

    global void finish(Database.BatchableContext BC) {
        Database.executeBatch(new CEL_BatchRemoveUserClosedStore(usersId));
    }
}