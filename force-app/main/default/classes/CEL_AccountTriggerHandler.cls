public class CEL_AccountTriggerHandler extends TriggerHandler {
    static Id storeRtID = CEL_Constants.storeRtID;
    static Id transcoAreaRtID = CEL_Constants.transcoAreaRtID;
    static Set<String> activeChannels = new Set<String>{'RETAIL', 'RE', 'OUTLET', 'OU'};
    static list<cel_transcodification__c> allTransco = [
        SELECT ID, Name, cel_transcodification_code__c
        FROM cel_transcodification__c
        WHERE RecordTypeId = :transcoAreaRtID
    ];

    static list<Account> lsAccount = [
        SELECT ID, Name, cel_store_code_Y2__c, cel_main_store__c, cel_customer_main_store__c, cel_addr_1_country__c
        FROM Account
        WHERE RecordTypeId = :storeRtID AND cel_store_code_Y2__c != NULL
    ];

    private List<Account> newItems;
    private Map<Id, Account> oldItemMap;
    private List<Account> oldItems;
    private Map<Id, Account> itemMap;

    public CEL_AccountTriggerHandler() {
        this.newItems = (List<Account>) Trigger.new;
        this.oldItemMap = (Map<Id, Account>) Trigger.oldMap;
        this.oldItems = (List<Account>) Trigger.old;
        this.itemMap = (Map<Id, Account>) Trigger.newMap;
    }

    public override String getHandlerName() {
        return 'CEL_AccountTriggerHandler';
    }

    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        Map<String, ID> mapTranscoAreaByCode = new Map<String, ID>();
        Map<String, account> mapStoreLabelByCode = new Map<String, account>();
        Map<Id, String> mapCountries = new Map<Id, String>();
        Set<Id> ids = new Set<Id>();
        for (cel_transcodification__c tr : allTransco) {
            mapTranscoAreaByCode.put(tr.Name, tr.ID);
        }

        for (Account a : lsAccount) {
            mapStoreLabelByCode.put(a.cel_store_code_Y2__c, a);
        }
        for (Account account : newItems) {
            if (account.cel_main_store__c != null && account.RecordTypeId != storeRtID) {
                ids.add(account.cel_main_store__c);
            }
        }
        if (ids.size() > 0) {
            mapCountries = getCountryMainStore(ids);
        }

        for (Account account : newItems) {
            if (account.RecordTypeId != storeRtID) {
                    
                setLocalCustomer(account);
                CalculChecksumCompleted(account);
                checkModificationUserAndUpdate(account);
                updateSegmentLabel(account, account.cel_segmentation__c);
                getStoreLabelByCode(account, mapStoreLabelByCode);
                updateSalutationLabel(account, account.Salutation);
                setLineFollowerJap(account);
                setLineFollowerTha(account);
                setLineFollowerTaiwan(account);
            } else {
                updateStoreArea(account, mapTranscoAreaByCode);
                setCcareEmailActive(account);
            }
            UpdateCurrency(account);
            UpdatePersonAccount(account);
            globalPercentCalculate(account);
            if (account.cel_nationality__c == null) {
                account.cel_nationality__c = '999';
            }
            CEL_SFMCSyncFlag_Helper.CalculateSFMCSyncFlag(account);
        }
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        if (!ObjectUtilDuplicated.TransactionTriggerFired) {
            if (
                System.isFuture() == false &&
                newItems.size() == 1 &&
                newItems.get(0).recordtypeid == CEL_Constants.peronAccountRtID &&
                !skipMergeForCNClients(newItems.get(0)) &&
                (newItems.get(0).cel_global_client_checksum__c.contains('M[') ||
                newItems.get(0).cel_global_client_checksum__c.contains('T[') ||
                newItems.get(0).cel_global_client_checksum__c.contains('L[') ||
                newItems.get(0).cel_global_client_checksum__c.contains('K['))
            ) {
                Account a = newItems.get(0);
                launchMerge(a, newItems);
            }
        }
        calculateNearStore();
    }
    /**
     * Trigger handle on before update
     */
    public override void beforeUpdate() {
        if (!ObjectUtilDuplicated.TransactionTriggerFired && !FeatureManagement.checkPermission('AccountTriggerByPassUpdate')) {
            Schema.DescribeFieldResult fieldResult = Account.cel_segmentation__c.getDescribe();
            List<Schema.PicklistEntry> segmentations = fieldResult.getPicklistValues();
            Map<Id, String> mapCountries = new Map<Id, String>();
            Map<String, ID> mapTranscoAreaByCode = new Map<String, ID>();
            Map<ID, Individual> mapConsentsByAccountId = new Map<ID, Individual>();
            Map<String, account> mapStoreLabelByCode = new Map<String, account>();
            String purposeCCM = CEL_Constants.consentPurpose.get('CCM');
            List<Individual> individualToUpdate = new List<Individual>();
            Account oldAccount;
            Individual actualConsent;
            String actualConsentStatus;
            Boolean consentStatus;
            String newConsentStatus;
            Set<String> username = new Set<String>();
            Set<Id> ids = new Set<Id>();
            MAP<String, User> mapuser = new Map<String, User>();
            checkSensitiveFields(oldItemMap, newItems);
            for (cel_transcodification__c tr : allTransco) {
                mapTranscoAreaByCode.put(tr.Name, tr.ID);
            }
            for (Account a : lsAccount) {
                mapStoreLabelByCode.put(a.cel_store_code_Y2__c, a);
            }
            List<Individual> existingConsents = [
                SELECT ID, cel_consent_log__c, cel_start_date_consentment__c, cel_consent_status__c
                FROM Individual
                WHERE cel_Consent_log__c IN :newItems AND cel_Purpose__c = :purposeCCM
            ];

            for (Individual c : existingConsents) {
                mapConsentsByAccountId.put(c.cel_consent_log__c, c);
            }
            for (Account aAccount : newItems) {
                if (
                    aAccount.RecordTypeId == storeRtID &&
                    aAccount.cel_store_manager_fullname__c != null &&
                    oldItemMap.get(aAccount.Id).cel_store_manager_fullname__c != aAccount.cel_store_manager_fullname__c
                ) {
                    username.add(aAccount.cel_store_manager_fullname__c);
                }
            }
            if (!username.isEmpty()) {
                List<User> users = [SELECT Name, FederationIdentifier, FirstName, LastName FROM user WHERE name IN :username];
                for (User u : users) {
                    mapuser.put(u.Name.trim().toLowerCase(), u);
                }
            }

            for (Account account : newItems) {
                if (account.cel_main_store__c != null && account.RecordTypeId != storeRtID) {
                    ids.add(account.cel_main_store__c);
                }
            }
            if (ids.size() > 0) {
                mapCountries = getCountryMainStore(ids);
            }

            for (Account updatedAccount : newItems) {
                CalculChecksumCompleted(updatedAccount);
                consentStatus = CEL_AccountMgr.getOptinConsent(updatedAccount);
                newConsentStatus = String.valueOf(consentStatus);
                actualConsent = mapConsentsByAccountId.get(updatedAccount.Id);
                actualConsentStatus = actualConsent != null ? actualConsent.cel_consent_status__c : null;

                if (updatedAccount.RecordTypeId != storeRtID) {
                    if (
                        oldItemMap.get(updatedAccount.Id).cel_segmentation__c != null &&
                        updatedAccount.cel_segmentation__c != null &&
                        CEL_Constants.segmentationMap.containsKey(updatedAccount.cel_segmentation__c) &&
                        CEL_Constants.segmentationMap.containsKey(oldItemMap.get(updatedAccount.Id).cel_segmentation__c) &&
                        oldItemMap.get(updatedAccount.Id).cel_segmentation__c != updatedAccount.cel_segmentation__c
                    )  {
                        Integer oldSegValue =
                        CEL_Constants.segmentationMap.get(oldItemMap.get(updatedAccount.Id).cel_segmentation__c);
                        integer NewSegValue = CEL_Constants.segmentationMap.get(updatedAccount.cel_segmentation__c);
                        if (
                            OldSegValue == CEL_Constants.segmentationMap.size() &&
                            updatedAccount.cel_first_purchase_date__c != null &&
                            updatedAccount.cel_creation_date__c < updatedAccount.cel_first_purchase_date__c
                        ) {
                            updatedAccount.cel_segment_trend__c = 'CP';
                        // Downgrade (worse segment)
                        } else if (NewSegValue > OldSegValue) {
                            updatedAccount.cel_segment_trend__c = 'Downgrade';
                        // Upgrade (better segment)
                        } else if (NewSegValue < OldSegValue && OldSegValue != CEL_Constants.segmentationMap.size()) {
                            updatedAccount.cel_segment_trend__c = 'Upgrade';
                        }
                    }

                    if (updatedAccount.Id != null && oldItemMap.containsKey(updatedAccount.Id)) {
                        oldAccount = oldItemMap.get(updatedAccount.Id);
                    }
                    if (
                        (updatedAccount.cel_addr_1_line_1__c != null &&
                        updatedAccount.cel_addr_1_line_1__c != oldAccount.cel_addr_1_line_1__c) ||
                        (updatedAccount.cel_addr_1_line_2__c != null &&
                        updatedAccount.cel_addr_1_line_2__c != oldAccount.cel_addr_1_line_2__c) ||
                        (updatedAccount.cel_addr_1_line_3__c != null &&
                        updatedAccount.cel_addr_1_line_3__c != oldAccount.cel_addr_1_line_3__c) ||
                        (updatedAccount.cel_addr_1_zipcode__c != null &&
                        updatedAccount.cel_addr_1_zipcode__c != oldAccount.cel_addr_1_zipcode__c) ||
                        (updatedAccount.cel_addr_1_region__c != null &&
                        updatedAccount.cel_addr_1_region__c != oldAccount.cel_addr_1_region__c) ||
                        (updatedAccount.cel_addr_1_city__c != null &&
                        updatedAccount.cel_addr_1_city__c != oldAccount.cel_addr_1_city__c) ||
                        (updatedAccount.cel_addr_1_region__c != null &&
                        updatedAccount.cel_addr_1_region__c != oldAccount.cel_addr_1_region__c) ||
                        (updatedAccount.cel_addr_1_country__c != null &&
                        updatedAccount.cel_addr_1_country__c != oldAccount.cel_addr_1_country__c)
                    ) {
                        updatedAccount.cel_rcu_update__c = true;
                    }
                    if (
                        actualConsentStatus != null &&
                        actualConsentStatus != newConsentStatus &&
                        updatedAccount.AccountSource != CEL_Constants.accountModificationFrom.get('IndividualTrigger')
                    ) {
                        actualConsent.cel_consent_status__c = newConsentStatus;
                        if (newConsentStatus == CEL_Constants.consentStatus.get('ON')) {
                            actualConsent.cel_start_date_consentment__c = Datetime.now();
                        }
                        actualConsent.cel_updated_by_trigger__c = true;
                        individualToUpdate.add(actualConsent);
                    }
                    setLocalCustomer(updatedAccount);

                    getStoreLabelByCode(updatedAccount, mapStoreLabelByCode);
                    updateSegmentLabel(updatedAccount, updatedAccount.cel_segmentation__c);
                    checkModificationUserAndUpdate(updatedAccount);
                    updateSalutationLabel(updatedAccount, updatedAccount.Salutation);
                    UpdatePersonAccount(updatedAccount);
                } else {
                    updateStoreArea(updatedAccount, mapTranscoAreaByCode);
                    getStoreFieldFromUser(updatedAccount, mapuser);
                    setCcareEmailActive(updatedAccount);
                }
                globalPercentCalculate(updatedAccount);
                if (updatedAccount.cel_nationality__c == null) {
                    updatedAccount.cel_nationality__c = '999';
                }
                CEL_SFMCSyncFlag_Helper.CalculateSFMCSyncFlag(updatedAccount);
                if (String.isBlank(oldItemMap.get(updatedAccount.Id).cel_line_id__c) && !String.isBlank(updatedAccount.cel_line_id__c)) {
                    setLineFollowerJap(updatedAccount);
                }
                if (String.isBlank(oldItemMap.get(updatedAccount.Id).cel_line_id_tha__c) && !String.isBlank(updatedAccount.cel_line_id_tha__c)) {
                    setLineFollowerTha(updatedAccount);
                }
                if (String.isBlank(oldItemMap.get(updatedAccount.Id).cel_line_id_twn__c) && !String.isBlank(updatedAccount.cel_line_id_twn__c)) {
                    setLineFollowerTaiwan(updatedAccount);
                }
            }
            if (!individualToUpdate.isEmpty()) {
                update individualToUpdate;
            }
            /*****************Jira Ticket :1338 Use Case :unsubscribe ==> update optout date email 1/2 ********************** */
            Account accountsToUpdate = newItems.get(0);
            if (oldItems.get(0).cel_do_not_email__c == true && newItems.get(0).cel_do_not_email__c == false) {
                accountsToUpdate.cel_date_optout_email1__c = DateTime.now();
            }
            if (oldItems.get(0).cel_second_email_optin__c == true && newItems.get(0).cel_second_email_optin__c == false) {
                accountsToUpdate.cel_date_optout_email2__c = DateTime.now();
            }
        }
    }

    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
        if (!FeatureManagement.checkPermission('AccountTriggerByPassUpdate')) {
            // launch merge on person account and when client global checksum has changed
            if (
                System.isFuture() == false &&
                !ObjectUtilDuplicated.UpdateComingFromInsert &&
                !ObjectUtilDuplicated.runUpdateOnce &&
                !ObjectUtilDuplicated.TransactionTriggerFired &&
                newItems.size() == 1 &&
                newItems.get(0).recordtypeid == CEL_Constants.peronAccountRtID &&
                !skipMergeForCNClients(newItems.get(0)) &&
                (newItems.get(0).cel_global_client_checksum__c.contains('M[') ||
                newItems.get(0).cel_global_client_checksum__c.contains('T[') ||
                newItems.get(0).cel_global_client_checksum__c.contains('L[') ||
                newItems.get(0).cel_global_client_checksum__c.contains('K['))
            ) {
                Account a = newItems.get(0);
                launchMerge(a, newItems);
            }

            // *************************************** //
            Set<Id> accids = itemMap.keySet();
            List<Task> tasksToUpdate = new List<Task>();
            Map<String, Task> mapAccountTask = new Map<String, Task>();
            //Exclude Top Client Reassignation Task
            List<Account> accounts = [
                SELECT
                    id,
                    OwnerId,
                    Owner.LanguageLocaleKey,
                    cel_Main_SA__c,
                    owner.cel_Retail_User_Spoken_Language__c,
                    owner.profileId,
                    (
                        SELECT id, OwnerId, cel_CAM__c, cel_CAM_ID__c, description, subject, Priority, cel_Customer_Task_Type__c
                        FROM tasks
                        WHERE cel_Activity_Status__c = 'TODO' AND cel_Customer_Task_Type__c != 'TCR'
                    )
                FROM account
                WHERE Id IN :accids
            ];
            //  Top Client Reassignation Task
            List<Task> tasks = [
                SELECT id, whatid, cel_Customer_Task_Type__c, cel_Activity_Status__c
                FROM task
                WHERE cel_Activity_Status__c = 'TODO' AND cel_Customer_Task_Type__c = 'TCR' AND whatid IN :accids
            ];
            for (Task tsk : tasks) {
                mapAccountTask.put(tsk.whatid, tsk);
            }
            if (mapAccountTask.size() > 0) {
                TasksToUpdate.addall(UpdateTaskMainSA(accounts, oldItemMap, mapAccountTask));
            }
            tasksToUpdate.addall(UpdateTask(accounts, oldItemMap));
            if (tasksToUpdate.size() > 0) {
                update tasksToUpdate;
            }

            calculateNearStore();
            updateKYCForClosedStores(newItems,oldItemMap);
        }
    }

    /**
     * Update account source field
     * @param {Account} Account to update
     *
     */
    private void checkModificationUserAndUpdate(Account account) {
        // Update in RCU
        if (UserInfo.getProfileId() != CEL_Constants.apiIntegrationUserProfileId) {
            account.AccountSource = CEL_Constants.accountModificationFrom.get('RCU');
        }
    }

    /**
     * Update cel_segmentation__c field with the value of the account.segmentation
     * @param {Account , String} account to update , value of the segment
     *
     */
    private void updateSegmentLabel(Account account, String value) {
        //get the account segmentation label and set the field cel_segment_value_label__c

        if (String.isNotBlank(value)) {
            Schema.SobjectField segmentationField = CEL_Utils.getFieldSchemaObject('Account', 'cel_segmentation__c');
            String segmentLabel = CEL_Utils.getStdPicklistLabelFromValue(segmentationField, value);
            account.cel_segment_value_label__c = segmentLabel;
        }
    }

    /**
     * updateStoreArea Update store area with the transcodification
     * @param  {Account}    account
     * @param  {Map<Id, cel_transcodification__c>}  mapTranscoAreaById
     * @param  {Map<String, ID>} mapTranscoAreaByCode
     */
    private void updateStoreArea(Account account, Map<String, ID> mapTranscoAreaByCode) {
        if (account.cel_addr_1_region__c != null) {
            account.cel_store_area__c = mapTranscoAreaByCode.containsKey(account.cel_addr_1_region__c)
                ? mapTranscoAreaByCode.get(account.cel_addr_1_region__c)
                : mapTranscoAreaByCode.get('EMEA');
        }
    }

    /**
     * getStoreLabelByCode Fill the first purchase store name
     * @param  {Account} account
     * @param  {Map<String, String>} mapStoreLabelByCode
     */
    private void getStoreLabelByCode(Account account, Map<String, account> mapStoreLabelByCode) {
        account.cel_first_purchase_store_name__c = mapStoreLabelByCode.containsKey(account.cel_first_purchase_store__c)
            ? mapStoreLabelByCode.get(account.cel_first_purchase_store__c).name
            : '';
        if (account.cel_customer_main_store__c != null && mapStoreLabelByCode.containsKey(account.cel_customer_main_store__c)) {
            account.cel_main_store__c = mapStoreLabelByCode.get(account.cel_customer_main_store__c).id;
        }
    }

    /**
     * Update account salutation label field
     * @param {Account} Account to update
     *
     */
    private void updateSalutationLabel(Account account, String value) {
        //get the account salutation and set the field salutation label
        if (String.isNotBlank(account.Salutation)) {
            Schema.SobjectField salutaionField = CEL_Utils.getFieldSchemaObject('Account', 'Salutation');
            String titleLabel = CEL_Utils.getStdPicklistLabelFromValue(salutaionField, value);
            account.cel_salutation_label__c = titleLabel;
        } else {
            account.cel_salutation_label__c = null;
        }
    }

    private void UpdateCurrency(account acc) {
        if (acc.CurrencyIsoCode != 'EUR') {
            acc.CurrencyIsoCode = 'EUR';
        }
    }

    //Update Task Update Owner
    private List<Task> UpdateTask(List<Account> accounts, Map<id, account> oldItemMap) {
        List<Task> tasktoUpdate = new List<Task>();
        for (Account acc : accounts) {
            if (oldItemMap.get(acc.id).ownerid != acc.OwnerId) {
                if (acc.tasks.size() > 0) {
                    for (Task t : acc.tasks) {
                        if (!t.cel_CAM__c && t.cel_Customer_Task_Type__c != null && !t.cel_Customer_Task_Type__c.startsWith('VOC-GG')) {
                            t.ownerid = acc.OwnerId;
                            if (Cel_Task_Bundle.taskTypes.get(t.cel_Customer_Task_Type__c) != null) {
                                if (
                                    !String.isEmpty(acc.owner.cel_Retail_User_Spoken_Language__c) &&
                                    Cel_Task_Bundle.taskTypes.get(t.cel_Customer_Task_Type__c).get(acc.owner.cel_Retail_User_Spoken_Language__c) !=
                                    null
                                ) {
                                    CEL_Task_Helper.translateTask(
                                        t,
                                        acc.owner.cel_Retail_User_Spoken_Language__c,
                                        t.cel_Customer_Task_Type__c,
                                        acc.owner.profileId
                                    );
                                } else if (Cel_Task_Bundle.taskTypes.get(t.cel_Customer_Task_Type__c).get('ENG') != null) {
                                    CEL_Task_Helper.translateTask(t, 'ENG', t.cel_Customer_Task_Type__c, acc.owner.profileId);
                                }
                            }

                            tasktoUpdate.add(t);
                        } else if (t.cel_CAM__c && t.cel_CAM_ID__c != null) {
                            t.Status = 'Closed';
                            t.cel_Activity_Status__c = 'NOTD';
                            t.cel_Activity_Closure_Reason__c = 'CAMRE';
                            tasktoUpdate.add(t);
                        }
                    }
                }
            }
        }
        return tasktoUpdate;
    }

    //Update Task Update Main SA
    private List<Task> UpdateTaskMainSA(List<Account> accounts, Map<id, account> oldItemMap, Map<String, Task> tasks) {
        List<Task> tasktoUpdate = new List<Task>();
        for (Account acc : accounts) {
            if (oldItemMap.get(acc.id).cel_main_sa__c != acc.cel_main_sa__c && tasks.get(acc.id) != null) {
                Task aTask = tasks.get(acc.id);
                aTask.cel_Activity_Status__c = 'DONE';
                tasktoUpdate.add(aTask);
            }
        }
        return tasktoUpdate;
    }

    public static void globalPercentCalculate(Account anAccount) {
        Integer totalFields = 0;
        if (!String.isEmpty(anAccount.Salutation) && !String.isEmpty(anAccount.FirstName) && !String.isEmpty(anAccount.LastName)) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_nationality__c) && anAccount.cel_nationality__c != '999' && !String.isEmpty(anAccount.cel_passeport_number__c)) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_addr_1_country__c) && anAccount.cel_addr_1_country__c != '999') {
            totalFields++;
        }
        if (anAccount.PersonMobilePhone != null && anAccount.PersonDoNotCall) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_PersonEmail__c) && anAccount.cel_do_not_email__c) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_kakao_id__c) || !String.isEmpty(anAccount.cel_wechat_id__c)) {
            totalFields++;
        }
        if (anAccount.cel_birthdate_day__c != null && 
            anAccount.cel_birthdate_day__c != 0 &&
            anAccount.cel_birthdate_month__c != null &&
            anAccount.cel_birthdate_month__c != 0) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_addr_1_line_1__c) && 
            !String.isEmpty(anAccount.cel_addr_1_zipcode__c) &&
            !String.isEmpty(anAccount.cel_addr_1_city__c)) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_leisure__c)) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_celine_interests__c)) {
            totalFields++;
        }
        if (!String.isEmpty(anAccount.cel_professional_activity__c)) {
            totalFields++;
        }
        if (anAccount.cel_cross_group_consent__c) {
            totalFields++;
        }
        anAccount.cel_Global_Note_Percent__c = (totalFields / 12.0) * 100.0;
    }

    // Update Person Email
    public static void UpdatePersonAccount(Account aAccount) {
        ClearCustomerEmail(aAccount);
        if (
            aAccount.cel_PersonEmail__c != null &&
            CEL_Utils.isValidEmail(aAccount.cel_PersonEmail__c) &&
            aAccount.cel_email_validity__c &&
            aAccount.cel_do_not_email__c
        ) {
            aAccount.PersonEmail = aAccount.cel_PersonEmail__c;
        } else if (
            aAccount.cel_email_2__c != null &&
            CEL_Utils.isValidEmail(aAccount.cel_email_2__c) &&
            aAccount.cel_second_email_validity__c &&
            aAccount.cel_second_email_optin__c
        ) {
            aAccount.PersonEmail = aAccount.cel_email_2__c;
        } else {
            aAccount.PersonEmail = null;
        }
    }

    private void CalculChecksumCompleted(account acc) {
        boolean add;
        String customerChecksumCompleted;
        Set<String> NameSet = new Set<String>();
        Set<String> emailSet = new Set<String>();
        Set<String> phoneSet = new Set<String>();
        Set<String> adresseSet = new Set<String>();
        List<String> lineParts = new List<String>();
        String Name;
        String NameIneter;
        String Adresse_1;
        String Adresse_2;
        String Adresse_3;
        String Adresse_4;
        String globalName;
        String globalPhone;
        String globalEmail;
        String globalAdresse;
        String ValidAdresse;
        String Wechatid;
        String LineId;
        String Passeport;
        String kakaoId;

        Name = (acc.FirstName != null ? acc.FirstName : '') + (acc.LastName != null ? acc.LastName : '');
        NameIneter = (acc.cel_FirstName_2__c != null ? acc.cel_FirstName_2__c : '') + (acc.cel_lastname_2__c != null ? acc.cel_lastname_2__c : '');

        add = Name != null && Name.length() > 0 ? NameSet.add(Name.deleteWhitespace()) : false;
        add = NameIneter != null && NameIneter.length() > 0 ? NameSet.add(NameIneter.deleteWhitespace()) : false;

        GlobalName = NameSet.size() > 0 ? 'N[' + String.join(new List<String>(NameSet), '') + ']' : '';

        add = acc.PersonHomePhone != null ? phoneSet.add(acc.PersonHomePhone.deleteWhitespace()) : false;
        add = acc.PersonMobilePhone != null ? phoneSet.add(acc.PersonMobilePhone.deleteWhitespace()) : false;
        add = acc.PersonOtherPhone != null ? phoneSet.add(acc.PersonOtherPhone.deleteWhitespace()) : false;

        GlobalPhone = phoneSet.size() > 0 ? 'T[' + String.join(new List<String>(PhoneSet), ' | ') + ']' : '';

        add = acc.cel_PersonEmail__c != null ? emailSet.add(acc.cel_PersonEmail__c) : false;
        add = acc.cel_email_2__c != null ? emailSet.add(acc.cel_email_2__c) : false;

        GlobalEmail = emailSet.size() > 0 ? 'M[' + String.join(new List<String>(emailSet), ' | ') + ']' : '';

        Adresse_1 =
            (acc.cel_addr_1_line_1__c != null ? acc.cel_addr_1_line_1__c : '') +
            (acc.cel_addr_1_line_2__c != null ? acc.cel_addr_1_line_2__c : '') +
            (acc.cel_addr_1_line_3__c != null ? acc.cel_addr_1_line_3__c : '') +
            (acc.cel_addr_1_zipcode__c != null ? acc.cel_addr_1_zipcode__c : '') +
            (acc.cel_addr_1_city__c != null ? acc.cel_addr_1_city__c : '') +
            (acc.cel_addr_1_country__c != null ? acc.cel_addr_1_country__c : '');

        Adresse_2 =
            (acc.cel_addr_2_line_1__c != null ? acc.cel_addr_2_line_1__c : '') +
            (acc.cel_addr_2_line_2__c != null ? acc.cel_addr_2_line_2__c : '') +
            (acc.cel_addr_2_line_3__c != null ? acc.cel_addr_2_line_3__c : '') +
            (acc.cel_addr_2_zipcode__c != null ? acc.cel_addr_2_zipcode__c : '') +
            (acc.cel_addr_2_city__c != null ? acc.cel_addr_2_city__c : '') +
            (acc.cel_addr_2_country__c != null ? acc.cel_addr_2_country__c : '');

        Adresse_3 =
            (acc.cel_addr_3_line_1__c != null ? acc.cel_addr_3_line_1__c : '') +
            (acc.cel_addr_3_line_2__c != null ? acc.cel_addr_3_line_2__c : '') +
            (acc.cel_addr_3_line_3__c != null ? acc.cel_addr_3_line_3__c : '') +
            (acc.cel_addr_3_zipcode__c != null ? acc.cel_addr_3_zipcode__c : '') +
            (acc.cel_addr_3_city__c != null ? acc.cel_addr_3_city__c : '') +
            (acc.cel_addr_3_country__c != null ? acc.cel_addr_3_country__c : '');

        Adresse_4 =
            (acc.cel_addr_4_line_1__c != null ? acc.cel_addr_4_line_1__c : '') +
            (acc.cel_addr_4_line_2__c != null ? acc.cel_addr_4_line_2__c : '') +
            (acc.cel_addr_4_line_3__c != null ? acc.cel_addr_4_line_3__c : '') +
            (acc.cel_addr_4_zipcode__c != null ? acc.cel_addr_4_zipcode__c : '') +
            (acc.cel_addr_4_city__c != null ? acc.cel_addr_4_city__c : '') +
            (acc.cel_addr_4_country__c != null ? acc.cel_addr_4_country__c : '');

        add = Adresse_1 != null && Adresse_1.length() > 10 ? adresseSet.add(Adresse_1.deleteWhitespace()) : false;
        add = Adresse_2 != null && Adresse_2.length() > 10 ? adresseSet.add(Adresse_2.deleteWhitespace()) : false;
        add = Adresse_3 != null && Adresse_3.length() > 10 ? adresseSet.add(Adresse_3.deleteWhitespace()) : false;
        add = Adresse_4 != null && Adresse_4.length() > 10 ? adresseSet.add(Adresse_4.deleteWhitespace()) : false;

        GlobalAdresse = adresseSet.size() > 0 ? 'A[' + String.join(new List<String>(adresseSet), ' | ') + ']' : '';
        ValidAdresse = adresseSet.size() > 0 ? 'A[' + new List<string>(adresseSet)[0] + ']' : '';

        Wechatid = acc.cel_wechat_id__c != null ? 'W[' + acc.cel_wechat_id__c + ']' : '';

        if (acc.cel_Line_id__c != null)
            lineParts.add(acc.cel_Line_id__c);
        if (acc.cel_line_id_tha__c != null)
            lineParts.add(acc.cel_line_id_tha__c);
        if (acc.cel_line_id_twn__c != null)
            lineParts.add(acc.cel_line_id_twn__c);

        if (!lineParts.isEmpty()) {
            LineId = 'L[' + String.join(lineParts, ' ') + ']';
        }

        passeport = acc.cel_passeport_number__c != null ? 'P[' + acc.cel_passeport_number__c + ']' : '';
        kakaoId = acc.cel_kakao_id__c != null ? 'K[' + acc.cel_kakao_id__c + ']' : '';
        acc.cel_global_client_checksum__c =
            GlobalName.toUpperCase() +
            ' ' +
            GlobalEmail.toUpperCase() +
            ' ' +
            GlobalPhone.toUpperCase() +
            ' ' +
            GlobalAdresse.toUpperCase() +
            ' ' +
            WechatId +
            ' ' +
            LineId +
            ' ' +
            passeport+
            ' ' +
            kakaoId;
        acc.cel_global_client_merge_checksum__c =
            GlobalEmail.toUpperCase() +
            ' ' +
            GlobalPhone.toUpperCase() +
            ' ' +
            ValidAdresse.toUpperCase() +
            ' ' +
            WechatId +
            ' ' +
            LineId +
            ' ' +
            passeport+
            ' ' +
            kakaoId;
    }

    private void launchMerge(Account a, List<Account> newItems) {
        String SearshStringFinal;
        String SearshString =
            '(' +
            (a.FirstName != null ? a.FirstName : '') +
            ' ' +
            (a.LastName != null ? a.Lastname : '') +
            ' ' +
            (a.cel_FirstName_2__c != null ? ' OR ' + a.cel_FirstName_2__c : '') +
            '  ' +
            +(a.cel_FirstName_2__c != null && a.cel_LastName_2__c != null ? a.cel_LastName_2__c : '') +
            ')' +
            ' AND ' +
            '(' +
            (a.cel_PersonEmail__c != null ? ' OR ' + a.cel_PersonEmail__c : '') +
            (a.cel_email_2__c != null ? ' OR ' + a.cel_email_2__c : '') +
            (a.PersonHomePhone != null ? ' OR ' + a.PersonHomePhone.deleteWhitespace() : '') +
            (a.PersonMobilePhone != null ? ' OR ' + a.PersonMobilePhone.deleteWhitespace() : '') +
            (a.PersonOtherPhone != null ? ' OR ' + a.PersonOtherPhone.deleteWhitespace() : '') +
            +(a.cel_line_id__c != null ? ' OR ' + a.cel_line_id__c : '') +
            +(a.cel_line_id_tha__c != null ? ' OR ' + a.cel_line_id_tha__c : '') +
            +(a.cel_line_id_twn__c != null ? ' OR ' + a.cel_line_id_twn__c : '') +
            (a.cel_passeport_number__c != null ? ' OR ' + a.cel_passeport_number__c : '') +
            (a.cel_kakao_id__c != null ? ' OR ' + a.cel_kakao_id__c : '') +
            ')';

        if (SearshString.contains('( OR')) {
            SearshStringFinal = SearshString.replace('( OR', '(');
        } else {
            SearshStringFinal = SearshString;
        }

        // Escape special characters
        SearshStringFinal = String.escapeSingleQuotes(SearshStringFinal);
        SearshStringFinal = SearshStringFinal.replace('-', ' ');
        SearshStringFinal = SearshStringFinal.replace('_', ' ');

        // Escape firstname and lastname
        String firstName = a.FirstName != null ? String.escapeSingleQuotes(a.FirstName) : a.FirstName;
        String lastName = a.LastName != null ? String.escapeSingleQuotes(a.LastName) : a.LastName;

        // Escape firstname local and lastname local
        String firstName2 = a.cel_FirstName_2__c != null ? String.escapeSingleQuotes(a.cel_FirstName_2__c) : a.cel_FirstName_2__c;
        String lastName2 = a.cel_LastName_2__c != null ? String.escapeSingleQuotes(a.cel_LastName_2__c) : a.cel_LastName_2__c;
        String recordtypeMaster = 'master';

        // SOSL exception on unknown
        // Do not do sosl on unknown
        if (!SearshStringFinal.toUpperCase().contains('UNKNOWN')) {
            String searchquery =
                'FIND \'' +
                SearshStringFinal +
                ' \' IN ALL FIELDS RETURNING Account(id, Name, cel_FirstName_2__c,cel_LastName_2__c,FirstName,LastName, cel_customer_creation_checksum__c,cel_PersonEmail__c,cel_email_2__c,cel_email_validity__c,cel_second_email_validity__c,' +
                'cel_ext_account_id__c, cel_total_sales_12_months__c, cel_nb_transactions_12_months__c, createddate, PersonHomePhone, PersonMobilePhone, cel_wechat_id__c, cel_passeport_number__c, cel_line_id__c, PersonOtherPhone, cel_kakao_id__c,cel_line_id_tha__c,cel_line_id_twn__c ' +
                'WHERE ((Firstname = \'' +
                firstName +
                '\' AND LastName = \'' +
                lastName +
                '\') or (FirstName = \'' +
                lastName +
                '\' and LastName = \'' +
                firstName +
                '\') or (cel_FirstName_2__c = \'' +
                firstName2 +
                '\' AND cel_LastName_2__c = \'' +
                lastName2 +
                '\') or (cel_FirstName_2__c = \'' +
                lastName2 +
                '\' AND cel_LastName_2__c = \'' +
                firstName2 +
                '\')))';
            List<List<SObject>> searchList = new List<List<SObject>>();
            CompareMasterSlaveAccounts[] AccList = new List<CompareMasterSlaveAccounts>();
            if (SearshString.length() > 2) {
                searchList = search.query(searchquery);
                List<Account> accountsToMerge = searchList.get(0);
                AccountsToMerge.Add(newItems.get(0));
                List<Account> premiums = new List<Account>();
                String nameRequest = '';
                String interNameRequest = '';
                String passportRequest = '';
                String personHomePhoneRequest = '';
                String personMobilePhoneRequest = '';
                String personOtherPhoneRequest = '';
                // String weChatRequest = '';
                String emailRequest = '';
                String lineIdRequest = '';
                String kakaoIdRequest = '';
                String personEmail = a.cel_PersonEmail__c;
                String email2 = a.cel_email_2__c;
                String lineId = a.cel_line_id__c;
                String lineIdTh = a.cel_line_id_tha__c;
                String lineIdTai = a.cel_line_id_twn__c;
                String kakaoId = a.cel_kakao_id__c;
                String passportNumber = a.cel_passeport_number__c;
                String homePhone = a.PersonHomePhone;
                String mobilePhone = a.PersonMobilePhone;
                String otherPhone = a.PersonOtherPhone;
                List<String> conditions = new List<String>();

                // query exact match names
                if (a.FirstName != null && a.LastName != null && a.cel_firstname_2__c != null && a.cel_lastname_2__c != null) {
                    nameRequest = ' and ((FirstName = :firstName and LastName = :lastName) or (FirstName = :lastName and LastName = :firstName) or (cel_FirstName_2__c = :firstName2 and cel_LastName_2__c = :lastName2) or(cel_FirstName_2__c = :lastName2 and cel_LastName_2__c = :firstName2)) ';
                } else if (a.FirstName != null && a.LastName != null && a.cel_firstname_2__c == null && a.cel_lastname_2__c == null) {
                    nameRequest = ' and ((FirstName = :firstName and LastName = :lastName)) ';
                }

                // query exact match email/email 2 and cross email
                if (a.cel_PersonEmail__c != null && a.cel_email_2__c != null) {
                    emailRequest = ' and ((cel_PersonEmail__c = :personEmail and cel_email_2__c = :email2) or (cel_PersonEmail__c = :email2 and cel_email_2__c = :personEmail)';
                } else if (a.cel_PersonEmail__c == null && a.cel_email_2__c != null) {
                    emailRequest = ' and ((cel_email_2__c = :email2) or (cel_PersonEmail__c = :email2)';
                } else if (a.cel_PersonEmail__c != null && a.cel_email_2__c == null) {
                    emailRequest = ' and ((cel_PersonEmail__c = :personEmail) or (cel_email_2__c = :personEmail)';
                }

                if (a.cel_line_id__c != null) {
                    conditions.add('cel_line_id__c = :lineId');
                }
                if (a.cel_line_id_tha__c != null) {
                    conditions.add('cel_line_id_tha__c = :lineIdTh');
                }
                if (a.cel_line_id_twn__c != null) {
                    conditions.add('cel_line_id_twn__c = :lineIdTai');
                }

                if (!conditions.isEmpty()) {
                    String joinedCondition = String.join(conditions, ' or ');
                    if (!String.isEmpty(emailRequest)) {
                        lineIdRequest = 'or (' + joinedCondition + ')';
                    } else {
                        lineIdRequest = 'and ((' + joinedCondition + ')';
                    }
                }

                // query exact match passport number
                if (a.cel_passeport_number__c != null && (!String.isEmpty(emailRequest) || !String.isEmpty(lineIdRequest))) {
                    passportRequest = 'or (cel_passeport_number__c = :passportNumber)';
                } else if (a.cel_passeport_number__c != null && String.isEmpty(emailRequest) && String.isEmpty(lineIdRequest)) {
                    passportRequest = ' and ((cel_passeport_number__c = :passportNumber)';
                }

                // query exact match kakao Id
                if (a.cel_kakao_id__c != null && (!String.isEmpty(emailRequest) || !String.isEmpty(lineIdRequest) || !String.isEmpty(passportRequest))) {
                    kakaoIdRequest = 'or (cel_kakao_id__c = :kakaoId)';
                } else if (a.cel_kakao_id__c != null && String.isEmpty(emailRequest) && String.isEmpty(lineIdRequest) && String.isEmpty(passportRequest)) {
                    kakaoIdRequest = ' and ((cel_kakao_id__c = :kakaoId)';
                }

                // query exact match home phone and cross phone
                if (
                    a.PersonHomePhone != null && (!String.isEmpty(emailRequest) || !String.isEmpty(lineIdRequest) || !String.isEmpty(passportRequest) || !String.isEmpty(kakaoIdRequest))
                ) {
                    personHomePhoneRequest = 'or (PersonHomePhone = :homePhone or PersonMobilePhone = :homePhone or PersonOtherPhone = :homePhone) ';
                } else if (
                    a.PersonHomePhone != null &&
                    String.isEmpty(emailRequest) &&
                    String.isEmpty(lineIdRequest) &&
                    String.isEmpty(passportRequest) &&
                    String.isEmpty(kakaoIdRequest)
                ) {
                    personHomePhoneRequest = ' and ((PersonHomePhone = :homePhone or PersonMobilePhone = :homePhone or PersonOtherPhone = :homePhone) ';
                }

                // query exact match mobile phone and cross phone
                if (
                    a.PersonMobilePhone != null &&
                    (!String.isEmpty(emailRequest) ||
                    !String.isEmpty(lineIdRequest) ||
                    !String.isEmpty(passportRequest) ||
                    !String.isEmpty(kakaoIdRequest) ||
                    !String.isEmpty(personHomePhoneRequest))
                ) {
                    personMobilePhoneRequest = 'or (PersonMobilePhone = :mobilePhone or PersonOtherPhone = :mobilePhone or PersonHomePhone = :mobilePhone) ';
                } else if (
                    a.PersonMobilePhone != null &&
                    String.isEmpty(emailRequest) &&
                    String.isEmpty(lineIdRequest) &&
                    String.isEmpty(passportRequest) &&
                    String.isEmpty(kakaoIdRequest) &&
                    String.isEmpty(personHomePhoneRequest)
                ) {
                    personMobilePhoneRequest = ' and ((PersonMobilePhone = :mobilePhone or PersonOtherPhone = :mobilePhone or PersonHomePhone = :mobilePhone) ';
                }

                // query exact match other phone and cross phone
                if (
                    a.PersonOtherPhone != null &&
                    (!String.isEmpty(emailRequest) ||
                    !String.isEmpty(lineIdRequest) ||
                    !String.isEmpty(passportRequest) ||
                    !String.isEmpty(kakaoIdRequest) ||
                    !String.isEmpty(personHomePhoneRequest) ||
                    !String.isEmpty(personMobilePhoneRequest))
                ) {
                    personOtherPhoneRequest = ' or (PersonOtherPhone = :otherPhone or PersonHomePhone = :otherPhone or PersonMobilePhone = :otherPhone) ';
                } else if (
                    a.PersonOtherPhone != null &&
                    String.isEmpty(emailRequest) &&
                    String.isEmpty(lineIdRequest) &&
                    String.isEmpty(passportRequest) &&
                    String.isEmpty(kakaoIdRequest) &&
                    String.isEmpty(personHomePhoneRequest) &&
                    String.isEmpty(personMobilePhoneRequest)
                ) {
                    personOtherPhoneRequest = ' and ((PersonOtherPhone = :otherPhone or PersonHomePhone = :otherPhone or PersonMobilePhone = :otherPhone) ';
                }

                String accountToProceedQuery =
                    'Select id, FirstName, cel_is_eco_guest__c, cel_second_email_optin__c,PersonHomePhone,cel_customer_union_ID__c,cel_kr_connecting_information__c,cel_optin_kakao_alimtalk__c,cel_optin_kakao_friendtalk__c,PersonMobilePhone,PersonOtherPhone,cel_segmentation__c, LastName,cel_lastname_2__c,cel_firstname_2__c, cel_optin_sms__c,cel_food_beverage_preferences__c,cel_Gender__c, cel_second_email_validity__c, ' +
                    'cel_customer_store_code_creation__c,cel_SA_code_creator__c,cel_line_id__c, cel_kakao_id__c, cel_wechat_id__c, cel_id_check__c,cel_leisure__c,cel_MTO__c,cel_nationality__c,cel_other_phone__c,cel_personal_assistant__c, cel_passeport_number__c,cel_personal_shopper_1__c,cel_personal_shopper_3__c,cel_preferred_appointment_time__c,cel_preferred_brands__c,cel_Preferred_Channel1__c, ' +
                    'cel_addr_1_country__c,cel_addr_1_city__c,cel_addr_1_zipcode__c,cel_addr_1_validity__c,cel_addr_1_region__c,cel_addr_1_line_4__c,cel_addr_1_line_3__c,cel_addr_1_line_2__c,cel_addr_1_line_1__c,cel_Preferred_Channel2__c,cel_preferred_contact_method__c,cel_professional_activity__c,cel_Retail_Notes__c,cel_rtw_bottom__c, ' +
                    'cel_addr_2_zipcode__c,cel_addr_2_region__c,cel_addr_2_line_3__c,cel_addr_2_line_2__c,cel_addr_2_line_1__c,cel_addr_2_country__c,cel_addr_2_city__c,cel_rtw_bottom_denim__c,cel_rtw_shirt_men__c,cel_rtw_top__c,cel_shoes_size__c,cel_style__c,cel_top_shirt_size__c,cel_trousers_skirt_size__c,' +
                    'cel_addr_3_country__c,cel_addr_3_city__c,cel_addr_3_zipcode__c,cel_addr_3_region__c,cel_addr_3_line_3__c,cel_addr_3_line_2__c,cel_addr_3_line_1__c,cel_potential_master__c,cel_potential_related_master__c,cel_written_language__c,cel_age_range__c,cel_celine_wearing_style__c,cel_Client_Is_Company__c,cel_Client_Signature__c,' +
                    'cel_addr_4_country__c,cel_addr_4_city__c,cel_addr_4_zipcode__c,cel_addr_4_region__c,cel_addr_4_line_3__c,cel_addr_4_line_2__c,cel_addr_4_line_1__c,cel_colourtone__c,cel_comment_pref__c,cel_creation_date__c,cel_comment_size_style__c,cel_communication_language__c,cel_company_name__c,cel_discount_comment__c, cel_Discount_Country__c,cel_discount_rate__c,cel_discount_reason__c,cel_distant_sales__c,cel_dress_jacketcoat_size__c,cel_optin_postal_mail__c ,' +
                    'cel_customer_address_4__c,cel_customer_address_3__c,cel_customer_address_2__c,cel_customer_address_1__c, cel_do_not_email__c ,cel_salutation_label__c,PersonDoNotCall,Salutation, cel_nb_transactions_12_months__c,cel_origine__c, createddate, cel_personemail__c,cel_email_2__c,' +
                    'cel_total_sales_12_months__c ,cel_desactivation_date__c,cel_active_customer__c,PersonContactId,cel_customer_date_of_merge__c,cel_FLEN__c,cel_FLEN_Active__c,cel_passeport_expiry_date__c,cel_ext_account_id__c,cel_merged_slaves_CEGID__c,cel_merged_slaves_salesforce__c,cel_birthdate_day__c , cel_birthdate_month__c , cel_birthdate_year__c ,' +
                    'cel_email_validity__c, cel_homephone_validity__c,cel_mobile_validity__c,cel_otherphone_validity__c,cel_master_account_id__c,cel_homephone_mailable__c,cel_mobile_mailable__c,cel_otherphone_mailable__c, cel_know_your_client_SA_ID__c,cel_line_id_tha__c,cel_line_channel_id_tha__c,cel_line_follower_tha__c,cel_line_id_twn__c,cel_line_channel_id_twn__c,cel_line_follower_twn__c, cel_know_your_client__c, cel_line_channel_id__c, cel_line_retail_id__c, cel_kakao_retail_id__c, cel_top_knitwear__c , cel_belts_size__c , cel_shoes__c, cel_legal_terms_consent__c, cel_mandatory_data_consent__c, cel_optional_data_consent__c, cel_third_party_data_consent__c, cel_overseas_transfer_consent__c ,   ' +
                    '(select id, whatid, Cel_do_not_display__c, cel_Customer_Task_Type__c from Tasks) from Account where ' +
                    'id In : AccountsToMerge and recordtype.name = :recordtypeMaster and (not cel_customer_store_code_creation__c like \'CN%\') and cel_origine__c != \'24S\' ';

                // adding match queries
                accountToProceedQuery = !String.isEmpty(nameRequest) ? accountToProceedQuery + nameRequest : accountToProceedQuery;
                accountToProceedQuery = !String.isEmpty(emailRequest) ? accountToProceedQuery + emailRequest : accountToProceedQuery;
                accountToProceedQuery = !String.isEmpty(lineIdRequest) ? accountToProceedQuery + lineIdRequest : accountToProceedQuery;
                accountToProceedQuery = !String.isEmpty(passportRequest) ? accountToProceedQuery + passportRequest : accountToProceedQuery;
                accountToProceedQuery = !String.isEmpty(kakaoIdRequest) ? accountToProceedQuery + kakaoIdRequest : accountToProceedQuery;
                accountToProceedQuery = !String.isEmpty(personHomePhoneRequest)
                    ? accountToProceedQuery + personHomePhoneRequest
                    : accountToProceedQuery;
                accountToProceedQuery = !String.isEmpty(personMobilePhoneRequest)
                    ? accountToProceedQuery + personMobilePhoneRequest
                    : accountToProceedQuery;
                accountToProceedQuery = !String.isEmpty(personOtherPhoneRequest)
                    ? accountToProceedQuery + personOtherPhoneRequest
                    : accountToProceedQuery;
                if (
                    !String.isEmpty(emailRequest) ||
                    !String.isEmpty(lineIdRequest) ||
                    !String.isEmpty(passportRequest) ||
                    !String.isEmpty(kakaoIdRequest) ||
                    !String.isEmpty(personHomePhoneRequest) ||
                    !String.isEmpty(personMobilePhoneRequest) ||
                    !String.isEmpty(personOtherPhoneRequest) /*|| String.isEmpty(weChatRequest)*/
                ) {
                    accountToProceedQuery = accountToProceedQuery + ')';
                }
                List<Account> AccountsToProcced = Database.query(accountToProceedQuery);
                for (Account acc : AccountsToProcced) {
                    if (acc.cel_segmentation__c != 'ELITE' && acc.cel_segmentation__c != 'VVIC') {
                        if (acc.cel_ext_account_id__c == null) {
                            acc.cel_ext_account_id__c = '';
                        }
                        if (acc.cel_total_sales_12_months__c == null) {
                            acc.cel_total_sales_12_months__c = 0;
                        }
                        if (acc.cel_nb_transactions_12_months__c == null) {
                            acc.cel_nb_transactions_12_months__c = 0;
                        }
                        AccList.add(new CompareMasterSlaveAccounts(acc));
                    } else {
                        premiums.add(acc);
                    }
                }

                AccList.sort();

                if (premiums != null && premiums.size() > 0) {
                    for (Account premium : premiums) {
                        AccList.add(new CompareMasterSlaveAccounts(premium));
                    }
                }

                if (AccountsToProcced.size() > 1) {
                    MergeMasterSlaves mergeMasterSlave = new MergeMasterSlaves();
                    ObjectUtilDuplicated.runUpdateOnce = true;
                    mergeMasterSlave.MergeMasterSlavesFieldsAndLookup(AccList);
                }
            }
        }
    }
    /**
     * getStoreFieldFromUser : get store fields from user
     * @param {Account} aAccount
     * @param {MAP<String,User>}} mapuser
     */
    private void getStoreFieldFromUser(Account aAccount, MAP<String, User> mapuser) {
        if (
            aAccount.cel_store_manager_fullname__c != null &&
            oldItemMap.get(aAccount.Id).cel_store_manager_fullname__c != aAccount.cel_store_manager_fullname__c
        ) {
            String fullName = aAccount.cel_store_manager_fullname__c.trim().toLowerCase();
            if (mapuser.containsKey(fullName)) {
                aAccount.cel_store_manager_firstname__c = mapuser.get(fullName).FirstName;
                aAccount.cel_store_manager_lastname__c = mapuser.get(fullName).LastName;
                aAccount.cel_store_manager_email__c = mapuser.get(fullName).FederationIdentifier;
            } else {
                aAccount.addError('No User Found for fullName:' + aAccount.cel_store_manager_fullname__c + ', Account ID: ' + aAccount.Id);
            }
        }
    }

    public static void checkSensitiveFields(Map<id, account> oldItemMap, List<Account> newItems) {
        List<String> fieldList = new List<String>{ 'cel_ext_account_id__c' };
        for (Account updatedAccount : newItems) {
            for (String field : fieldList) {
                if (
                    !FeatureManagement.checkPermission('CEL_Edit_Sensitive_Fields') &&
                    oldItemMap.get(updatedAccount.id).get(field) != updatedAccount.get(field) &&
                    oldItemMap.get(updatedAccount.id).get(field) != null
                ) {
                    updatedAccount.addError(
                        'You cannot edit this field: ' +
                            field +
                            ' From [OLD]=' +
                            oldItemMap.get(updatedAccount.id).get(field) +
                            ' To [NEW]=' +
                            updatedAccount.get(field) +
                            ', Please reach out to your Salesforce Admin'
                    );
                }
            }
        }
    }

    public void calculateNearStore() {
        Set<Id> clientsToProceed = new Set<Id>();
        if (FeatureManagement.checkPermission('CalculateNearStoreByPass')) {
            return;
        }
        for (Account account : newItems) {
            Account oldAccount = oldItemMap != null ? oldItemMap.get(account.Id) : null;
            String oldAccountAdress = oldAccount != null ? CEL_NearStore_Helper.convertAddress(oldAccount, '1') : '';
            String newAccountAdress = CEL_NearStore_Helper.convertAddress(account, '1');
            if (
                account.cel_geo_addr_validity__c == true &&
                account.RecordTypeId != storeRtID &&
                (oldAccount == null ||
                oldAccountAdress != newAccountAdress)
            ) {
                clientsToProceed.add(account.Id);
            }
        }
        if (!clientsToProceed.isEmpty() && System.IsBatch() == false && System.isFuture() == false) {
            List<Set<Id>> chunks = split(clientsToProceed);
            for (Set<Id> chunk : chunks) {
                CEL_GeoCode_Utils.geocode_nearstore(chunk);
            }
        }
    }

    public static List<Set<Id>> split(Set<Id> clientsToProceed) {
        List<Set<Id>> chunks = new List<Set<Id>>();
        Set<Id> chunk = new Set<Id>();
        for (Id clientId : clientsToProceed) {
            if (chunk.size() == 100) {
                chunks.add(chunk);
                chunk = new Set<Id>();
            }
            chunk.add(clientId);
        }
        if (!chunk.isEmpty()) {
            chunks.add(chunk);
        }
        return chunks;
    }

    public static Map<Id, String> getCountryMainStore(Set<Id> ids) {
        Map<Id, String> mapCountries = new Map<Id, String>();
        for (Account anAccount : lsAccount) {
            if (ids.contains(anAccount.Id)) {
                mapCountries.put(anAccount.Id, anAccount.cel_addr_1_country__c);
            }
        }
        return mapCountries;
    }

    public static void setLocalCustomer(Account anAccount) {
      
        if (anAccount.cel_customer_local_type__c != null && anAccount.cel_customer_local_type__c.toLowerCase() == 'true') {
            anAccount.cel_local_customer__c = true;
        } else {
            anAccount.cel_local_customer__c = false;
        }
            
        
    }

    public static void clearCustomerEmail(Account anAccount) {
        if (!String.isEmpty(anAccount.cel_PersonEmail__c) && anAccount.cel_PersonEmail__c.equals(System.Label.cel_EmailAdress)) {
            anAccount.cel_PersonEmail__c = null;
        } else if (!String.isEmpty(anAccount.cel_email_2__c) && anAccount.cel_email_2__c.equals(System.Label.cel_EmailAdress)) {
            anAccount.cel_email_2__c = null;
        }
    }

    public static void setCcareEmailActive(Account anAccount) {
        if (activeChannels.contains(anAccount.cel_store_distribution_channel__c) && anAccount.cel_store_status__c == 'Open') {
            anAccount.cel_c_care_email_active__c = true;
        } else {
            anAccount.cel_c_care_email_active__c = false;
        }
    }

    public static boolean skipMergeForCNClients(Account anAccount) {
        if (anAccount.cel_customer_store_code_creation__c != null && anAccount.cel_customer_store_code_creation__c.startsWith('CN')) {
            return true;
        }
        return false;
    }

    private static void setLineFollowerJap(Account account) {
        if (!String.isEmpty(account.cel_line_id__c)) {
            account.cel_line_follower__c = true;
        }
    }
    private static void setLineFollowerTha(Account account) {
        if (!String.isEmpty(account.cel_line_id_tha__c)) {
            account.cel_line_follower_tha__c = true;
        }
    }
    private static void setLineFollowerTaiwan(Account account) {
        if (!String.isEmpty(account.cel_line_id_twn__c)) {
            account.cel_line_follower_twn__c = true;
        }
    }

    private static void updateKYCForClosedStores(List<Account> newItems, Map<id, account> oldItemMap) {
        List<Id> closedStoresIds = new List<Id>();
        for (Account aAccount : newItems) {
            if (
                aAccount.RecordTypeId == storeRtID &&
                aAccount.cel_store_status__c == 'Closed' &&
                oldItemMap.get(aAccount.Id).cel_store_status__c == 'Open'
            ) {
                closedStoresIds.add(aAccount.Id);
            }
        }
        if (closedStoresIds.size() > 0 && System.IsBatch() == false && System.isFuture() == false) {
            DataBase.executeBatch(new CEL_Batch_UpdateKYCForClosedStore(closedStoresIds));
        }
    }
}