public class CEL_CaseTriggerHandler extends TriggerHandler {
    private List<Case> newItems;
    private Map<Id, Case> oldItemMap;
    private List<Case> oldItems;
    private Map<Id, Case> itemMap;
    public CEL_CaseTriggerHandler() {
        this.newItems = (List<Case>) Trigger.new;
        this.oldItemMap = (Map<Id, Case>) Trigger.oldMap;
        this.oldItems = (List<Case>) Trigger.old;
        this.itemMap = (Map<Id, Case>) Trigger.newMap;
    }

    public override String getHandlerName() {
        return 'CEL_CaseTriggerHandler';
    }
    /**
     * Trigger handle on before insert
     */
    public override void beforeInsert() {
        attachRelatedSObjects(newItems);
    }
    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        CEL_ASQ_TaskMgr ASQManager = new CEL_ASQ_TaskMgr();
        List<Individual> individualToUpsert = createOrUpdateIndividual(newItems);
        if (!individualToUpsert.isEmpty()) {
            upsert individualToUpsert;
        }

        ASQManager.createTaskOnClaimCreation(newItems);

        //Send CCARE email depending on field : cel_ccare_pricing_proposal_P1_local__c
        //Vide/Null : TEMPLATE C
        //egal 0: TEMPLATE E
        // != 0: TEMPLATE A
        Map<Id, String> mapEmailTracks = new Map<Id, String>();
        Set<Id> accountsId = new Set<Id>();
        List<Case> cases = new List<Case>();
        for (Case aCase : newItems) {
            if (aCase.cel_ccare_pricing_proposal_P1_local__c == null) {
                mapEmailTracks.put(aCase.Id, 'C_TEMPLATE_ON_QUOTATION');
            } else if (aCase.cel_ccare_pricing_proposal_P1_local__c == 0) {
                mapEmailTracks.put(aCase.Id, 'E_TEMPLATE_COMPLIMENTARY');
            } else {
                mapEmailTracks.put(aCase.Id, 'A_TEMPLATE_ESTIMATED_PRICE');
            }
            accountsId.add(aCase.AccountId);
            if (aCase.cel_ccare_request_type__c == 'RIS' && String.isNotEmpty(aCase.cel_ccare_claim_product_SKU__c)) {
                mapEmailTracks.put(aCase.Id, 'G_TEMPLATE_REPAIR_IN_STORE');
                cases.add(aCase);
            }
        }
        CEL_AfterSaleEmailRequestHelper.createEmailTracking(mapEmailTracks);
        //update last interaction date
        if (accountsId.size() > 0) {
            updateLastOutreach_LastInteractionDate(accountsId, newItems);
        }
        if (cases.size() > 0) {
            CEL_TaskMgr.closeCase(cases);
        }
    }

    /**
     * Trigger handle on before update
     */
    public override void beforeUpdate() {
        attachRelatedSObjects(newItems);
    }

    /**
     * Trigger handle on after update
     */
    public override void afterUpdate() {
        if (CEL_ASQClaimAssessmentHandler.QuotationStatusFired && CEL_RCClaimAssessmentHandler.QuotationStatusFired) {
            List<Individual> individualToUpsert = createOrUpdateIndividual(newItems);
            if (!individualToUpsert.isEmpty()) {
                upsert individualToUpsert;
            }

            //ASQ Flow
            List<id> ccareIds = new List<id>();

            for (Case c : newItems) {
                if (c.recordtypeid.equals(CEL_Constants.caseCCareID)) {
                    ccareIds.add(c.id);
                }
            }

            if (ccareIds.size() > 0) {
                CEL_ASQ_TaskMgr ASQManager = new CEL_ASQ_TaskMgr();
                ASQManager.loadClaimComponentsObjects(ccareIds);
                List<Case> casesToProceed = [
                    SELECT
                        id,
                        Status,
                        ToLabel(cel_ccare_claim_status__c) state,
                        cel_ccare_client_name__c,
                        cel_ccare_client_SF_name__c,
                        cel_ccare_quotation_claim__c,
                        cel_repair_refused_by_client__c,
                        cel_ccare_itacom_id__c,
                        cel_ccare_owner_id_legacy__c,
                        cel_ccare_spare_part_destination__c,
                        cel_ccare_spare_part_origin__c,
                        cel_ccare_pricing_proposal_P1_local__c,
                        cel_ccare_ASQ_pricing_P2_local__c,
                        cel_ccare_pricing_proposal_P1__c,
                        Origin,
                        cel_ccare_refusal_reason__c,
                        Createdby.profile.name,
                        cel_ccare_claim_status__c,
                        cel_ccare_claim_source__c,
                        cel_ccare_claim_source__r.name,
                        cel_ccare_claim_source__r.cel_is_VOC_active__c,
                        cel_ccare_claim_source__r.cel_is_DUE_VOC_active__c,
                        cel_ccare_claim_source__r.cel_store_code_Y2__c,
                        cel_ccare_claim_source__r.cel_addr_1_country__c,
                        cel_ccare_claim_source__r.cel_c_care_email_active__c,
                        cel_ccare_claim_source__r.cel_store_distribution_channel__c,
                        cel_ccare_client_email__c,
                        Account.cel_customer_main_store__c,
                        AccountId,
                    	cel_ccare_update_date__c,
                        Account.PersonEmail,
                        Account.PersonContactId,
                        Account.cel_addr_1_country__c,
                        Account.cel_do_not_email__c,
                        Account.cel_FLEN_Active__c,
                        Account.cel_is_VOC_active__c,
                        cel_ccare_repair_center_location__c,
                        CreatedDate,
                        CaseNumber,
                        cel_product__r.cel_id_sku__c,
                        recordtypeid,
                        cel_product__c,
                        cel_product__r.cel_sub_activity_code__c,
                        cel_ccare_client_contacted_date__c,
                        cel_ccare_shipment_to_ASQ__c,
                        OwnerId,
                        cel_ccare_ASQ_pricing_P2__c,
                        cel_ccare_request_type__c,
                        cel_ccare_item_destination__c,
                        cel_ccare_final_destination__c,
                        cel_ccare_local_destruction__c,
                        cel_ccare_claim_source_name__c,
                        cel_ccare_claim_source_Type__c,
                        cel_ccare_received_date_by_client__c,
                        cel_ccare_pick_up_date_by_client__c,
                        cel_ccare_repair_decision__c,
                        cel_rc_location_sp_final_destination__c,
                        cel_ccare_sp_assessment_after_reception__c,
                        CreatedById,
                        Createdby.isactive,
                        Createdby.cel_C_CARE_role__c,
                        cel_ccare_second_ASQ_Passage__c,
                        cel_ccare_forced_closure_reason__c,
                        cel_sp_status__c,
                        cel_sp_decision__c,
                        cel_SP_physically_RC__c,
                        cel_ccare_quality_voucher_number__c,
                        cel_ccare_des_number__c,
                        cel_ccare_cegid_movement_date__c,
                        cel_client_service_offered__c,
                        cel_ccare_claim_product_SKU__c,
                    	cel_ccare_SP_shipment_date__c,
                    	cel_ccare_SP_received_date__c,
                    	cel_ccare_sp_shipment_date_to_store__c,
                    	cel_ccare_received_date_by_store__c,
                    	cel_ccare_shipment_date_to_RC__c,
                    	cel_ccare_received_date_by_RC__c,
                    	cel_ccare_CN_item_received_date__c,
                    	cel_ccare_repair_start_date__c,
                    	cel_ccare_final_store_assessment__c,
                        cel_ccare_repair_result_picklist__c,
                        (SELECT cel_repair_service_name__c from Store_Claim_Assessment__r), 
                        (SELECT cel_repair_service_name__c from ASQ_claim_assessment__r 
                        WHERE cel_desactivated__c = false ),
                    	(SELECT  CaseId, Field, OldValue from Histories
                         WHERE Field = 'cel_ccare_claim_status__c'),
                        (SELECT id, subject, cel_Activity_Status__c, cel_claim_status__c FROM tasks)
                    FROM case
                    WHERE id IN :ccareIds AND recordtypeid = :CEL_Constants.caseCCareID
                ];

                for (Case aCase : casesToProceed) {
                    if (ASQManager.forceCloseClaimAndTasks(aCase, oldItemMap, itemMap)) {
                        continue;
                    } else {
                        if (oldItemMap.get(aCase.id).ownerid == itemMap.get(aCase.id).ownerid) {
                            ASQManager.updateTaskToASQAssesment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseAfterASQAssesment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseTOASQAssesment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromCNTORecivedByASQ(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromRecivedByAsqToCNAssesment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromCNAssesment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromToBeRecycledToToBeIssued(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromToIssuedToClosed(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromSPTOSPUnderAnalyses(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromSPPendingAvailability(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromSPAssesmentToSPToBeShipped(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromToBeReceivedToToBeShippedToStore(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromToBeShippedStoreToReceivedStore(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseStoreAssement(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseContactClient(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseItemDelivery(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseUnderRepairTOshippedToRC(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseShippedToRCToReceivedByRC(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseToRCAssesment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseToRCFinalAssessment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseRCFinalAssessement(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromBeReceivedStoreToStoreAssesment(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseTOContactClient(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseFromItemToBeShippedStoreToBeReceivedByStore(aCase, oldItemMap, itemMap);
                            ASQManager.asqShipmentDecision(aCase, oldItemMap, itemMap);
                            ASQManager.updateCaseCGIDMouvementToBeIssuedToClaimClosed(aCase, oldItemMap, itemMap);
                        }
                        ASQManager.taskReassignation(aCase, oldItemMap, itemMap);
                        ASQManager.setClosingDate(aCase, oldItemMap, itemMap);
                    }
                }
                List<sObject> ObjectToUpdate = new List<sObject>();
                if (ASQManager.mapEmailTracks.size() > 0) {
                    CEL_AfterSaleEmailRequestHelper.createEmailTracking(ASQManager.mapEmailTracks);
                }

                if (ASQManager.tasksToUpdate.size() > 0) {
                    ObjectToUpdate.addall(ASQManager.tasksToUpdate);
                }
                if (ASQManager.tasksToInsert.size() > 0) {
                    insert ASQManager.tasksToInsert;
                }
                if (ASQManager.CaseToUpdate.size() > 0) {
                    ObjectToUpdate.addall(ASQManager.CaseToUpdate);
                }

                if (ASQManager.caseDueEmailTrack.size() > 0) {
                    CEL_DUE_Feedback_Helper.createAfterSaleEmailTracking(ASQManager.caseDueEmailTrack);
                }

                if (ObjectToUpdate.size() > 0) {
                    update ObjectToUpdate;
                }
                if (casesToProceed.size() > 0 ) {
                    TriggerHandler.bypass(getHandlerName());
                    resetClaimFields(casesToProceed) ;
                    update casesToProceed;
					TriggerHandler.clearBypass(getHandlerName());
                }
                if (ASQManager.componentsToDesactivate.size() > 0) {
                    CEL_QuotationStatusTriggerHandler.QuotationStatusFired = false;
                    update ASQManager.componentsToDesactivate;
                }
            }
        }
    }
    /**
     * attachProductInfos : retrieve product Id from SKU
     * attachCountry : retrieve Country from country iso code
     * @param {List<Case>} items
     */
    private void attachRelatedSObjects(List<Case> items) {
        Set<String> productReferences = new Set<String>();
        Set<String> countiesIsoCode = new Set<String>();
        Map<String, Id> mapProd = new Map<String, Id>();
        Map<String, Id> mapTransco = new Map<String, Id>();
        for (Case i : newItems) {
            if (i.cel_Product__c == null && !String.isEmpty(i.cel_Productreference__c)) {
                productReferences.add(i.cel_Productreference__c);
            }
            if (i.cel_WebCountry__c == null && !String.isEmpty(i.cel_country_iso_code__c)) {
                countiesIsoCode.add(i.cel_country_iso_code__c);
            }
        }
        if (productReferences.size() > 0) {
            for (Product2 p : [SELECT Id, cel_id_sku__c FROM Product2 WHERE cel_id_sku__c IN :productReferences]) {
                mapProd.put(p.cel_id_sku__c, p.Id);
            }
        }
        if (countiesIsoCode.size() > 0) {
            for (cel_transcodification__c t : [
                SELECT Id, cel_transcodification_label1__c
                FROM cel_transcodification__c
                WHERE cel_transcodification_label1__c IN :countiesIsoCode
            ]) {
                mapTransco.put(t.cel_transcodification_label1__c, t.Id);
            }
        }

        if (mapProd.size() > 0) {
            for (Case i : items) {
                if (mapProd.containsKey(i.cel_Productreference__c)) {
                    i.cel_Product__c = mapProd.get(i.cel_Productreference__c);
                }
            }
        }
        if (mapTransco.size() > 0) {
            for (Case i : items) {
                if (mapTransco.containsKey(i.cel_country_iso_code__c)) {
                    i.cel_WebCountry__c = mapTransco.get(i.cel_country_iso_code__c);
                }
            }
        }
    }

    /**
     * createOrUpdateIndividual : Create or update consent from transactions
     * @param {Map<ID,cel_Transaction__c>} mapAccountTransa
     * @return {List<Individual>}
     */
    private List<Individual> createOrUpdateIndividual(List<Case> cases) {
        List<Individual> individualsToUpsert = new List<Individual>();
        List<Id> relatedAccounts = new List<Id>();
        List<Individual> listExistingIndiv = new List<Individual>();
        Map<ID, Individual> mapAccountCaseConsent = new Map<ID, Individual>();
        Individual existingCaseConsent;
        Individual newCaseConsent;
        Individual existingOptinConsent;
        Id accountId;
        Id caseClaimRtID = CEL_Constants.caseClaimRtID;
        Id caseCaseRtID = CEL_Constants.caseCaseRtID;
        String ccmConsent = CEL_Constants.consentPurpose.get('CCM');
        String caseConsent = CEL_Constants.consentType.get('Case');
        String claimConsent = CEL_Constants.consentType.get('Claim');
        List<String> consentsType = new List<String>();
        consentsType.add(caseConsent);
        consentsType.add(claimConsent);

        for (Case c : cases) {
            if (c.AccountId != null) {
                relatedAccounts.add(c.AccountId);
            }
        }

        if (!relatedAccounts.isEmpty()) {
            listExistingIndiv = [
                SELECT Id, cel_Consent_log__c, cel_consent_status__c, cel_purpose__c, cel_Type__c, cel_start_date_consentment__c
                FROM Individual
                WHERE cel_Consent_log__c = :relatedAccounts AND (cel_purpose__c = :ccmConsent OR cel_Type__c IN :consentsType)
                ORDER BY createdDate DESC
            ];

            for (Individual indiv : listExistingIndiv) {
                if (indiv.cel_Type__c == caseConsent || indiv.cel_Type__c == claimConsent) {
                    mapAccountCaseConsent.put(indiv.cel_consent_log__c, indiv);
                }
            }

            for (Case c : cases) {
                accountId = c.AccountId;
                if (mapAccountCaseConsent.containsKey(AccountId)) {
                    existingCaseConsent = mapAccountCaseConsent.get(accountId);
                    if (
                        existingCaseConsent.cel_start_date_consentment__c == null ||
                        existingCaseConsent.cel_start_date_consentment__c < c.LastModifiedDate
                    ) {
                        Individual indToUpdate;
                        if (c.recordTypeId == caseClaimRtID) {
                            indToUpdate = CEL_IndividualMgr.constructIndividualFromCaseClaim(c);
                        } else {
                            indToUpdate = CEL_IndividualMgr.constructIndividualFromCase(c);
                        }
                        indToUpdate.Id = existingCaseConsent.Id;
                        mapAccountCaseConsent.put(existingCaseConsent.cel_consent_log__c, indToUpdate);
                    }
                } else {
                    if (c.recordTypeId == caseClaimRtID) {
                        newCaseConsent = CEL_IndividualMgr.constructIndividualFromCaseClaim(c);
                    } else {
                        newCaseConsent = CEL_IndividualMgr.constructIndividualFromCase(c);
                    }
                    mapAccountCaseConsent.put(accountId, newCaseConsent);
                }
            }

            individualsToUpsert.addAll(mapAccountCaseConsent.values());
        }
        return individualsToUpsert;
    }

    /**
     * updateLastOutreach_LastInteractionDate : Update last Outreach date and last interaction date
     * @param {Set<Id>} accountIds
     * @param {List<Case>} cases
     */
    public static void updateLastOutreach_LastInteractionDate(Set<Id> accountIds, List<Case> cases) {
        Map<Id, Account> accountsListToUpdate = new Map<Id, Account>();
        Map<id, Account> accounts = new Map<id, Account>(
            [SELECT id, cel_Last_interaction_Date__c, cel_last_outreach_date__c FROM account WHERE id IN :accountIds]
        );
        for (Case aCase : cases) {
            Account aAccount = accounts.get(aCase.AccountId);
            if (aAccount != null) {
                CEL_Utils.checkDate(
                    aAccount,
                    aCase.recordtypeId == CEL_Constants.caseCSCId && aCase.cel_SubType__c == 'Clienteling' ? aCase.createdDate.date() : null,
                    'cel_last_outreach_date__c',
                    accountsListToUpdate
                );
            }
        }

        if (accountsListToUpdate.size() > 0) {
            CEL_Utils.updateLastOutreachDate(accountsListToUpdate);
        }
    }
    /**
     * resetClaimFields : Reset claim fields after N status passes With N > 1
     * JIRA : CELRCU-3344
     * @param {List<Case>} cases
    */
    public static void resetClaimFields(List<Case> Cases) {
        Set<String> previousStatuses = new Set<String>();
        for (Case aCase : Cases) {
            for (CaseHistory ch : aCase.Histories) {
                if (ch.Field == 'cel_ccare_claim_status__c') {
                    previousStatuses.add(String.valueOf(ch.OldValue));
                }
            }
            if (aCase.cel_ccare_claim_status__c != null && previousStatuses.contains(aCase.cel_ccare_claim_status__c)) {
                String status = aCase.cel_ccare_claim_status__c;
                if (status == 'CLAAT') {
                    aCase.cel_ccare_request_type__c = null;
                    aCase.cel_ccare_refusal_reason__c = null;
                    aCase.cel_ccare_received_date_by_store__c = null;
                    aCase.cel_ccare_SP_shipment_date__c = null;
                }
                if (status == 'CLSPS') {
                    aCase.cel_ccare_SP_shipment_date__c = null;
                }
                if (status == 'CLSPR') {
                    aCase.cel_ccare_SP_received_date__c = null;
                    aCase.cel_ccare_SP_shipment_date__c = null;
                }
                if (status == 'CLSPSS') {
                    aCase.cel_ccare_sp_shipment_date_to_store__c = null;
                }
                if (status == 'CLRBS') {
                    aCase.cel_ccare_sp_assessment_after_reception__c = null;
                }
                if (status == 'CLSRC') {
                    aCase.cel_ccare_shipment_date_to_RC__c = null;
                }
                if (status == 'CLRRC') {
                    aCase.cel_ccare_received_date_by_RC__c = null;
                }
                if (status == 'CLTBA') {
                    aCase.cel_ccare_shipment_to_ASQ__c = null;
                }
                if (status == 'CLTRA') {
                    aCase.cel_ccare_CN_item_received_date__c = null;
                }
                if (status == 'CLRCAT') {
                    aCase.cel_ccare_repair_start_date__c = null;
                }
                if (status == 'CLSAT' && aCase.cel_ccare_final_store_assessment__c == 'RFD') {
                    aCase.cel_ccare_final_store_assessment__c = null;
                }
                if (status == 'SPUA') {
                    aCase.cel_sp_status__c = null;
                }
            }
        }
    }
}