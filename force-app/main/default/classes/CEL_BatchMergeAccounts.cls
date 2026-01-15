/**
 * @description       :
 * @author            : Malek YEDES
 * @group             :
 * @last modified on  : 28-11-2025
 * @last modified by  : Malek YEDES
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   28-11-2025   Malek YEDES   Initial Version
**/
global with sharing class CEL_BatchMergeAccounts implements Database.Batchable<SObject>, Schedulable {
    global CEL_BatchMergeAccounts() {
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT Id, cel_status__c, cel_date_merge__c, cel_account_master__c, cel_account_slave__c
                FROM cel_merge_request__c
                WHERE cel_date_merge__c = NULL AND cel_account_master__c != NULL AND cel_account_slave__c != NULL AND cel_status__c = 'NEW'
            ]
        );
    }
 
    global void execute(Database.BatchableContext BC, List<cel_merge_request__c> scope) {
        Set<Id> allAccIds = new Set<Id>();
        for (cel_merge_request__c req : scope) {
            allAccIds.add(req.cel_account_master__c);
            allAccIds.add(req.cel_account_slave__c);
        }
 
        Map<Id, Account> accMap = getAccounts(allAccIds);
 
        for (cel_merge_request__c req : scope) {
            Account master = accMap.get(req.cel_account_master__c);
            Account slave = accMap.get(req.cel_account_slave__c);
            System.enqueueJob(new CEL_MergeQueueable(req, master, slave));
           
        }
    }
 
    global void finish(Database.BatchableContext BC) {
        System.debug('Batch finished scheduling all merge requests.');
    }
 
    // Schedulable implementation
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new CEL_BatchMergeAccounts(), 1);
    }
 
    global static void scheduleBatch() {
        System.schedule('CEL Merge Accounts Batch', '0 0 1 * * ?', new CEL_BatchMergeAccounts());
    }
 
    private map<id, Account> getAccounts(Set<Id> accIds) {
        Map<Id, Account> mapacct = new Map<Id, Account>(
            [
                SELECT
                    Id,
                    FirstName,
                    LastName,
                    cel_is_eco_guest__c,
                    cel_second_email_optin__c,
                    PersonHomePhone,
                    cel_customer_union_ID__c,
                    cel_kr_connecting_information__c,
                    cel_optin_kakao_alimtalk__c,
                    cel_optin_kakao_friendtalk__c,
                    PersonMobilePhone,
                    PersonOtherPhone,
                    cel_segmentation__c,
                    cel_lastname_2__c,
                    cel_firstname_2__c,
                    cel_optin_sms__c,
                    cel_food_beverage_preferences__c,
                    cel_Gender__c,
                    cel_second_email_validity__c,
                    cel_customer_store_code_creation__c,
                    cel_SA_code_creator__c,
                    cel_line_id__c,
                    cel_kakao_id__c,
                    cel_wechat_id__c,
                    cel_id_check__c,
                    cel_leisure__c,
                    cel_MTO__c,
                    cel_nationality__c,
                    cel_other_phone__c,
                    cel_personal_assistant__c,
                    cel_passeport_number__c,
                    cel_personal_shopper_1__c,
                    cel_personal_shopper_3__c,
                    cel_preferred_appointment_time__c,
                    cel_preferred_brands__c,
                    cel_Preferred_Channel1__c,
                    cel_addr_1_country__c,
                    cel_addr_1_city__c,
                    cel_addr_1_zipcode__c,
                    cel_addr_1_validity__c,
                    cel_addr_1_region__c,
                    cel_addr_1_line_4__c,
                    cel_addr_1_line_3__c,
                    cel_addr_1_line_2__c,
                    cel_addr_1_line_1__c,
                    cel_Preferred_Channel2__c,
                    cel_preferred_contact_method__c,
                    cel_professional_activity__c,
                    cel_Retail_Notes__c,
                    cel_rtw_bottom__c,
                    cel_addr_2_zipcode__c,
                    cel_addr_2_region__c,
                    cel_addr_2_line_3__c,
                    cel_addr_2_line_2__c,
                    cel_addr_2_line_1__c,
                    cel_addr_2_country__c,
                    cel_addr_2_city__c,
                    cel_rtw_bottom_denim__c,
                    cel_rtw_shirt_men__c,
                    cel_rtw_top__c,
                    cel_shoes_size__c,
                    cel_style__c,
                    cel_top_shirt_size__c,
                    cel_trousers_skirt_size__c,
                    cel_addr_3_country__c,
                    cel_addr_3_city__c,
                    cel_addr_3_zipcode__c,
                    cel_addr_3_region__c,
                    cel_addr_3_line_3__c,
                    cel_addr_3_line_2__c,
                    cel_addr_3_line_1__c,
                    cel_potential_master__c,
                    cel_potential_related_master__c,
                    cel_written_language__c,
                    cel_age_range__c,
                    cel_celine_wearing_style__c,
                    cel_Client_Is_Company__c,
                    cel_Client_Signature__c,
                    cel_addr_4_country__c,
                    cel_addr_4_city__c,
                    cel_addr_4_zipcode__c,
                    cel_addr_4_region__c,
                    cel_addr_4_line_3__c,
                    cel_addr_4_line_2__c,
                    cel_addr_4_line_1__c,
                    cel_colourtone__c,
                    cel_comment_pref__c,
                    cel_creation_date__c,
                    cel_comment_size_style__c,
                    cel_communication_language__c,
                    cel_company_name__c,
                    cel_discount_comment__c,
                    cel_Discount_Country__c,
                    cel_discount_rate__c,
                    cel_discount_reason__c,
                    cel_distant_sales__c,
                    cel_dress_jacketcoat_size__c,
                    cel_optin_postal_mail__c,
                    cel_customer_address_4__c,
                    cel_customer_address_3__c,
                    cel_customer_address_2__c,
                    cel_customer_address_1__c,
                    cel_do_not_email__c,
                    cel_salutation_label__c,
                    PersonDoNotCall,
                    Salutation,
                    cel_nb_transactions_12_months__c,
                    cel_origine__c,
                    createddate,
                    cel_personemail__c,
                    cel_email_2__c,
                    cel_total_sales_12_months__c,
                    cel_desactivation_date__c,
                    cel_active_customer__c,
                    PersonContactId,
                    cel_customer_date_of_merge__c,
                    cel_FLEN__c,
                    cel_FLEN_Active__c,
                    cel_passeport_expiry_date__c,
                    cel_ext_account_id__c,
                    cel_merged_slaves_CEGID__c,
                    cel_merged_slaves_salesforce__c,
                    cel_birthdate_day__c,
                    cel_birthdate_month__c,
                    cel_birthdate_year__c,
                    cel_email_validity__c,
                    cel_total_sales_18_months__c,
                    cel_No_transactions_18Months__c,
                    cel_homephone_validity__c,
                    cel_mobile_validity__c,
                    cel_otherphone_validity__c,
                    cel_master_account_id__c,
                    cel_homephone_mailable__c,
                    cel_mobile_mailable__c,
                    cel_otherphone_mailable__c,
                    cel_know_your_client_SA_ID__c,
                    cel_line_id_tha__c,
                    cel_line_channel_id_tha__c,
                    cel_line_follower_tha__c,
                    cel_know_your_client__c,
                    cel_line_channel_id__c,
                    cel_line_retail_id__c,
                    cel_kakao_retail_id__c,
                    cel_top_knitwear__c,
                    cel_belts_size__c,
                    cel_shoes__c,
                    cel_legal_terms_consent__c,
                    cel_mandatory_data_consent__c,
                    cel_optional_data_consent__c,
                    cel_third_party_data_consent__c,
                    cel_overseas_transfer_consent__c,
                    (
                    SELECT Id, WhatId, Cel_do_not_display__c, cel_Customer_Task_Type__c
                    FROM Tasks
                    )
                FROM Account
                WHERE
                    Id IN :accIds
                    AND RecordType.Name = 'master'
                    AND (NOT cel_customer_store_code_creation__c LIKE 'CN%')
                    AND cel_origine__c != '24S'
            ]
        );
        return mapacct;
    }
}