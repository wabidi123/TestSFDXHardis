global class CEL_BatchMerge_TrackingLine implements Database.Batchable<sObject> {
    DateTime startDate = Date.today();
    DateTime endDate = Datetime.now();
    global CEL_BatchMerge_TrackingLine() {
    }
    global CEL_BatchMerge_TrackingLine(DateTime startDateIn, DateTime endDateIn) {
        startDate = startDateIn;
        endDate = endDateIn;
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT id, cel_customer_creation_date__c, cel_customer__r.name, cel_customer__r.cel_origine__c, cel_email__c
                FROM cel_tracking_line__c
                WHERE
                    cel_channel__c = 'ECO'
                    AND cel_customer__r.cel_origine__c = 'GNO'
                    AND cel_customer__r.RecordTypeId = :CEL_Constants.peronAccountRtID
                    AND cel_email__c != NULL
                    AND createdDate >= :startDate
                    AND createdDate <= :endDate
                ORDER BY cel_email__c
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<cel_tracking_line__c> items) {
        //emailsMap : Map key : Email , list des trackingLines
        Map<String, List<cel_tracking_line__c>> emailsMap = new Map<String, List<cel_tracking_line__c>>();
        Set<Id> gnoAccountIds = new Set<Id>();
        for (cel_tracking_line__c trackLine : items) {
            if (!emailsMap.containsKey(trackLine.cel_email__c)) {
                emailsMap.put(trackLine.cel_email__c, new List<cel_tracking_line__c>());
            }
            emailsMap.get(trackLine.cel_email__c).add(trackLine);
            gnoAccountIds.add(trackLine.cel_customer__c);
        }

        // Map Account GNO
        Map<Id, Account> accountsGNO = getGNOAccount(gnoAccountIds);

        // Map  accountsMap : Key Email , List des accounts
        Map<String, List<Account>> accountsMap = getAccountFromTrackingLineEmails(emailsMap.keySet());

        // Get All Emails Indiv Results
        Map<Id, List<et4ae5__IndividualEmailResult__c>> mapAccIndivEmail = getIndividualEmailResultForGNOAccount(accountsGNO.keySet());

        List<cel_tracking_line__c> trackLineToUpdate = new List<cel_tracking_line__c>();
        Map<Id, List<et4ae5__IndividualEmailResult__c>> IndivEmailResultsToUpdate = new Map<Id, List<et4ae5__IndividualEmailResult__c>>();
        Set<Account> accountsOrphelins = new Set<Account>();

        for (String persEmail : emailsMap.keySet()) {
            if (accountsMap.containsKey(persEmail)) {
                // Accounts sorted with last Interaction date la plus récente
                List<Account> sortedAccounts = sortAccount(accountsMap.get(persEmail));
                Account selectedAccount = sortedAccounts.get(0);
                if (selectedAccount != null) {
                    for (cel_tracking_line__c trackln : emailsMap.get(persEmail)) {
                        if (accountsGNO.get(trackln.cel_customer__c) != null) {
                            if (
                                !IndivEmailResultsToUpdate.containsKey(trackln.cel_customer__c) &&
                                (mapAccIndivEmail.containsKey(accountsGNO.get(trackln.cel_customer__c).id))
                            ) {
                                // Get Individual Email Results to update
                                List<et4ae5__IndividualEmailResult__c> LookUpListIMR = mapIMRToUpdate(
                                    accountsGNO.get(trackln.cel_customer__c),
                                    selectedAccount,
                                    mapAccIndivEmail
                                );
                                IndivEmailResultsToUpdate.put(trackln.cel_customer__c, LookUpListIMR);
                            }
                            // Get  Accounts orphelins to update
                            Account accnt = desactivateAccount(accountsGNO.get(trackln.cel_customer__c), selectedAccount.Id);
                            accountsOrphelins.add(accnt);
                        }
                        // Get Tracking Line to update
                        trackln.cel_customer__c = selectedAccount.Id;
                        trackLineToUpdate.add(trackln);
                    }
                }
            }
        }
        if (trackLineToUpdate.size() > 0) {
            update trackLineToUpdate;
        }
        List<et4ae5__IndividualEmailResult__c> lstIndivEmailResults = new List<et4ae5__IndividualEmailResult__c>();
        for (List<et4ae5__IndividualEmailResult__c> lst : IndivEmailResultsToUpdate.values()) {
            lstIndivEmailResults.addAll(lst);
        }
        if (lstIndivEmailResults.size() > 0) {
            update lstIndivEmailResults;
        }
        if (accountsOrphelins.size() > 0) {
            update new List<Account>(accountsOrphelins);
        }
    }

    /**
     * Return GNO Accounts list
     * @param {Set<Id>} gnoAccountIds
     */
    public Map<Id, Account> getGNOAccount(Set<Id> gnoAccountIds) {
        return new Map<ID, Account>(
            [
                SELECT
                    id,
                    CreatedDate,
                    FirstName,
                    LastName,
                    cel_last_interaction_date__c,
                    cel_origine__c,
                    cel_creation_date__c,
                    cel_master_account_id__c
                FROM account
                WHERE RecordTypeId = :CEL_Constants.peronAccountRtID AND cel_origine__c = 'GNO' AND Id IN :gnoAccountIds
            ]
        );
    }

    /**
     * Return non GNO Account list from tracking Line's emails
     * @param {Set<String>} emails
     */
    public Map<String, List<Account>> getAccountFromTrackingLineEmails(Set<String> emails) {
        List<Account> accounts = [
            SELECT
                id,
                CreatedDate,
                FirstName,
                LastName,
                cel_last_interaction_date__c,
                cel_origine__c,
                cel_creation_date__c,
                cel_PersonEmail__c,
                PersonContactId
            FROM account
            WHERE RecordTypeId = :CEL_Constants.peronAccountRtID AND cel_origine__c != 'GNO' AND cel_PersonEmail__c IN :emails
        ];

        Map<String, List<Account>> accountsMap = new Map<String, List<Account>>();
        for (Account acc : accounts) {
            if (!accountsMap.containsKey(acc.cel_PersonEmail__c)) {
                accountsMap.put(acc.cel_PersonEmail__c, new List<Account>());
            }
            accountsMap.get(acc.cel_PersonEmail__c).add(acc);
        }
        return accountsMap;
    }

    /**
     * Return List des Indiv Email Result To Update
     * @param {Account} gnoAccount
     * @param {Account} targetAccount
     * @param {Map<Id,List<et4ae5__IndividualEmailResult__c>>} individualEmailMap
     */
    public List<et4ae5__IndividualEmailResult__c> mapIMRToUpdate(
        Account gnoAccount,
        Account targetAccount,
        Map<Id, List<et4ae5__IndividualEmailResult__c>> individualEmailMap
    ) {
        List<et4ae5__IndividualEmailResult__c> LookUpListIMR = new List<et4ae5__IndividualEmailResult__c>();
        for (et4ae5__IndividualEmailResult__c IMRToMerge : individualEmailMap.get(gnoAccount.id)) {
            LookUpListIMR.add(new et4ae5__IndividualEmailResult__c(et4ae5__Contact__c = targetAccount.PersonContactId, id = IMRToMerge.id));
        }
        return LookUpListIMR;
    }

    /**
     * Return List of Accounts sorted by last Interaction date most recent
     * @param {List<Account>} lstaccnts
     */
    public List<Account> sortAccount(List<Account> lstaccnts) {
        CEL_BatchMerge_TrackingLine.CompareMasterSlaveAccountsOnDate[] AccList = new List<CEL_BatchMerge_TrackingLine.CompareMasterSlaveAccountsOnDate>();
        List<Account> lstsorted = new List<Account>();
        for (Account acc : lstaccnts) {
            AccList.add(new CEL_BatchMerge_TrackingLine.CompareMasterSlaveAccountsOnDate(acc));
        }
        AccList.sort();
        for (Integer i = 0; i < lstaccnts.size(); i++) {
            lstsorted.add(AccList[i].account);
        }
        return lstsorted;
    }

    /**
     * Set fields for account to be desactivated
     * @param {Account} accnt
     * @param {Id} masterAccount
     */
    public Account desactivateAccount(Account accnt, Id masterAccount) {
        Account accountToClose = new Account();
        accountToClose = accnt;
        accountToClose.cel_is_active__pc = false;
        accountToClose.RecordTypeId = CEL_Constants.slavePersonAccountRtID;
        accountToClose.cel_master_account_id__c = masterAccount;
        accountToClose.cel_desactivation_date__c = Date.today();
        return accountToClose;
    }
    /**
     * Get All Indiv Email Results
     * @param {Set<Id>} gnoAccountIds
     */
    public Map<Id, List<et4ae5__IndividualEmailResult__c>> getIndividualEmailResultForGNOAccount(Set<Id> gnoAccountIds) {
        Map<Id, List<et4ae5__IndividualEmailResult__c>> mapAccIndivEmail = new Map<id, List<et4ae5__IndividualEmailResult__c>>();

        List<et4ae5__IndividualEmailResult__c> listeIndivEmail = [
            SELECT id, et4ae5__Contact__c, et4ae5__Contact__r.AccountId
            FROM et4ae5__IndividualEmailResult__c
            WHERE et4ae5__Contact__r.AccountId IN :gnoAccountIds
        ];
        for (et4ae5__IndividualEmailResult__c ie : listeIndivEmail) {
            if (!mapAccIndivEmail.containsKey(ie.et4ae5__Contact__r.AccountId)) {
                mapAccIndivEmail.put(ie.et4ae5__Contact__r.AccountId, new List<et4ae5__IndividualEmailResult__c>());
            }
            mapAccIndivEmail.get(ie.et4ae5__Contact__r.AccountId).add(ie);
        }
        return mapAccIndivEmail;
    }

    global void finish(Database.BatchableContext BC) {
    }

    /**
     * Inner Class to Compare potential Master Accounts
     */
    public class CompareMasterSlaveAccountsOnDate implements Comparable {
        public Account account = new account();

        // Constructor
        public CompareMasterSlaveAccountsOnDate(Account ac) {
            Account = ac;
        }

        public Integer compareTo(Object compareTo) {
            CompareMasterSlaveAccountsOnDate comp = (CompareMasterSlaveAccountsOnDate) compareTo;

            Integer returnValue = 0;
            if (account.cel_last_interaction_date__c != null && comp.account.cel_last_interaction_date__c != null) {
                if (account.cel_last_interaction_date__c > comp.account.cel_last_interaction_date__c) {
                    return -1;
                } else {
                    return 1;
                }
            } else if (account.cel_creation_date__c != null && comp.account.cel_creation_date__c != null) {
                if (account.cel_creation_date__c > comp.account.cel_creation_date__c) {
                    return -1;
                } else {
                    return 1;
                }
            } else if (account.LastModifiedDate != null && comp.account.LastModifiedDate != null) {
                if (account.LastModifiedDate > comp.account.LastModifiedDate) {
                    return -1;
                } else {
                    return 1;
                }
            }

            return returnValue;
        }
    }
}