/**
     * @description       :
     * @author            : Walid GARY
     * @group             :
     * @last modified on  : 24-01-2024
     * @last modified by  : Walid GARY
     * Modifications Log
     * Ver   Date         Author       Modification
     * 1.0   24-01-2024   Walid GARY   Initial Version
     **/
    public class CEL_DUE_Feedback_Service {
        static Map<String, cel_due_survey__mdt> surveysID = CEL_CustomMetadataMgr.getDueMetaFromTemplate();
        static Map<String, cel_transcodification__c> mapCountryCodes = CEL_Utils.getMapCountryCodesTransco();
        /**
         * createEmailTracking : Create email tracking for DUE feedback email
         * @param {Id} Case or transaction ID
         * @param {Id} Store ID
         * @param {Id} Client ID
         * @param {Contact} Contact : to retrieve caseOwner or accountOwner from transaction
         * @param {String} Email tracking template
         * @return {cel_email_tracking__c}
         */
        public static cel_email_tracking__c createEmailTracking(Id sObjectId, Id storeID, id clientID, String template, Id personContactID) {
            cel_email_tracking__c anEmailTrack = new cel_email_tracking__c();
            if (template == CEL_Constants.TEMPLATE_DUE_AFTER_SALES) {
                anEmailTrack.cel_case_id__c = sObjectId;
            } else if (template == CEL_Constants.TEMPLATE_DUE_RETAIL || template == CEL_Constants.TEMPLATE_DUE_REMOTE_PURCHASE) {
                anEmailTrack.cel_transaction_id__c = sObjectId;
            }
            anEmailTrack.cel_store__c = storeID;
            anEmailTrack.cel_account__c = clientID;
            anEmailTrack.cel_contact__c = personContactID;
            anEmailTrack.cel_template__c = template;
            anEmailTrack.RecordTypeId = CEL_Constants.EmailTrackingDUERecordType;
            return anEmailTrack;
        }

        /**
         * Exemple of body when AFTER SALES :
        "survey_id": "147b323a-53bb-45a3-b00f-86f3a765f3be",
        "segments": {
            "store_zone": "MAINLAND CHINA",
            "store_name": "HONG KONG TIMES SQUARE",
            "store_country_code": "CHN",
            "salesforce_custom_1": "a0C3N00000064l6UAA",
            "store_code": "HK008",
            "sa_name": "Mandy CHAN",
            "product_sku": "10G342CAM.04BT",
            "product_reparation_price": 0,
            "product_name": "Round Purse on Strap Triomphe Canvas & Lambskin",
            "product_activity": "1 LEATHER GOODS",
            "customer_segment": null,
            "customer_nationality": null,
            "customer_id": null,
            "customer_fullName": "Walid Gary",
            "customer_firstName": "Walid",
            "customer_email": "walid.gary-ext@celine.fr",
            "customer_civility": null,
            "case_number": "00103803",
            "case_description": "client just said the bag was damaged. waiting on confirmation for a detailed explanation. i see creasing and a scratch.",
            "case_creationDate": "2023-03-27",
            "case_closingDate": "2023-03-27"
        },
        "no_dispatch": true,
        "email": "walid.gary-ext@celine.fr",
        "caseId": "5003N00000DOU17QAH"
        */
        public static String getWSBodyData(cel_email_tracking__c emailTrack, cel_Transaction__c aTrans) {
            if (emailTrack.cel_account__c == null || !surveysID.containsKey(emailTrack.cel_template__c)) {
                return null;
            }
            // Create a JSON object representing your data
            Map<String, Object> emailRequest = new Map<String, Object>();
            Map<String, Object> segments = new Map<String, Object>();
            setGenericSegments(emailRequest, segments, emailTrack);
            if (emailTrack.cel_store__c != null) {
                setSegmentsRelatedToStore(segments, emailTrack);
            }
            if (emailTrack.cel_template__c == CEL_Constants.TEMPLATE_DUE_AFTER_SALES) { 
                setSegmentsRelatedToCase(emailRequest, segments, emailTrack);
            }
            if (
                emailTrack.cel_template__c == CEL_Constants.TEMPLATE_DUE_RETAIL ||
                emailTrack.cel_template__c == CEL_Constants.TEMPLATE_DUE_REMOTE_PURCHASE
            ) {
                setSegmentsRelatedToTransaction(emailRequest, segments, emailTrack, aTrans);
            }
            emailRequest.put('segments', segments);
            return json.serialize(emailRequest);
        }

        public static void setGenericSegments(Map<String, Object> emailRequest, Map<String, Object> segments, cel_email_tracking__c emailTrack) {
            emailRequest.put('template', emailTrack.cel_template__c);
            emailRequest.put('email_tracking_id', emailTrack.Id);
            emailRequest.put('no_dispatch', true);
            emailRequest.put('survey_id', surveysID.get(emailTrack.cel_template__c)?.cel_due_survey_id__c);
            segments.put('customer_civility', emailTrack.cel_account__r.Salutation);
            segments.put('customer_id', emailTrack.cel_account__r.cel_ext_account_id__c);
            segments.put('customer_nationality', emailTrack.cel_account__r.cel_nationality__c);
            segments.put('customer_language', emailTrack.cel_account__r.cel_prefered_communication_language__c);
            segments.put('customer_segment', emailTrack.cel_account__r.cel_segmentation__c);
            segments.put('customer_phone', emailTrack.cel_account__r.PersonMobilePhone);
            if (emailTrack.cel_template__c == CEL_Constants.TEMPLATE_DUE_PROSPECT){
                segments.put('customer_creation_date', emailTrack.cel_account__r.cel_creation_date__c);
            }
        }

        public static void setSegmentsRelatedToCase(Map<String, Object> emailRequest, Map<String, Object> segments, cel_email_tracking__c emailTrack) {
            emailRequest.put('caseId', String.valueOf(emailTrack.cel_case_id__c));
            segments.put('salesforce_custom_0', String.valueOf(emailTrack.cel_case_id__c));
            segments.put('case_number', emailTrack.cel_case_id__r.CaseNumber);
            segments.put('sa_name', emailTrack.cel_case_id__r.CreatedBy.Name);
            segments.put('product_name', emailTrack.cel_case_id__r.cel_ccare_product_name__c);
            segments.put('product_sku', emailTrack.cel_case_id__r.cel_ccare_claim_product_SKU__c);
            segments.put('product_activity', emailTrack.cel_case_id__r.cel_product__r.cel_activity_name__c);
            segments.put('product_reparation_price', emailTrack.cel_case_id__r.cel_ccare_cap_P3_calculated__c);
            segments.put('case_creation_date', emailTrack.cel_case_id__r.CreatedDate.format('yyyy-MM-dd HH:mm'));
            segments.put('case_description', emailTrack.cel_case_id__r.Description);
            segments.put('case_closing_date', emailTrack.cel_case_id__r.cel_ccare_claim_closing_date__c);
            segments.put('customer_email', emailTrack.cel_case_id__r.cel_ccare_client_email__c);
            emailRequest.put('email', emailTrack.cel_case_id__r.cel_ccare_client_email__c);
            segments.put('salesforce_custom_2', String.valueOf(emailTrack.cel_case_id__r.CreatedBy.cel_CEGID_Retail_User_Code__c));
            segments.put('salesforce_custom_4',emailTrack.cel_case_id__r.AccountId);

        }

        public static void setSegmentsRelatedToTransaction(
            Map<String, Object> emailRequest,
            Map<String, Object> segments,
            cel_email_tracking__c emailTrack,
            cel_Transaction__c aTrans
        ) {
            List<String> skus = new List<String>();
            List<String> acts = new List<String>();
            List<String> subActs = new List<String>();
            List<String> names = new List<String>();
            segments.put('sa_name', aTrans.Transactions_Line__r.get(0)?.cel_sale_associate__r?.Name);
            emailRequest.put('transactionId', String.valueOf(emailTrack.cel_transaction_id__c));
            segments.put('salesforce_custom_1', String.valueOf(aTrans.Id));
            segments.put(
                'salesforce_custom_2',
                String.valueOf(aTrans.Transactions_Line__r.get(0)?.cel_sale_associate__r?.cel_ext_sale_associate_code__c)
            );
            segments.put('transaction_purchase_date', aTrans.CreatedDate.format('dd-MM-yyyy hh:mm:ss'));
            // Set the scale to 2 (round to two decimal places)
            Decimal roundedValue = Decimal.valueOf(String.valueOf(aTrans.cel_total_NVLTIC__c)).setScale(2, System.RoundingMode.HALF_UP);
            segments.put('transaction_amount', roundedValue + ' ' + aTrans.cel_locale_currency__c);
            segments.put('transaction_number', aTrans.cel_transaction_number__c);
            segments.put('customer_email', emailTrack.cel_account__r.cel_PersonEmail__c);
            emailRequest.put('email', emailTrack.cel_account__r.cel_PersonEmail__c);
            for (cel_Transaction_Line__c aTransLine : aTrans.Transactions_Line__r) {
                if (!String.isEmpty(aTransLine.cel_id_sku__c)) {
                    skus.add(aTransLine.cel_id_sku__c);
                }
                if (!String.isEmpty(aTransLine.cel_product_activity_name__c)) {
                    acts.add(aTransLine.cel_product_activity_name__c);
                }
                if (aTransLine.cel_Product2Id__c != null && !String.isEmpty(aTransLine.cel_Product2Id__r.cel_sub_activity_name__c)) {
                    subActs.add(aTransLine.cel_Product2Id__r.cel_sub_activity_name__c);
                }
                if (aTransLine.cel_Product2Id__c != null && !String.isEmpty(aTransLine.cel_Product2Id__r.cel_color_gen_name__c)) {
                    names.add(aTransLine.cel_Product2Id__r.cel_color_gen_name__c);
                }
            }
            segments.put('product_sku', String.join(skus, ';'));
            segments.put('product_activity', String.join(acts, ';'));
            segments.put('product_sub_activity', String.join(subActs, ';'));
            segments.put('product_name', String.join(names, ';'));
            if (aTrans.cel_fulfillment_type__c == 'CCOOMN' || aTrans.cel_fulfillment_type__c == 'CCOMIX') {
                segments.put('seamless_store_orders', 'YES');
            } else {
                segments.put('seamless_store_orders', 'NO');
            }
            segments.put('local_tourist', aTrans.cel_customer_local_type__c);
            segments.put('salesforce_custom_4',aTrans.cel_AccountId__c);

        }

        public static void setSegmentsRelatedToStore(Map<String, Object> segments, cel_email_tracking__c emailTrack) {
            segments.put('store_name', emailTrack.cel_store__r.Name);
            segments.put('store_zone', emailTrack.cel_store__r.cel_hierarchy_region__c);
            if (mapCountryCodes.containsKey(emailTrack.cel_store__r.cel_addr_1_country__c)) {
                segments.put('store_country_code', mapCountryCodes.get(emailTrack.cel_store__r.cel_addr_1_country__c).cel_transcodification_label1__c);
                segments.put('store_country_name', mapCountryCodes.get(emailTrack.cel_store__r.cel_addr_1_country__c).Name);
            }
            segments.put('store_code', emailTrack.cel_store__r.cel_store_code_Y2__c);
            //Send again store code in custom segment for gcp & BI
            segments.put('salesforce_custom_3', emailTrack.cel_store__r.cel_store_code_Y2__c);
        }

        public static boolean checkStoreEligibility(String storeCode, String emailTemplate) {
            if (surveysID.containsKey(emailTemplate)) {
                String storeEligible = surveysID.get(emailTemplate).cel_eligible_stores__c;
                if (String.isEmpty(storeEligible) || (!String.isEmpty(storeEligible) && storeEligible.contains(storeCode))) {
                    return true;
                }
            }
            return false;
        }
    }