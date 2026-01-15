global class CEL_PartialDuplicates implements Database.Batchable<sObject>, Database.Stateful {
    
    private static List< String > similarToSearch = new List< String > {'M[','P[','L[','T[','W['};
    private static List <Account> potentialDupAccsPerIdGroup = new List<Account>();
    List<ID> accountIds = new List<ID>();

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT Id, RecordId, Name, DuplicateRecordSetId
                                         FROM DuplicateRecordItem
                                         WHERE (DuplicateRecordSetId IN (SELECT Id 
                                                                        FROM DuplicateRecordSet
                                                                        WHERE RecordCount > 1)) 
                                         AND createddate > 2020-04-17T09:58:11.000Z
                                        ]);
    }
    
    global void execute(Database.BatchableContext BC, List<DuplicateRecordItem> items) {

        Map <String, List<Id>> accountIdsByIdGroup = new Map <String, List<Id>>();
        List<Account> globalAccountList = new List<Account>();

        // group dedup record id by iggroupdedup, get a map of dedupid and list of account ids
        for (DuplicateRecordItem dupRecItem : items) {
            if (accountIdsByIdGroup.containsKey(dupRecItem.DuplicateRecordSetId)) {
                accountIdsByIdGroup.get(dupRecItem.DuplicateRecordSetId).add(dupRecItem.RecordId);
            } else {
                List<Id> duplicateRecs = new List<Id>();
                duplicateRecs.add(dupRecItem.RecordId);
                accountIdsByIdGroup.put(dupRecItem.DuplicateRecordSetId, duplicateRecs);
            }
        }
        
        System.debug(accountIdsByIdGroup);
        
        // All the account ids to query
        for (DuplicateRecordItem item : items) {
            accountIds.add(item.RecordId);
            
        }
        
        // get all the dedup accounts
        potentialDupAccsPerIdGroup = [SELECT Id, cel_Similar_To_ID__c, cel_duplicates_similarity__c, cel_potential_duplicates_identified__c, cel_global_client_merge_checksum__c 
                                                     FROM Account 
                                                     WHERE Id IN :accountIds AND cel_potential_duplicates_identified__c = false 
                                      				 AND recordtype.name = 'Master'];
        
        // use the map dedeup and id account to set id group in the similar id field
        for (String groupId : accountIdsByIdGroup.keySet()) {
            for (String id : accountIdsByIdGroup.get(groupId)) {
                for (Account account : potentialDupAccsPerIdGroup) {
                    if (account.id == id) {
                        account.cel_Similar_To_ID__c = groupId;
                    }
                }
            }
        }
        
        Database.update(potentialDupAccsPerIdGroup, false);
        
    }
    
    global void finish(Database.BatchableContext BC) {
        
        // get all the dedup accounts
        List<Account> accountListWithSimilarGroup = [SELECT Id, cel_Similar_To_ID__c, cel_duplicates_similarity__c, cel_potential_duplicates_identified__c, cel_global_client_merge_checksum__c 
                                                     FROM Account 
                                                     WHERE Id IN :accountIds];
        Map <String, List<Account>> accountGroup = new Map<String, List<Account>>();
        List< String > similarToSearch = new List< String > {'M[','P[','L[','T[','W['};
        
        List<Account> accountsToUpdate = new List<Account>();
        
        for (Account account : accountListWithSimilarGroup) {
            if (accountGroup.containsKey(account.cel_Similar_To_ID__c)) {
                accountGroup.get(account.cel_Similar_To_ID__c).add(account);
            } else {
                List<Account> accountsList = new List<Account>();
                accountsList.add(account);
                accountGroup.put(account.cel_Similar_To_ID__c, accountsList);
            }
        }
        
        for (String similarIdGroup : accountGroup.keySet()) {
            String similars = '';
            for (String similar : similarToSearch) {
                for (Account account : accountGroup.get(similarIdGroup)) {
                    if (account.cel_global_client_merge_checksum__c != null && account.cel_global_client_merge_checksum__c.contains(similar) 
                        && !similars.contains(similar)) {
                            System.debug('account updated..' + account.id);
                            similars = similars + similar + ';';
                        }
                }
            }
            for (Account account : accountGroup.get(similarIdGroup)) {
                similars = similars.replace('[', '');
                account.cel_potential_duplicates_identified__c = true;
                account.cel_duplicates_similarity__c = similars;
                accountsToUpdate.add(account);
            }
        }
        
        Database.update(accountsToUpdate, false);
        
	}
    
}