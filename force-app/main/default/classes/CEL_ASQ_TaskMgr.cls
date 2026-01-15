public class CEL_ASQ_TaskMgr {
    public List<Task> tasksToUpdate = new List<Task>();
    public List<Task> tasksToInsert = new List<Task>();
    public List<Case> caseToUpdate = new List<Case>();
    public Set<Case> caseDueEmailTrack = new Set<Case>();
    public Map<Id, String> mapEmailTracks = new Map<Id, String>();
    Map<user, List<String>> rcMap = CEL_ASQ_TaskMgr_Helper.RCMap();
    Map<user, List<String>> asqManagerMap = CEL_ASQ_TaskMgr_Helper.ASQManagerMap();
    public static Map<String, id> asqSpQueuesMap = CEL_ASQ_TaskMgr_Helper.getASQSPQueuesMap();
    public static String defaultqueue = CEL_CustomMetadataMgr.getAsqSpDefaultQueue();
    Map<id, List<sObject>> mapClaimComponents = new Map<id, List<sObject>>();
    public List<sObject> componentsToDesactivate = new List<sObject>();
    //To revert after all old claims are closed
    public static Date mepDateOldFlow = [SELECT Id, cel_claim_date__c FROM cel_ccare_settings__c LIMIT 1]?.cel_claim_date__c;
    public void loadClaimComponentsObjects(List<Id> claimsIds) {
        List<cel_ccare_ASQ_claim_assesment__c> asqClaimAsssessments = [
            SELECT id, cel_claim_ID__c
            FROM cel_ccare_ASQ_claim_assesment__c
            WHERE cel_claim_ID__c IN :claimsIds
        ];
        List<cel_ccare_quotation_status_client__c> quotationStatus = [
            SELECT id, cel_claim_ID__c
            FROM cel_ccare_quotation_status_client__c
            WHERE cel_claim_ID__c IN :claimsIds
        ];
        List<cel_ccare_RC_claim_assesment__c> rcClaimAssessment = [
            SELECT id, cel_claim_ID__c
            FROM cel_ccare_RC_claim_assesment__c
            WHERE cel_claim_ID__c IN :claimsIds
        ];

        for (id claimId : claimsIds) {
            List<sObject> listToAdd = new List<sObject>();
            for (cel_ccare_ASQ_claim_assesment__c asqClaim : asqClaimAsssessments) {
                if (asqClaim.cel_claim_ID__c == claimId) {
                    listToAdd.add(asqClaim);
                }
            }

            for (cel_ccare_quotation_status_client__c quotation : quotationStatus) {
                if (quotation.cel_claim_ID__c == claimId) {
                    listToAdd.add(quotation);
                }
            }
            for (cel_ccare_RC_claim_assesment__c rcAssessment : rcClaimAssessment) {
                if (rcAssessment.cel_claim_ID__c == claimId) {
                    listToAdd.add(rcAssessment);
                }
            }
            mapClaimComponents.put(claimId, listToAdd);
        }
    }

    public static Map<String, String> getPickListValuesIntoMap() {
        Map<String, String> pickListValuesList = new Map<String, String>();
        Schema.DescribeFieldResult fieldResult = Case.cel_ccare_claim_status__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry pickListVal : ple) {
            pickListValuesList.put(pickListVal.getValue(), pickListVal.getLabel());
        }
        return pickListValuesList;
    }

    public static User getUser(Map<User, List<String>> usersMap, String codeSource) {
        User aUser;
        for (User u : usersMap.keySet()) {
            if (usersMap.get(u).contains(codeSource)) {
                aUser = u;
                return aUser;
            }
        }
        return aUser;
    }

    public static void assignToCreator(Case aCase) {
        Map<user, List<String>> CCareUsersMap = CEL_ASQ_TaskMgr_Helper.CCareUsersMap();
        if (aCase.cel_ccare_itacom_id__c != null && aCase.cel_ccare_owner_id_legacy__c != null) {
            aCase.OwnerId = aCase.cel_ccare_owner_id_legacy__c;
        } else {
            if (aCase.Createdby.isactive) {
                aCase.OwnerId = aCase.CreatedById;
            } else {
                User aUser;
                for (User u : ccareUsersMap.keySet()) {
                    if (
                        ccareUsersMap.get(u).contains(aCase.cel_ccare_claim_source_name__c) &&
                        u.cel_C_CARE_role__c.contains(aCase.CreatedBy.cel_C_CARE_role__c)
                    ) {
                        aCase.OwnerId = u.id;
                    }
                }
            }
        }
    }
    public static void assignClaimToQueue(Case aCase) {
        if (
            aCase.cel_product__c != null &&
            !String.isEmpty(aCase.cel_product__r.cel_sub_activity_code__c) &&
            asqSpQueuesMap.containsKey(aCase.cel_product__r.cel_sub_activity_code__c)
        ) {
            aCase.ownerId = asqSpQueuesMap.get(aCase.cel_product__r.cel_sub_activity_code__c);
        } else {
            aCase.ownerId = ASQSPQueuesMap.get(defaultqueue);
        }
    }

    //Create Claim
    public void createTaskOnClaimCreation(List<Case> cases) {
        List<Case> casesToProceed = [
            SELECT
                id,
                Status,
                cel_ccare_claim_source__r.name,
                cel_ccare_quotation_claim__c,
                cel_ccare_client_name__c,
                cel_ccare_client_SF_name__c,
                cel_ccare_itacom_id__c,
                cel_repair_refused_by_client__c,
                cel_ccare_owner_id_legacy__c,
                cel_ccare_spare_part_destination__c,
                cel_ccare_spare_part_origin__c,
                cel_ccare_repair_center_location__c,
                cel_ccare_pricing_proposal_P1_local__c,
                cel_ccare_ASQ_pricing_P2_local__c,
                cel_ccare_claim_status__c,
                CreatedDate,
                CaseNumber,
                cel_product__r.cel_id_sku__c,
                recordtypeid,
                cel_product__c,
                cel_ccare_client_contacted_date__c,
                cel_ccare_shipment_to_ASQ__c,
                OwnerId,
                cel_ccare_ASQ_pricing_P2__c,
                cel_ccare_request_type__c,
                Account.PersonContactId,
                cel_ccare_item_destination__c,
                cel_ccare_local_destruction__c,
                cel_ccare_final_destination__c,
                cel_ccare_claim_source_name__c,
                Origin,
                cel_ccare_received_date_by_client__c,
                cel_ccare_pick_up_date_by_client__c,
                cel_ccare_repair_decision__c,
                ToLabel(cel_ccare_claim_status__c) state
            FROM case
            WHERE id IN :cases
        ];
        set<id> usersID = new Set<Id>();
        for (Case bCase : casesToProceed) {
            usersID.add(bCase.OwnerId);
        }
        List<Case> caseToUpdate = new List<Case>();
        List<Task> tasksToCreate = new List<Task>();
        for (Case aCase : casesToProceed) {
            if (aCase.recordtypeid.equals(CEL_Constants.caseCCareID)) {
                if (aCase.cel_product__c != null) {
                    if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                        aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                    }
                    aCase.cel_ccare_claim_status__c = 'CLAAT';
                } else {
                    aCase.cel_ccare_claim_status__c = 'CLDTC';
                }
                tasksToCreate.add(CEL_TaskMgr.ClaimTaskCreation(aCase, getPickListValuesIntoMap()));
                caseToUpdate.add(aCase);
            }
        }
        if (tasksToCreate.size() > 0) {
            insert tasksToCreate;
        }
        if (caseToUpdate.size() > 0) {
            update caseToUpdate;
        }
    }

    //Update Case with Product
    public void updateTaskToASQAssesment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLDTC')) {
            if (oldCase.get(aCase.id).cel_product__c == null && newCase.get(aCase.id).cel_product__c != null) {
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                if (
                    String.isNotEmpty(aCase.cel_ccare_request_type__c) &&
                    aCase.cel_ccare_request_type__c.equals('RIS') &&
                    String.isNotEmpty(aCase.cel_ccare_claim_product_SKU__c)
                ) {
                    mapEmailTracks.put(aCase.Id, 'G_TEMPLATE_REPAIR_IN_STORE');
                    aCase.cel_ccare_claim_status__c = 'CLCCC';                    
                } else {
                    aCase.cel_ccare_claim_status__c = 'CLAAT';
                }
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLDTC');
            }
        }
    }

    public void updateCaseAfterASQAssesment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if ((aCase.cel_ccare_claim_status__c.equals('CLAAT'))) {
            if (
                (oldCase.get(aCase.id).cel_ccare_ASQ_pricing_P2_local__c == null && aCase.cel_ccare_ASQ_pricing_P2_local__c != null ||
                (aCase.cel_ccare_second_ASQ_Passage__c &&
                aCase.cel_ccare_request_type__c != null &&
                !newCase.get(aCase.id).cel_ccare_request_type__c.equals('RFD')))
            ) {
              
                // if P1 == null -> PAL
                if (
                    ((aCase.cel_ccare_pricing_proposal_P1_local__c == null || !compareRepairNames(aCase)) && 
                    aCase.cel_ccare_request_type__c != 'CNE' &&
                    aCase.cel_ccare_request_type__c != 'RFD' &&
                    aCase.Origin != 'STK' &&
                    aCase.cel_ccare_request_type__c != null) || aCase.cel_ccare_quotation_claim__c
                ) {
                    aCase.cel_ccare_claim_status__c = 'CLCPD';
                    assignToCreator(aCase);
                    caseToUpdate.add(aCase);
                    //Send CCARE email with template D
                    mapEmailTracks.put(aCase.Id, 'D_TEMPLATE_QUOTATION_VALIDATION');
                } else {
                    if (
                        aCase.cel_ccare_pricing_proposal_P1_local__c != null &&
                        aCase.cel_ccare_pricing_proposal_P1_local__c != 0 &&
                        aCase.cel_ccare_request_type__c != 'CNE' &&
                        aCase.cel_ccare_request_type__c != 'RFD' &&
                        aCase.Origin != 'STK' &&
                        aCase.cel_ccare_request_type__c != null
                    ) {
                        //Send CCARE email with template E
                        if (aCase.cel_ccare_ASQ_pricing_P2_local__c == 0) {
                            mapEmailTracks.put(aCase.Id, 'E_TEMPLATE_COMPLIMENTARY');
                        } else {
                            //Send CCARE email with template B
                            mapEmailTracks.put(aCase.Id, 'B_TEMPLATE_PRICE_CONFIRMATION');
                        }
                    }

                    //ASQAssesment --> Repair
                    if ((aCase.cel_ccare_request_type__c != null && aCase.cel_ccare_request_type__c.equals('RPR'))) {
                        assignToCreator(aCase);
                        aCase.cel_ccare_claim_status__c = 'CLSRC';
                    } else if ((aCase.cel_ccare_request_type__c != null && aCase.cel_ccare_request_type__c.equals('SPS'))) {
                        //ASQAssesment --> Spare Part
                        if ((aCase.cel_ccare_spare_part_origin__c == 'GBL')) {
                            aCase.cel_ccare_claim_status__c = 'SPUA';
                            assignClaimToQueue(aCase);
                        } else if ((aCase.cel_ccare_spare_part_origin__c == 'LCL')) {
                            if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                                aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                            }
                            aCase.cel_ccare_claim_status__c = 'CLSPS';
                        }
                    } else if (aCase.cel_ccare_request_type__c != null && aCase.cel_ccare_request_type__c.equals('CNE')) {
                        //ASQAssesment --> Credit Note / Defective Location
                        assignToCreator(aCase);
                        //To revert after all old claims are closed
                        if (aCase.CreatedDate.date() < mepDateOldFlow){
                            if (!aCase.cel_ccare_local_destruction__c) {
                                aCase.cel_ccare_claim_status__c = 'CLTBA';
                            } else if (aCase.cel_ccare_local_destruction__c) {
                                aCase.cel_ccare_claim_status__c = 'CNFAA';
                            }
                        }
                        else if (aCase.CreatedDate.date() >= mepDateOldFlow) {
                            if (aCase.cel_ccare_claim_source_Type__c != null && aCase.cel_ccare_claim_source_Type__c.equals('Wholesaler')) {
                                if (!aCase.cel_ccare_local_destruction__c) {
                                    aCase.cel_ccare_claim_status__c = 'CLTBA';
                                } else if (aCase.cel_ccare_local_destruction__c) {
                                    aCase.cel_ccare_claim_status__c = 'CNFAA';
                                }
                            } else {
                                aCase.cel_ccare_claim_status__c = 'CMTBI';
                            } 
                        }
                    }
                    caseToUpdate.add(aCase);
                }
            } else if (newCase.get(aCase.id).cel_ccare_request_type__c != null && newCase.get(aCase.id).cel_ccare_request_type__c.equals('RFD')) {
                //ASQAssesment --> CaseRefused
                //claim Source = Store
                if (
                    aCase.cel_ccare_claim_source_Type__c != null &&
                    (aCase.cel_ccare_claim_source_Type__c.equals('Store') ||
                    aCase.cel_ccare_claim_source_Type__c.equals('Wholesaler') ||
                    aCase.cel_ccare_claim_source_Type__c.equals('CSC'))
                ) {
                    // Claim Source = Client
                    if ((aCase.Origin != null && aCase.Origin.equals('CLI'))) {
                        if ((aCase.cel_ccare_refusal_reason__c != null && aCase.cel_ccare_refusal_reason__c.equals('PIN'))) {
                            aCase.cel_ccare_claim_status__c = 'CLDTR';
                        } else {
                            aCase.cel_ccare_claim_status__c = 'CLCCD';
                        }
                        assignToCreator(aCase);
                    } else if (aCase.Origin != null && aCase.Origin.equals('STK')) {
                        //Pending information
                        if ((aCase.cel_ccare_refusal_reason__c != null && aCase.cel_ccare_refusal_reason__c.equals('PIN'))) {
                            assignToCreator(aCase);
                            aCase.cel_ccare_claim_status__c = 'CLDTR';
                        } else if (aCase.cel_ccare_refusal_reason__c != null && aCase.cel_ccare_refusal_reason__c.equals('SSD')) {
                            // Shop Soiled
                            assignToCreator(aCase);
                            aCase.cel_ccare_claim_status__c = 'CMTBI';
                        } else {
                            aCase.cel_ccare_claim_status__c = 'CLCCC';
                        }
                    }
                }
                caseToUpdate.add(aCase);
            }
            claimTaskCreationAndClosure(aCase, 'CLAAT');
        }
    }
    //Qutation Status -> Contact Client
    public void updateCaseTOContactClient(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLCPD')) {
            if (oldcase.get(aCase.id).cel_repair_refused_by_client__c == false && newCase.get(aCase.id).cel_repair_refused_by_client__c) {
                assignToCreator(aCase);
                aCase.cel_ccare_claim_status__c = 'CLCCD';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLCPD');
            }
        }
    }

    //Refused
    //Pending Information --> ASQ Assesment
    public void updateCaseTOASQAssesment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLDTR')) {
            if (oldCase.get(aCase.id).cel_ccare_update_date__c != newCase.get(aCase.id).cel_ccare_update_date__c) {
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLAAT';
                aCase.cel_ccare_request_type__c = null;
                aCase.cel_ccare_second_ASQ_Passage__c = true;
                for (sObject obj : mapClaimComponents.get(aCase.id)) {
                    obj.put('cel_desactivated__c', true);
                    componentsToDesactivate.add(obj);
                }
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLDTR');
            }
        }
    }

    //Credit note
    //to Be shipped to ASQ --> To Be Recived By ASQ
    public void updateCaseFromCNTORecivedByASQ(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLTBA')) {
            if (
                oldCase.get(aCase.id).cel_ccare_shipment_to_ASQ__c == null &&
                newCase.get(aCase.id).cel_ccare_shipment_to_ASQ__c != null &&
                oldCase.get(aCase.id).cel_ccare_ship_to_ASQ_tracking_number__c == null &&
                newCase.get(aCase.id).cel_ccare_ship_to_ASQ_tracking_number__c != null
            ) {
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLTRA';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLTBA');
            }
        }
    }

    //Credit note
    //To Be Recived By ASQ --> CN Final Assesment
    public void updateCaseFromRecivedByAsqToCNAssesment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLTRA')) {
            if (
                oldCase.get(aCase.id).cel_ccare_CN_item_received_date__c == null &&
                newCase.get(aCase.id).cel_ccare_CN_item_received_date__c != null
            ) {
                aCase.cel_ccare_claim_status__c = 'CNFAA';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLTRA');
            }
        }
    }

    //Credit note
    //CN Final Assesment
    public void updateCaseFromCNAssesment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CNFAA')) {
            //Item To be Recycled
            if (
                oldCase.get(aCase.id).cel_ccare_final_destination__c == null &&
                newCase.get(aCase.id).cel_ccare_final_destination__c != null &&
                (newCase.get(aCase.id).cel_ccare_final_destination__c.equals('DUN') ||
                newCase.get(aCase.id).cel_ccare_final_destination__c.equals('RCY'))
            ) {
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLTBR';
                caseToUpdate.add(aCase);
            } else if (
                oldCase.get(aCase.id).cel_ccare_final_destination__c == null &&
                newCase.get(aCase.id).cel_ccare_final_destination__c != null &&
                !(newCase.get(aCase.id).cel_ccare_final_destination__c.equals('DUN') ||
                newCase.get(aCase.id).cel_ccare_final_destination__c.equals('RCY'))
            ) {
                //Item not To be Recycled
                aCase.cel_ccare_claim_status__c = 'CLCCC';
                caseToUpdate.add(aCase);
            }
            claimTaskCreationAndClosure(aCase, 'CNFAA');
        }
    }

    //Credit note
    //Item To be Recycled --> Item To Be Issued
    public void updateCaseFromToBeRecycledToToBeIssued(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLTBR')) {
            //Item To be issued
            if (oldCase.get(aCase.id).cel_ccare_proof_of_recycling__c == null && newCase.get(aCase.id).cel_ccare_proof_of_recycling__c != null) {
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLTBI';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLTBR');
            }
        }
    }

    //Credit note
    //Item To be Issued --> Claim To Be Closed
    public void updateCaseFromToIssuedToClosed(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLTBI')) {
            if (oldCase.get(aCase.id).cel_ccare_CN_Number__c == null && newCase.get(aCase.id).cel_ccare_CN_Number__c != null) {
                aCase.cel_ccare_claim_status__c = 'CLCCC';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLTBI');
            }
        }
    }

    //Spare Part
    //Sparte  Under Analyses
    public void updateCaseFromSPTOSPUnderAnalyses(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (
            oldCase.get(aCase.id).cel_ccare_claim_status__c != null &&
            oldCase.get(aCase.id).cel_ccare_claim_status__c.equals('SPUA') &&
            aCase.cel_ccare_claim_status__c.equals('SPUA')
        ) {
            //Spare Part To be Shipped
            if (newCase.get(aCase.id).cel_sp_status__c != null && newCase.get(aCase.id).cel_sp_status__c.equals('SHP')) {
                aCase.cel_ccare_claim_status__c = 'CLSPS';
                assignClaimToQueue(aCase);
                caseToUpdate.add(aCase);
            }

             //Retour ASQ Assesment
             if (newCase.get(aCase.id).cel_sp_status__c != null && newCase.get(aCase.id).cel_sp_status__c.equals('ASQ')) {
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLAAT';
                aCase.cel_ccare_second_ASQ_Passage__c = true;

                for (sObject obj : mapClaimComponents.get(aCase.id)) {
                    obj.put('cel_desactivated__c', true);
                    componentsToDesactivate.add(obj);
                }
                caseToUpdate.add(aCase);
            }

            //SP Pending Availability
            if (newCase.get(aCase.id).cel_sp_status__c != null && newCase.get(aCase.id).cel_sp_status__c.equals('PEG')) {
                assignClaimToQueue(aCase);
                aCase.cel_ccare_claim_status__c = 'SPPA';
                aCase.cel_sp_decision__c = null;
                caseToUpdate.add(aCase);
            }
            claimTaskCreationAndClosure(aCase, 'SPUA');
        }
    }

    //SP Pending availabitlity
    public void updateCaseFromSPPendingAvailability(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c != null && aCase.cel_ccare_claim_status__c.equals('SPPA')) {
            if (aCase.cel_sp_decision__c != null && aCase.cel_sp_decision__c.equals('SHSP')){
                aCase.cel_ccare_claim_status__c = 'CLSPS';
                assignClaimToQueue(aCase);
                caseToUpdate.add(aCase);
            }
            if (aCase.cel_sp_decision__c != null && aCase.cel_sp_decision__c.equals('ASDN')){
                aCase.cel_ccare_claim_status__c = 'CLAAT';
                aCase.cel_ccare_second_ASQ_Passage__c = true;

                for (sObject obj : mapClaimComponents.get(aCase.id)) {
                    obj.put('cel_desactivated__c', true);
                    componentsToDesactivate.add(obj);
                }
                assignClaimToQueue(aCase);
                caseToUpdate.add(aCase);
            }
            claimTaskCreationAndClosure(aCase, 'SPPA');
        }
    }
    
    //Spare Part
    //SP To Be Shipped  --> SP To Be Received
    public void updateCaseFromSPAssesmentToSPToBeShipped(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLSPS')) {
            if (oldCase.get(aCase.id).cel_ccare_SP_shipment_date__c == null && newCase.get(aCase.id).cel_ccare_SP_shipment_date__c != null) {
                //To Be Received By ASQ / RC
                if (
                    newCase.get(aCase.id).cel_ccare_spare_part_destination__c != null &&
                    (newCase.get(aCase.id).cel_ccare_spare_part_destination__c.equals('ASQ') ||
                    newCase.get(aCase.id).cel_ccare_spare_part_destination__c.equals('RCR'))
                ) {
                    if (aCase.cel_rc_location_sp_final_destination__c != null && getUser(rcMap, aCase.cel_rc_location_sp_final_destination__c) != null) {
                        aCase.OwnerId = getUser(rcMap, aCase.cel_rc_location_sp_final_destination__c).id;
                    } else if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                        aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                    }
                    aCase.cel_ccare_claim_status__c = 'CLSPR';
                    caseToUpdate.add(aCase);
                } else if (
                    newCase.get(aCase.id).cel_ccare_spare_part_destination__c != null &&
                    newCase.get(aCase.id).cel_ccare_spare_part_destination__c.equals('STE')
                ) {
                    // To Be Recived by Store
                    // Close Claim if source WH
                    if (
                        newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null &&
                        newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('Wholesaler')
                    ) {
                        aCase.cel_ccare_claim_status__c = 'CLCCC';
                        caseToUpdate.add(aCase);
                    } else if (
                        newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null &&
                        newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('CSC')
                    ) {
                        //Item Delivery if source CSC
                        aCase.cel_ccare_claim_status__c = 'CLIDY';
                        assignToCreator(aCase);
                        caseToUpdate.add(aCase);
                    } else {
                        aCase.cel_ccare_claim_status__c = 'CLRBS';
                        assignToCreator(aCase);
                        caseToUpdate.add(aCase);
                    }
                }
            }
            claimTaskCreationAndClosure(aCase, 'CLSPS');
        }
    }

    //Spare Part
    //SP To Be Received ASQ / SP --> SP To Be Shipped To Store
    public void updateCaseFromToBeReceivedToToBeShippedToStore(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLSPR')) {
            if ((oldCase.get(aCase.id).cel_ccare_SP_received_date__c == null && newCase.get(aCase.id).cel_ccare_SP_received_date__c != null)) {
                if (aCase.cel_ccare_sp_assessment_after_reception__c == 'APD') {
                    if ((aCase.cel_ccare_spare_part_destination__c.equals('ASQ'))) {
                        if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                        aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                    }
                    aCase.cel_ccare_claim_status__c = 'CLSPSS';
                } else if (aCase.cel_ccare_spare_part_destination__c.equals('RCR')) {
                    aCase.cel_ccare_claim_status__c = 'CLURR';
                }
            } else {
                    if (aCase.cel_ccare_spare_part_origin__c == 'GBL') {
                        aCase.cel_ccare_claim_status__c = 'SPUA';
                        assignClaimToQueue(aCase);
                    } else if (aCase.cel_ccare_spare_part_origin__c == 'LCL') {
                        User aOwner;
                        if ((aCase.cel_ccare_spare_part_destination__c.equals('ASQ'))) {
                            aOwner = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c);
                        }
                        if ((aCase.cel_ccare_spare_part_destination__c.equals('RCR'))) {
                            aOwner = getUser(rcMap, aCase.cel_ccare_claim_source_name__c);
                        }
                        if (aOwner != null) {
                            aCase.OwnerId = aOwner.id;
                        }
                        aCase.cel_ccare_claim_status__c = 'CLSPS';
                    }
                }
                caseToUpdate.add(aCase);
            }
            claimTaskCreationAndClosure(aCase, 'CLSPR');
        }
    }

    //Spare Part
    //SP To Be Shipped To Store  --> SP To Be Received By Store
    public void updateCaseFromToBeShippedStoreToReceivedStore(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLSPSS')) {
            if (
                oldCase.get(aCase.id).cel_ccare_sp_shipment_date_to_store__c == null &&
                newCase.get(aCase.id).cel_ccare_sp_shipment_date_to_store__c != null
            ) {
                //Close Claim if source WH
                if (
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null &&
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('Wholesaler')
                ) {
                    aCase.cel_ccare_claim_status__c = 'CLCCC';
                    caseToUpdate.add(aCase);
                }
                //Item Delivery if source CSC
                if (
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null && newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('CSC')
                ) {
                    aCase.cel_ccare_claim_status__c = 'CLIDY';
                    assignToCreator(aCase);
                    caseToUpdate.add(aCase);
                }

                if (
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null &&
                    !newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('CSC') &&
                    !newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('Wholesaler')
                ) {
                    aCase.cel_ccare_claim_status__c = 'CLRBS';
                    assignToCreator(aCase);
                    caseToUpdate.add(aCase);
                }
            }
            claimTaskCreationAndClosure(aCase, 'CLSPSS');
        }
    }

    //Repair
    //To Be Shipped TO RC --> To be Received By RC
    public void updateCaseUnderRepairTOshippedToRC(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLSRC')) {
            if (oldCase.get(aCase.id).cel_ccare_shipment_date_to_RC__c != newCase.get(aCase.id).cel_ccare_shipment_date_to_RC__c) {
                if ((aCase.cel_ccare_repair_center_location__c != null && getUser(rcMap, aCase.cel_ccare_repair_center_location__c) != null)) {
                    aCase.OwnerId = getUser(rcMap, aCase.cel_ccare_repair_center_location__c).id;
                } else if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }

                aCase.cel_ccare_claim_status__c = 'CLRRC';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLSRC');
            }
        }
    }
    //RC Assesment
    public void updateCaseToRCAssesment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLRCAT')) {
            if (oldCase.get(aCase.id).cel_ccare_repair_start_date__c != newCase.get(aCase.id).cel_ccare_repair_start_date__c) {
                //Repairable
                if (aCase.cel_ccare_repair_decision__c != null && aCase.cel_ccare_repair_decision__c.equals('RIE')) {
                    if (getUser(rcMap, aCase.cel_ccare_repair_center_location__c) != null) {
                        aCase.OwnerId = getUser(rcMap, aCase.cel_ccare_repair_center_location__c).id;
                    }
                    aCase.cel_ccare_claim_status__c = 'CLURR';
                    caseToUpdate.add(aCase);
                }
                //Spare Part
                if (aCase.cel_ccare_repair_decision__c != null && aCase.cel_ccare_repair_decision__c.equals('SPR')) {
                    //CELAS-691 : SF - REPAIR W/ SPARE PART: FLOW DOES NOT WORK PROPERLY
                    if (aCase.cel_ccare_spare_part_origin__c == 'GBL') {
                        aCase.cel_ccare_claim_status__c = 'SPUA';
                        assignClaimToQueue(aCase);
                    } else if (aCase.cel_ccare_spare_part_origin__c == 'LCL') {
                        if (aCase.cel_SP_physically_RC__c) {
                            aCase.cel_ccare_claim_status__c = 'CLURR';
                            if (getUser(rcMap, aCase.cel_ccare_repair_center_location__c) != null) {
                                aCase.OwnerId = getUser(rcMap, aCase.cel_ccare_repair_center_location__c).id;
                            }
                        } else {
                            aCase.cel_ccare_claim_status__c = 'CLSPS';
                            if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                                aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                            }
                        }
                    }
                    aCase.cel_ccare_spare_part_destination__c = 'RCR';
                    caseToUpdate.add(aCase);
                }
                //ASQ Shipment Decision
                if (aCase.cel_ccare_repair_decision__c != null && aCase.cel_ccare_repair_decision__c.equals('NRE')) {
                    if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                        aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                    }
                    aCase.cel_ccare_claim_status__c = 'CLASD';
                    caseToUpdate.add(aCase);
                }
            }
            claimTaskCreationAndClosure(aCase, 'CLRCAT');
        }
    }

    //Repair
    //To Be Received by RC --> RC Assesment
    public void updateCaseShippedToRCToReceivedByRC(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLRRC')) {
            if (oldCase.get(aCase.id).cel_ccare_received_date_by_RC__c != newCase.get(aCase.id).cel_ccare_received_date_by_RC__c) {
                if (getUser(rcMap, aCase.cel_ccare_repair_center_location__c) != null) {
                    aCase.OwnerId = getUser(rcMap, aCase.cel_ccare_repair_center_location__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLRCAT';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLRRC');
            }
        }
    }

    //Repair
    //
    //Under Repair -->  RC Final Assesment
    public void updateCaseToRCFinalAssessment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLURR')) {
            if (oldCase.get(aCase.id).cel_ccare_repair_end_date__c != newCase.get(aCase.id).cel_ccare_repair_end_date__c) {
                if (getUser(rcMap, aCase.cel_ccare_repair_center_location__c) != null) {
                    aCase.OwnerId = getUser(rcMap, aCase.cel_ccare_repair_center_location__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLRCFAT';

                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLURR');
            }
        }
    }

    //RC Final Assesment
    public void updateCaseRCFinalAssessement(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (
            oldCase.get(aCase.id).cel_ccare_claim_status__c != null &&
            oldCase.get(aCase.id).cel_ccare_claim_status__c.equals('CLRCFAT') &&
            aCase.cel_ccare_claim_status__c.equals('CLRCFAT') &&
            oldCase.get(aCase.id).cel_ccare_repair_end_date__c != null
        ) {
            if (newCase.get(aCase.id).cel_ccare_repair_result_picklist__c == 'YES') {
                if (getUser(rcMap, aCase.cel_ccare_repair_center_location__c) != null) {
                    aCase.OwnerId = getUser(rcMap, aCase.cel_ccare_repair_center_location__c).id;
                }
                aCase.cel_ccare_claim_status__c = 'CLTSS';
                caseToUpdate.add(aCase);
            } else if (newCase.get(aCase.id).cel_ccare_repair_result_picklist__c == 'NO') {
                aCase.cel_ccare_claim_status__c = 'CLASD';
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                caseToUpdate.add(aCase);
            }
            claimTaskCreationAndClosure(aCase, 'CLRCFAT');
        }
    }

    //Repair
    //To Be shipped To Store --> ReceivedByStore
    public void updateCaseFromItemToBeShippedStoreToBeReceivedByStore(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLTSS')) {
            if (oldCase.get(aCase.id).cel_ccare_shipment_date_to_store__c != newCase.get(aCase.id).cel_ccare_shipment_date_to_store__c) {
                //Close Claim if source WH
                if (
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null &&
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('Wholesaler')
                ) {
                    aCase.cel_ccare_claim_status__c = 'CLCCC';
                    caseToUpdate.add(aCase);
                }
                //Item Delivery if source CSC
                if (
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null && newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('CSC')
                ) {
                    aCase.cel_ccare_claim_status__c = 'CLIDY';
                    assignToCreator(aCase);
                    caseToUpdate.add(aCase);
                } else if (
                    newCase.get(aCase.id).cel_ccare_claim_source_Type__c != null &&
                    !newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('CSC') &&
                    !newCase.get(aCase.id).cel_ccare_claim_source_Type__c.equals('Wholesaler')
                ) {
                    aCase.cel_ccare_claim_status__c = 'CLRBS';
                    assignToCreator(aCase);
                    caseToUpdate.add(aCase);
                }
            }
            claimTaskCreationAndClosure(aCase, 'CLTSS');
        }
    }

    // ASQ SHIPMENT DECISON
    public void asqShipmentDecision(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLASD')) {
            if (
                oldCase.get(aCase.id).cel_not_repairable_item_destination__c == null &&
                newCase.get(aCase.id).cel_not_repairable_item_destination__c != null
            ) {
                if (newCase.get(aCase.id).cel_not_repairable_item_destination__c == 'STORE') {
                    aCase.cel_ccare_claim_status__c = 'CLTSS';
                    if (getUser(rcMap, aCase.cel_ccare_repair_center_location__c) != null) {
                        aCase.OwnerId = getUser(rcMap, aCase.cel_ccare_repair_center_location__c).id;
                    }
                } else if (newCase.get(aCase.id).cel_not_repairable_item_destination__c == 'CNE') {
                    aCase.cel_ccare_claim_status__c = 'CLTRA';
                    aCase.cel_ccare_request_type__c = 'CNE';
                } else if (newCase.get(aCase.id).cel_not_repairable_item_destination__c == 'QVDL') {
                    aCase.cel_ccare_claim_status__c = 'CMTBI';
                    aCase.cel_ccare_request_type__c = 'CNE';
                    assignToCreator(aCase);
                } else if (newCase.get(aCase.id).cel_not_repairable_item_destination__c == 'SHSO') {
                    aCase.cel_ccare_claim_status__c = 'CMTBI';
                    aCase.cel_ccare_request_type__c = 'RFD';
                    assignToCreator(aCase);
                }
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLASD');
            }
        }
    }

    // Product In Store (Repair / Spare Part)
    // To Be Received by Store  --> Store Assesment

    public void updateCaseFromBeReceivedStoreToStoreAssesment(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLRBS')) {
            if (oldCase.get(aCase.id).cel_ccare_received_date_by_store__c != newCase.get(aCase.id).cel_ccare_received_date_by_store__c) {
                if (aCase.cel_ccare_sp_assessment_after_reception__c == 'APD') {
                    aCase.cel_ccare_claim_status__c = 'CLSAT';
                    assignToCreator(aCase);
                } else {
                    if (aCase.cel_ccare_spare_part_origin__c == 'GBL') {
                        aCase.cel_ccare_claim_status__c = 'SPUA';
                        assignClaimToQueue(aCase);
                    } else if (aCase.cel_ccare_spare_part_origin__c == 'LCL') {
                        aCase.cel_ccare_claim_status__c = 'CLSPS';
                        if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                            aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                        }
                     }
                }
            caseToUpdate.add(aCase);
            claimTaskCreationAndClosure(aCase, 'CLRBS');
        }
    }
    }

    //Store Assesment
    public void updateCaseStoreAssement(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLSAT') && aCase.cel_ccare_final_store_assessment__c != null) {
            //Approuved
            if (
                (oldCase.get(aCase.id).cel_ccare_final_store_assessment__c != newCase.get(aCase.id).cel_ccare_final_store_assessment__c) &&
                newCase.get(aCase.id).cel_ccare_final_store_assessment__c.equals('APD')
            ) {
                if (aCase.Origin == 'STK') {
                    aCase.cel_ccare_claim_status__c = 'CLCCC';
                    caseToUpdate.add(aCase);
                } else if (aCase.Origin != 'STK') {
                    aCase.cel_ccare_claim_status__c = 'CLCCD';
                    if (aCase.cel_ccare_repair_result_picklist__c == 'YES' && aCase.cel_ccare_claim_source_Type__c == 'Store') {
                        mapEmailTracks.put(aCase.Id, 'H_TEMPLATE_ITEM_READY_STORE');
                    }
                    caseToUpdate.add(aCase);
                }
            } else if (
                (oldCase.get(aCase.id).cel_ccare_final_store_assessment__c != newCase.get(aCase.id).cel_ccare_final_store_assessment__c) &&
                newCase.get(aCase.id).cel_ccare_final_store_assessment__c.equals('RFD')
            ) {
                //Refused (Retour To Asq Assesment)
                //Asq
                aCase.cel_ccare_claim_status__c = 'CLAAT';
                aCase.cel_ccare_second_ASQ_Passage__c = true;
                for (sObject obj : mapClaimComponents.get(aCase.id)) {
                    obj.put('cel_desactivated__c', true);
                    componentsToDesactivate.add(obj);
                }
                if (getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                    aCase.OwnerId = getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                }
                caseToUpdate.add(aCase);
            }
            claimTaskCreationAndClosure(aCase, 'CLSAT');
        }
    }

    //Contact Client -> Item Delivery
    public void updateCaseContactClient(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLCCD')) {
            if (
                oldCase.get(aCase.id).cel_ccare_client_contacted_date__c == null &&
                newCase.get(aCase.id).cel_ccare_client_contacted_date__c != null &&
                oldCase.get(aCase.id).cel_ccare_client_pick_up_option__c == null &&
                newCase.get(aCase.id).cel_ccare_client_pick_up_option__c != null
            ) {
                aCase.cel_ccare_claim_status__c = 'CLIDY';
                assignToCreator(aCase);
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLCCD');
            }
        }
    }

    //Item pick up
    public void updateCaseItemDelivery(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c.equals('CLIDY')) {
            if (
                (oldCase.get(aCase.id).cel_ccare_received_date_by_client__c == null &&
                newCase.get(aCase.id).cel_ccare_received_date_by_client__c != null) ||
                (oldCase.get(aCase.id).cel_ccare_pick_up_date_by_client__c == null &&
                newCase.get(aCase.id).cel_ccare_pick_up_date_by_client__c != null)
            ) {
                aCase.cel_ccare_claim_status__c = 'CLCCC';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CLIDY');
            }
        }
    }

    //Reassignation Claim And Task
    public void taskReassignation(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (
            oldCase.get(aCase.id).ownerid != newCase.get(aCase.id).ownerid &&
            oldCase.get(aCase.id).cel_ccare_claim_status__c != null &&
            oldCase.get(aCase.id).cel_ccare_claim_status__c == newCase.get(aCase.id).cel_ccare_claim_status__c
        ) {
            for (Task aTask : aCase.tasks) {
                if (aTask.cel_Activity_Status__c.equals('TODO')) {
                    aTask.ownerId = newCase.get(aCase.id).ownerid;
                    tasksToUpdate.add(aTask);
                }
            }
        }
    }

    public boolean forceCloseClaimAndTasks(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (
            (oldCase.get(aCase.id).cel_ccare_forced_closure_reason__c == null && newCase.get(aCase.id).cel_ccare_forced_closure_reason__c != null) &&
            String.isNotEmpty(aCase.cel_ccare_forced_closure_reason__c)
        ) {
            aCase.cel_ccare_claim_status__c = 'CBSA';
            aCase.cel_ccare_claim_closing_date__c = date.today();
            caseToUpdate.add(aCase);
            for (Task aTask : aCase.tasks) {
                aTask.cel_Activity_Status__c = 'DONE';
                aTask.Status = 'CLOSED';
                tasksToUpdate.add(aTask);
            }
            return true;
        }
        return false;
    }

    public void setClosingDate(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (oldCase.get(aCase.id).cel_ccare_claim_status__c != 'CLCCC' && newCase.get(aCase.id).cel_ccare_claim_status__c == 'CLCCC') {
            if (!caseToUpdate.isEmpty()) {
                for (Case aCaseToUpdate : caseToUpdate) {
                    if (aCaseToUpdate.Id == aCase.Id) {
                        aCaseToUpdate.cel_ccare_claim_closing_date__c = date.today();
                    }
                }
            } else {
                aCase.cel_ccare_claim_closing_date__c = date.today();
                caseToUpdate.add(aCase);
            }
            CEL_ASQ_TaskMgr_Helper.CloseTask(aCase, tasksToUpdate);
            //Create DUE VOC feedback email tracking after closing a case
            if (
                aCase.cel_ccare_claim_source__c != null &&
                aCase.Account.cel_addr_1_country__c != 'CHN' &&
                aCase.cel_ccare_claim_source__r.cel_c_care_email_active__c == true &&
                aCase.cel_ccare_client_email__c != null &&
                aCase.cel_ccare_claim_source__r.cel_is_DUE_VOC_active__c == true &&
                aCase.cel_ccare_claim_source__r.cel_is_VOC_active__c == false &&
                (!(aCase.cel_ccare_client_email__c.contains('@celine.') && 
                !(Pattern.compile('.@[a-zA-Z]+\\.celine.').matcher(aCase.cel_ccare_client_email__c).find()))) &&
                aCase.AccountId != null &&
                aCase.Account.cel_FLEN_Active__c == false &&
                aCase.cel_ccare_client_email__c == aCase.Account.PersonEmail &&
                aCase.Account.cel_customer_main_store__c != null &&
                !(aCase.Account.cel_customer_main_store__c.startsWith('CN')) &&
                aCase.Origin == 'CLI' &&
                aCase.cel_ccare_request_type__c == 'RPR' &&
                System.Label.cel_DUE_distribution_channel.contains(aCase.cel_ccare_claim_source__r.cel_store_distribution_channel__c) &&
                aCase.CreatedDate >= Date.today().addYears(-1)
            ) {
                caseDueEmailTrack.add(aCase);
            }
        }
    }

    public void updateCaseCGIDMouvementToBeIssuedToClaimClosed(Case aCase, Map<id, Case> oldCase, Map<id, Case> newCase) {
        if (aCase.cel_ccare_claim_status__c != null &&
            aCase.cel_ccare_claim_status__c.equals('CMTBI') &&
            aCase.cel_ccare_cegid_movement_date__c != null &&
            (String.isNotEmpty(aCase.cel_ccare_quality_voucher_number__c) || String.isNotEmpty(aCase.cel_ccare_des_number__c))
            ) {
                aCase.cel_ccare_claim_status__c = 'CLCCC';
                caseToUpdate.add(aCase);
                claimTaskCreationAndClosure(aCase, 'CMTBI');
        }
    }

    public void claimTaskCreationAndClosure (Case aCase, String initialStatus){
        if (initialStatus != aCase.cel_ccare_claim_status__c){
            if (aCase.cel_ccare_claim_status__c != 'CLCCC'){
                tasksToInsert.add(CEL_TaskMgr.ClaimTaskCreation(aCase, getPickListValuesIntoMap()));
            }
            CEL_ASQ_TaskMgr_Helper.CloseTask(aCase, tasksToUpdate);
        }
    }
    
    public Boolean compareRepairNames(Case aCase) {
        Set<String> storeRepairNames = new Set<String>();
        for (cel_ccare_store_claim_assesment__c storeRecord : aCase.Store_Claim_Assessment__r) {
            if (storeRecord.cel_repair_service_name__c != null) {
                storeRepairNames.add(storeRecord.cel_repair_service_name__c);
            }
        }
        Set<String> asqRepairNames = new Set<String>();
        for (cel_ccare_ASQ_claim_assesment__c asqRecord : aCase.ASQ_claim_assessment__r) {
            if (asqRecord.cel_repair_service_name__c != null) {
                asqRepairNames.add(asqRecord.cel_repair_service_name__c);
            }
        }
        return storeRepairNames.equals(asqRepairNames);
    }
}