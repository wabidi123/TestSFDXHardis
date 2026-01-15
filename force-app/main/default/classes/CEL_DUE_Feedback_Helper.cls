public class CEL_DUE_Feedback_Helper {
    public CEL_DUE_Feedback_Helper() {
    }

    //Create email tracking for retail
    public static void createRetailEmailTracking(Set<cel_Transaction__c> transactions) {
        Set<Id> usersID = new Set<Id>();
        List<cel_email_tracking__c> emailTrakingToInsert = new List<cel_email_tracking__c>();
        for (cel_Transaction__c aTrans : transactions) {
            if (
                !aTrans.cel_is_distant_sale__c &&
                CEL_DUE_Feedback_Service.checkStoreEligibility(aTrans.cel_store__r.cel_store_code_Y2__c, CEL_Constants.TEMPLATE_DUE_RETAIL)
            ) {
                emailTrakingToInsert.add(
                    CEL_DUE_Feedback_Service.createEmailTracking(
                        aTrans.Id,
                        aTrans.cel_store__c,
                        aTrans.cel_AccountId__c,
                        CEL_Constants.TEMPLATE_DUE_RETAIL,
                        aTrans.cel_AccountId__r?.PersonContactId
                    )
                );
            } else if (
                aTrans.cel_is_distant_sale__c &&
                CEL_DUE_Feedback_Service.checkStoreEligibility(aTrans.cel_store__r.cel_store_code_Y2__c, CEL_Constants.TEMPLATE_DUE_REMOTE_PURCHASE)
            ) {
                emailTrakingToInsert.add(
                    CEL_DUE_Feedback_Service.createEmailTracking(
                        aTrans.Id,
                        aTrans.cel_store__c,
                        aTrans.cel_AccountId__c,
                        CEL_Constants.TEMPLATE_DUE_REMOTE_PURCHASE,
                        aTrans.cel_AccountId__r?.PersonContactId
                    )
                );
            }
        }
        if (emailTrakingToInsert.size() > 0) {
            insert emailTrakingToInsert;
        }
    }
    //Create email tracking for ASQ
    public static void createAfterSaleEmailTracking(Set<Case> cases) {
        Set<Id> usersID = new Set<Id>();
        List<cel_email_tracking__c> emailTrakingToInsert = new List<cel_email_tracking__c>();

        for (Case aCase : cases) {
            if (
                CEL_DUE_Feedback_Service.checkStoreEligibility(
                    aCase.cel_ccare_claim_source__r.cel_store_code_Y2__c,
                    CEL_Constants.TEMPLATE_DUE_AFTER_SALES
                )
            ) {
                emailTrakingToInsert.add(
                    CEL_DUE_Feedback_Service.createEmailTracking(
                        aCase.Id,
                        aCase.cel_ccare_claim_source__c,
                        aCase.AccountId,
                        CEL_Constants.TEMPLATE_DUE_AFTER_SALES,
                        aCase.Account?.PersonContactId
                    )
                );
            }
        }
        if (emailTrakingToInsert.size() > 0) {
            insert emailTrakingToInsert;
        }
    }

    @Future(callout=true)
    public static void generateFeedbackExternalAPI(Set<Id> Ids) {
        List<cel_email_tracking__c> newList = [
            SELECT
                Id,
                RecordTypeId,
                cel_error_description__c,
                cel_case_id__c,
                cel_case_id__r.CaseNumber,
                cel_case_id__r.cel_ccare_product_name__c,
                cel_case_id__r.cel_ccare_claim_product_SKU__c,
                cel_case_id__r.cel_product__r.cel_activity_name__c,
                cel_case_id__r.cel_ccare_cap_P3_calculated__c,
                cel_case_id__r.cel_ccare_claim_creation_date__c,
                cel_case_id__r.cel_ccare_claim_closing_date__c,
                cel_case_id__r.cel_ccare_client_email__c,
                cel_transaction_id__c,
                cel_case_id__r.Description,
                cel_case_id__r.CreatedBy.Name,
                cel_case_id__r.CreatedBy.cel_CEGID_Retail_User_Code__c,
                cel_case_id__r.CreatedDate,
                cel_case_id__r.AccountId,
                cel_account__c,
                cel_contact__c,
                cel_contact__r.Name,
                cel_account__r.Salutation,
                cel_account__r.Owner.Name,
                cel_account__r.PersonMobilePhone,
                cel_account__r.cel_prefered_communication_language__c,
                cel_account__r.cel_nationality__c,
                cel_account__r.cel_segmentation__c,
                cel_account__r.cel_ext_account_id__c,
                cel_account__r.cel_PersonEmail__c,
                cel_account__r.cel_creation_date__c,
                cel_store__c,
                cel_store__r.cel_store_code_Y2__c,
                cel_store__r.cel_addr_1_country__c,
                cel_store__r.Name,
                cel_store__r.cel_hierarchy_region__c,
                cel_external_id__c,
                cel_template__c,
                cel_status__c
            FROM cel_email_tracking__c
            WHERE Id IN :ids
        ];
        updateEmailTrackStatus(newList);
    }

    public static void updateEmailTrackStatus(List<cel_email_tracking__c> newList) {
        Set<Id> ids = new Set<Id>();
        cel_Transaction__c aTrans;
        Map<Id, cel_Transaction__c> mapTrans;
        for (cel_email_tracking__c anEmailTrack : newList) {
            if (anEmailTrack.cel_transaction_id__c != null) {
                ids.add(anEmailTrack.cel_transaction_id__c);
            }
        }
        if (ids.size() > 0) {
            mapTrans = new Map<Id, cel_Transaction__c>(
                [
                    SELECT
                        Id,
                        cel_total_NVLTIC__c,
                        cel_transaction_date__c,
                        CreatedDate,
                        cel_transaction_number__c,
                        cel_locale_currency__c,
                        cel_fulfillment_type__c,
                        cel_customer_local_type__c,
                        cel_AccountId__c,
                        (
                            SELECT
                                Id,
                                cel_id_sku__c,
                                cel_product_activity_name__c,
                                cel_Product2Id__r.cel_color_gen_name__c,
                                cel_Product2Id__r.cel_sub_activity_name__c,
                                cel_sale_associate__r.Name,
                                cel_sale_associate__r.cel_ext_sale_associate_code__c
                            FROM Transactions_Line__r
                        )
                    FROM cel_Transaction__c
                    WHERE Id IN :ids
                ]
            );
        }
        for (cel_email_tracking__c anEmailTrack : newList) {
            if (mapTrans != null && mapTrans.containsKey(anEmailTrack.cel_transaction_id__c)) {
                aTrans = mapTrans.get(anEmailTrack.cel_transaction_id__c);
            }
            HttpResponse aResponse = sendEmailTrack(anEmailTrack, aTrans);
            if (aResponse == null) {
                continue;
            } else if (aResponse.getStatusCode() != 200) {
                anEmailTrack.cel_status__c = 'ERROR';
                anEmailTrack.cel_error_description__c = CEL_AfterSaleEmailRequestHelper.getErrorDescription(aResponse);
            }
        }
        update newList;
    }

    public static HttpResponse sendEmailTrack(cel_email_tracking__c emailTrack, cel_Transaction__c aTrans) {
        String anEmailRequest = CEL_DUE_Feedback_Service.getWSBodyData(emailTrack, aTrans);
        if (!FeatureManagement.checkPermission('bypassSendEmailTracking') && anEmailRequest != null) {
            try {
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint(CEL_Constants.dueGenerateFeedbackNamedCredentiel);
                request.setMethod('POST');
                request.setTimeout(50000);
                request.setBody(anEmailRequest);
                return http.send(request);
            } catch (System.CalloutException e) {
                HttpResponse aResponse = new HttpResponse();
                aResponse.setStatusCode(408);
                aResponse.setBody(e.getMessage());
                return aResponse;
            }
        }
        return null;
    }
}