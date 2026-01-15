public with sharing class CEL_TransactionTriggerHandler extends TriggerHandler {
    private List<cel_Transaction__c> newList;
    private Map<Id, cel_Transaction__c> oldMap;
    static String ccmConsent = CEL_Constants.consentPurpose.get('CCM');
    static String transactionConsent = CEL_Constants.consentType.get('Transaction');
    static Map<String, cel_email_task__mdt> emailTaskCustomMetadata = CEL_CustomMetadataMgr.getMapMetadatas();

    public CEL_TransactionTriggerHandler() {
        this.newList = (List<cel_Transaction__c>) Trigger.new;
        this.oldMap = (Map<Id, cel_Transaction__c>) Trigger.oldMap;
        /* This Trigger does not fire the account trigger */
        ObjectUtilDuplicated.TransactionTriggerFired = true;
    }

    public override String getHandlerName() {
        return 'CEL_TransactionTriggerHandler';
    } 
    /**
     * afterUpdate : [description]
     */
    public override void afterUpdate() {
        List<Task> tasks = new List<Task>();
        Set<String> saIds = new Set<String>();
        Set <Id> tasksIds = new Set<Id>();
        List<Individual> individualToUpsert = createOrUpdateIndividual(newList);
        if (!individualToUpsert.isEmpty()) {
            upsert individualToUpsert;
        }
        for (cel_Transaction__c atrans : newList) {
            if ((atrans.cel_sa_to_notify__c != null && oldMap.get(atrans.Id).cel_sa_to_notify__c == null) && atrans.cel_notify_sa__c == true) {
                saIds.add(atrans.cel_sa_to_notify__c);
            }
        if (atrans.cel_reservation_sold__c  && ! oldMap.get(atrans.Id).cel_reservation_sold__c && atrans.cel_transaction_type__c == 'RRN'){
                tasksIds.add(atrans.Id);
            }
        }
        if (tasksIds.size() > 0){
            closeTasks(tasksIds);
        }
        Map<String, User> mapCEGID_RetailUsers = CEL_TaskMgr.getMapUsersFromCegid(saIds);
        for (cel_Transaction__c atrans : newList) {
            if ((atrans.cel_sa_to_notify__c != null && oldMap.get(atrans.Id).cel_sa_to_notify__c == null)) {
                if (mapCEGID_RetailUsers.containsKey(atrans.cel_sa_to_notify__c)) {
                    tasks.add(
                        CEL_Task_Helper.createTask(
                            emailTaskCustomMetadata.get('dts_meta'),
                            mapCEGID_RetailUsers.get(atrans.cel_sa_to_notify__c).Id,
                            emailTaskCustomMetadata.get('dts_meta').cel_type__c,
                            Date.Today(),
                            aTrans.cel_AccountId__c,
                            null,
                            aTrans.Id,
                            null,
                            CEL_Constants.TaskClientelingID,
                            null
                        )
                    );
                }
            }
        }
        if (tasks.size() > 0) {
            insert tasks;
        }
    }

    /**
     * createOrUpdateIndividual : Create or update consent from transactions
     * @param {Map<ID,cel_Transaction__c>} mapAccountTransa
     * @return {List<Individual>}
     */
    private List<Individual> createOrUpdateIndividual(List<cel_transaction__c> transactions) {
        List<Individual> individualsToUpsert = new List<Individual>();
        List<Id> relatedAccounts = new List<Id>();
        Map<ID, Individual> mapAccountTransactionConsent = new Map<ID, Individual>();
        Map<ID, Individual> mapAccountCcmConsent = new Map<ID, Individual>();
        Boolean updateConsentTransaction = false;

        for (cel_Transaction__c transa : transactions) {
            relatedAccounts.add(transa.cel_AccountId__c);
        }

        List<Individual> listExistingIndiv = new List<Individual>(
            [
                SELECT Id, cel_Consent_log__c, cel_consent_status__c, cel_purpose__c, cel_Type__c, cel_start_date_consentment__c
                FROM Individual
                WHERE cel_Consent_log__c = :relatedAccounts AND (cel_purpose__c = :ccmConsent OR cel_Type__c = :transactionConsent)
                ORDER BY createdDate DESC
            ]
        );

        for (Individual indiv : listExistingIndiv) {
            if (indiv.cel_purpose__c == ccmConsent) {
                mapAccountCcmConsent.put(indiv.cel_consent_log__c, indiv);
            }
            if (indiv.cel_Type__c == transactionConsent) {
                mapAccountTransactionConsent.put(indiv.cel_consent_log__c, indiv);
            }
        }
        for (cel_Transaction__c trans : transactions) {
            updateConsentTransaction = false;
            mapIndivToUpsert(trans, updateConsentTransaction, mapAccountTransactionConsent, mapAccountCcmConsent);
        }

        individualsToUpsert.addAll(mapAccountTransactionConsent.values());
        individualsToUpsert.addAll(mapAccountCcmConsent.values());

        return individualsToUpsert;
    }
    private void mapIndivToUpsert(
        cel_Transaction__c trans,
        Boolean updateConsentTransaction,
        Map<ID, Individual> mapAccountTransactionConsent,
        Map<ID, Individual> mapAccountCcmConsent
    ) {
        Id accountId = trans.cel_AccountId__c;
        if (mapAccountTransactionConsent.containsKey(accountId)) {
            Individual existingTransactionConsent = mapAccountTransactionConsent.get(accountId);
            if (
                existingTransactionConsent.cel_start_date_consentment__c == null ||
                existingTransactionConsent.cel_start_date_consentment__c < trans.cel_transaction_accounting_date__c
            ) {
                Individual indToUpdate = CEL_IndividualMgr.constructIndividualFromTransaction(trans);
                indToUpdate.Id = existingTransactionConsent.Id;
                mapAccountTransactionConsent.put(existingTransactionConsent.cel_consent_log__c, indToUpdate);
                updateConsentTransaction = true;
            }
        } else {
            Individual newTransactionConsent = CEL_IndividualMgr.constructIndividualFromTransaction(trans);
            mapAccountTransactionConsent.put(accountId, newTransactionConsent);
            updateConsentTransaction = true;
        }

        // Update CCM Consent if is not OFF
        if (mapAccountCcmConsent.containsKey(accountId) && updateConsentTransaction) {
            Individual existingOptinConsent = mapAccountCcmConsent.get(accountId);
            existingOptinConsent.cel_start_date_consentment__c = trans.cel_transaction_accounting_date__c;
            existingOptinConsent.cel_consent_status__c = CEL_Constants.consentStatus.get('ON');
            mapAccountCcmConsent.put(accountId, existingOptinConsent);
        }
    }

    @Future
    public static void closeTasks(Set<Id> transIds) {
        List<Task> tasksToUpdate = [
            SELECT Id, cel_Customer_Task_Type__c, Status, cel_Activity_Status__c
            FROM Task
            WHERE cel_Transaction__c IN :transIds AND cel_Customer_Task_Type__c = 'RE' AND Status != 'CLOSED'
        ];
        for (Task aTask : tasksToUpdate) {
            aTask.Status = 'CLOSED';
            aTask.cel_Activity_Status__c = 'NOTD';
        }
        update taskstoUpdate;
    }
}