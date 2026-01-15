public class CEL_QuotationStatusTriggerHandler extends TriggerHandler {
    private List<cel_ccare_quotation_status_client__c> UpdatedItems;
    private Map<Id, cel_ccare_quotation_status_client__c> oldItemMap;
    public static Boolean QuotationStatusFired = true;
    static Map<user, List<String>> asqManagerMap = CEL_ASQ_TaskMgr_Helper.ASQManagerMap();
    static Map<String, String> mapPicklistValues = CEL_ASQ_TaskMgr.getPickListValuesIntoMap();

    public CEL_QuotationStatusTriggerHandler() {
        this.UpdatedItems = (List<cel_ccare_quotation_status_client__c>) Trigger.new;
        this.oldItemMap = (Map<Id, cel_ccare_quotation_status_client__c>) Trigger.oldMap;
    }

     public override String getHandlerName() {
        return 'CEL_QuotationStatusTriggerHandler';
    }

    /**
     * Trigger handle on before insert
     */
    public override void beforeUpdate() {
        if (
            CEL_ASQClaimAssessmentHandler.QuotationStatusFired &&
            CEL_RCClaimAssessmentHandler.QuotationStatusFired &&
            CEL_QuotationStatusTriggerHandler.QuotationStatusFired
        ) {
            List<Sobject> objectToUpdate = new List<sobject>();
            List<Task> taskToUpdate = new List<Task>();
            List<Case> caseToUpdate = new List<Case>();
            List<Task> tasksToInsert = new List<Task>();
            List<Id> caseId = new List<Id>();
            Map<Id, String> mapEmailTracks = new Map<Id, String>();
            List<cel_ccare_quotation_status_client__c> quotationStatuses = new List<cel_ccare_quotation_status_client__c>();
            Map<id, List<cel_ccare_quotation_status_client__c>> mapCaseStatusCotation = new Map<id, List<cel_ccare_quotation_status_client__c>>();

            for (cel_ccare_quotation_status_client__c qsc : UpdatedItems) {
                if (oldItemMap.get(qsc.id).cel_quotation_client_status__c == 'PAL' && qsc.cel_quotation_client_status__c != 'PAL') {
                    caseId.add(qsc.cel_claim_ID__c);
                }
            }

            if (caseId.size() > 0) {
                quotationStatuses = [
                    SELECT id, cel_quotation_client_status__c, cel_claim_ID__c
                    FROM cel_ccare_quotation_status_client__c
                    WHERE cel_claim_ID__c IN :caseId AND id NOT IN :UpdatedItems
                ];
            }

            quotationStatuses.addall(UpdatedItems);

            if (quotationStatuses.size() > 0) {
                for (cel_ccare_quotation_status_client__c qsc : quotationStatuses) {
                    List<cel_ccare_quotation_status_client__c> quotationsStatus = new List<cel_ccare_quotation_status_client__c>();
                    if (mapCaseStatusCotation.containskey(qsc.cel_claim_ID__c)) {
                        quotationsStatus = mapCaseStatusCotation.get(qsc.cel_claim_ID__c);
                    }
                    quotationsStatus.add(qsc);
                    mapCaseStatusCotation.put(qsc.cel_claim_ID__c, quotationsStatus);
                }
            }

            if (mapCaseStatusCotation.size() > 0) {
                List<Case> Cases = [
                    SELECT
                        id,
                        Status,
                        ToLabel(cel_ccare_claim_status__c) state,
                        cel_ccare_pricing_proposal_P1__c,
                        Origin,
                        cel_ccare_itacom_id__c,
                        cel_ccare_owner_id_legacy__c,
                        Createdby.isactive,
                        CreatedById,
                        Createdby.cel_C_CARE_role__c,
                        cel_ccare_refusal_reason__c,
                        Createdby.profile.name,
                        cel_ccare_client_name__c,
                        cel_ccare_client_SF_name__c,
                        cel_ccare_claim_status__c,
                        cel_ccare_claim_source__r.name,
                        Account.PersonContactId,
                        cel_ccare_repair_center_location__c,
                        CreatedDate,
                        CaseNumber,
                        cel_product__r.cel_id_sku__c,
                        cel_product__r.cel_sub_activity_code__c,
                        recordtypeid,
                        cel_product__c,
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
                        cel_ccare_claim_closing_date__c,
                        cel_ccare_spare_part_origin__c,
                        (SELECT id, subject, cel_Activity_Status__c, cel_claim_status__c FROM tasks WHERE cel_Activity_Status__c = 'TODO' LIMIT 1)
                    FROM case
                    WHERE id IN :mapCaseStatusCotation.keyset()
                ];

                for (Case aCase : Cases) {
                    String initialStatus = aCase.cel_ccare_claim_status__c;
                    if (ExistingApprouved(mapCaseStatusCotation.get(aCase.id)) == 0) {
                        //ASQAssesment --> Repair
                        if (aCase.cel_ccare_request_type__c.equals('RPR')) {
                            CEL_ASQ_TaskMgr.assignToCreator(aCase);
                            aCase.cel_ccare_claim_status__c = 'CLSRC';

                            //Send CCARE email with template B
                            mapEmailTracks.put(aCase.Id, 'B_TEMPLATE_PRICE_CONFIRMATION');
                        } else if (aCase.cel_ccare_request_type__c.equals('SPS')) {
                            //ASQAssesment --> Spare Part
                            if ((aCase.cel_ccare_spare_part_origin__c == 'GBL')) {
                                aCase.cel_ccare_claim_status__c = 'SPUA';
                                CEL_ASQ_TaskMgr.assignClaimToQueue(aCase);
                            } else if ((aCase.cel_ccare_spare_part_origin__c == 'LCL')) {
                                if (CEL_ASQ_TaskMgr.getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c) != null) {
                                    aCase.OwnerId = CEL_ASQ_TaskMgr.getUser(asqManagerMap, aCase.cel_ccare_claim_source_name__c).id;
                                }
                                aCase.cel_ccare_claim_status__c = 'CLSPS';
                            }
                        } else if (aCase.cel_ccare_request_type__c.equals('CNE')) {
                            //ASQAssesment --> Credit Note
                            CEL_ASQ_TaskMgr.assignToCreator(aCase);
                            if (!aCase.cel_ccare_local_destruction__c) {
                                aCase.cel_ccare_claim_status__c = 'CLTBA';
                            } else if (aCase.cel_ccare_local_destruction__c) {
                                aCase.cel_ccare_claim_status__c = 'CNFAA';
                            }
                        }
                    } else if (ExistingApprouved(mapCaseStatusCotation.get(aCase.id)) == 1) {
                        if (
                            (aCase.Origin != null && aCase.Origin.equals('STK')) ||
                            (aCase.cel_ccare_claim_source_Type__c != null &&
                            (aCase.cel_ccare_claim_source_Type__c.equals('Wholesaler') || aCase.cel_ccare_claim_source_Type__c.equals('CSC')))
                        ) {
                            aCase.cel_ccare_claim_status__c = 'CLCCC';
                            aCase.cel_ccare_claim_closing_date__c = date.today();
                        } else if (aCase.cel_ccare_refusal_reason__c != null && aCase.cel_ccare_refusal_reason__c.equals('PIN')) {
                            //Pending information
                            CEL_ASQ_TaskMgr.assignToCreator(aCase);
                            aCase.cel_ccare_claim_status__c = 'CLDTR';
                        } else if (aCase.Origin != null && aCase.Origin.equals('CLI')) {
                            //Client Claim Source
                            CEL_ASQ_TaskMgr.assignToCreator(aCase);
                            aCase.cel_ccare_claim_status__c = 'CLCCD';
                            //Send CCARE email with template F
                            mapEmailTracks.put(aCase.Id, 'F_TEMPLATE_REFUSED_QUOTATION');
                        }
                    } else {
                        System.debug('PAL');
                    }

                    if (initialStatus != aCase.cel_ccare_claim_status__c) {
                        caseToUpdate.add(aCase);
                        if (aCase.cel_ccare_claim_status__c != 'CLCCC') {
                            tasksToInsert.add(CEL_TaskMgr.ClaimTaskCreation(aCase, mapPicklistValues));
                        }
                        CEL_ASQ_TaskMgr_Helper.CloseTask(aCase, taskToUpdate);
                    }
                }
                CEL_AfterSaleEmailRequestHelper.createEmailTracking(mapEmailTracks);
            }

            objectToUpdate.addall(taskToUpdate);
            objectToUpdate.addall(casetoupdate);

            if (objectToUpdate.size() > 0) {
                update objectToUpdate;
            }
            if (tasksToInsert.size() > 0) {
                insert tasksToInsert;
            }
        }
    }
    /**
     * Trigger handle on before insert
     * @param {List<cel_ccare_quotation_status_client__c>} listQuoationStatus
     */
    private static Integer ExistingApprouved(List<cel_ccare_quotation_status_client__c> listQuoationStatus) {
        List<String> quotationClientStatus = new List<String>();
        for (cel_ccare_quotation_status_client__c aCQSC : listQuoationStatus) {
            if (aCQSC.cel_quotation_client_status__c == 'ARD') {
                return 0;
            } else {
                quotationClientStatus.add(aCQSC.cel_quotation_client_status__c);
            }
        }
        if (!quotationClientStatus.contains('PAL')) {
            return 1;
        } else {
            return 2;
        }
    }
}