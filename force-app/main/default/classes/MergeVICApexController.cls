public class MergeVICApexController {

    static List<Account> SlaveAccounts = new List <Account>() ;
    
    
    


   /* @auraenabled
    public static Account getTopClient (String IdSalesForce) {
        Account aAccount = new Account();
        aAccount  = [Select id from account where (id =: IdSalesForce or cel_ext_account_id__c = :IdSalesForce)  and (cel_segmentation__c = 'VIC' or cel_segmentation__c = 'VVIC')  limit 1];
        return aAccount ;

    }*/

    
    @auraenabled
    public static List<Account> FetchClients( String IdSalesForce  ) {
        String idSfc ;
       	List<Account> aAccount  = new list<Account>();
        List<Account> AccountsToProcced = new list<account>();
        List<Account> accounts = new List<Account>();

        if(IdSalesForce.length()>0) {       
            aAccount = [Select id, FirstName, PersonHomePhone,PersonMobilePhone,PersonOtherPhone,cel_segmentation__c, LastName,cel_lastname_2__c,cel_firstname_2__c, cel_optin_sms__c,cel_food_beverage_preferences__c,cel_Gender__c,
                        cel_line_id__c, cel_wechat_id__c, cel_id_check__c,cel_leisure__c,cel_MTO__c,cel_nationality__c,cel_other_phone__c,cel_personal_assistant__c,
                        cel_passeport_number__c,cel_personal_shopper_1__c,cel_personal_shopper_3__c,cel_preferred_appointment_time__c,cel_preferred_brands__c,cel_Preferred_Channel1__c,
                        cel_addr_1_country__c,cel_addr_1_city__c,cel_addr_1_zipcode__c,cel_addr_1_validity__c,cel_addr_1_region__c,cel_addr_1_line_4__c,cel_addr_1_line_3__c,cel_addr_1_line_2__c,cel_addr_1_line_1__c,cel_Preferred_Channel2__c,cel_preferred_contact_method__c,cel_professional_activity__c,cel_Retail_Notes__c,cel_rtw_bottom__c,
                        cel_addr_2_zipcode__c,cel_addr_2_region__c,cel_addr_2_line_3__c,cel_addr_2_line_2__c,cel_addr_2_line_1__c,cel_addr_2_country__c,cel_addr_2_city__c,cel_rtw_bottom_denim__c,cel_rtw_shirt_men__c,cel_rtw_top__c,cel_shoes_size__c,cel_style__c,cel_top_shirt_size__c,cel_trousers_skirt_size__c,
                        cel_potential_master__c,cel_potential_related_master__c,cel_written_language__c,cel_age_range__c,cel_celine_wearing_style__c,cel_Client_Is_Company__c,cel_Client_Signature__c,
                        cel_colourtone__c,cel_comment_pref__c,cel_comment_size_style__c,cel_communication_language__c,cel_company_name__c,cel_discount_comment__c,
                        cel_Discount_Country__c,cel_discount_rate__c,cel_discount_reason__c,cel_distant_sales__c,cel_dress_jacketcoat_size__c,cel_optin_postal_mail__c ,
                        cel_do_not_email__c ,cel_salutation_label__c,PersonDoNotCall,Salutation, cel_nb_transactions_12_months__c,cel_origine__c, createddate, cel_personemail__c,cel_email_2__c,
                        cel_total_sales_12_months__c ,cel_creation_date__c,cel_desactivation_date__c,cel_active_customer__c,PersonContactId,
                        cel_customer_date_of_merge__c,cel_FLEN__c,cel_FLEN_Active__c,cel_passeport_expiry_date__c,cel_ext_account_id__c,cel_merged_slaves_CEGID__c,
                        cel_merged_slaves_salesforce__c,cel_birthdate_day__c , cel_birthdate_month__c , cel_birthdate_year__c ,cel_homephone_validity__c,cel_mobile_validity__c
                        ,cel_otherphone_validity__c,cel_master_account_id__c,cel_homephone_mailable__c,cel_mobile_mailable__c,cel_otherphone_mailable__c  from account where (id =: IdSalesForce or cel_ext_account_id__c = :IdSalesForce)  and (cel_segmentation__c = 'VVIC' or cel_segmentation__c = 'ELITE') and (not cel_customer_store_code_creation__c like 'CN%')  limit 1];
        }
        if(aAccount.size()>0) {
            idSfc = aAccount.get(0).id ;
        }
        if(idSfc!=null && idSfc.length()>0) {
            AccountsToProcced = [Select id, FirstName, PersonHomePhone,PersonMobilePhone,PersonOtherPhone,cel_segmentation__c, LastName,cel_lastname_2__c,cel_firstname_2__c, cel_optin_sms__c,cel_food_beverage_preferences__c,cel_Gender__c,
                                 cel_line_id__c, cel_wechat_id__c, cel_id_check__c,cel_leisure__c,cel_MTO__c,cel_nationality__c,cel_other_phone__c,cel_personal_assistant__c,
                                 cel_passeport_number__c,cel_personal_shopper_1__c,cel_personal_shopper_3__c,cel_preferred_appointment_time__c,cel_preferred_brands__c,cel_Preferred_Channel1__c,
                                 cel_addr_1_country__c,cel_addr_1_city__c,cel_addr_1_zipcode__c,cel_addr_1_validity__c,cel_addr_1_region__c,cel_addr_1_line_4__c,cel_addr_1_line_3__c,cel_addr_1_line_2__c,cel_addr_1_line_1__c,cel_Preferred_Channel2__c,cel_preferred_contact_method__c,cel_professional_activity__c,cel_Retail_Notes__c,cel_rtw_bottom__c,
                                 cel_addr_2_zipcode__c,cel_addr_2_region__c,cel_addr_2_line_3__c,cel_addr_2_line_2__c,cel_addr_2_line_1__c,cel_addr_2_country__c,cel_addr_2_city__c,cel_rtw_bottom_denim__c,cel_rtw_shirt_men__c,cel_rtw_top__c,cel_shoes_size__c,cel_style__c,cel_top_shirt_size__c,cel_trousers_skirt_size__c,
                                 cel_potential_master__c,cel_potential_related_master__c,cel_written_language__c,cel_age_range__c,cel_celine_wearing_style__c,cel_Client_Is_Company__c,cel_Client_Signature__c,
                                 cel_colourtone__c,cel_comment_pref__c,cel_comment_size_style__c,cel_communication_language__c,cel_company_name__c,cel_discount_comment__c,
                                 cel_Discount_Country__c,cel_discount_rate__c,cel_discount_reason__c,cel_distant_sales__c,cel_dress_jacketcoat_size__c,cel_optin_postal_mail__c ,
                                 cel_do_not_email__c ,cel_salutation_label__c,PersonDoNotCall,Salutation, cel_nb_transactions_12_months__c,cel_origine__c, createddate, cel_personemail__c,cel_email_2__c,
                                 cel_total_sales_12_months__c ,cel_creation_date__c,cel_desactivation_date__c,cel_active_customer__c,PersonContactId,
                                 cel_customer_date_of_merge__c,cel_FLEN__c,cel_FLEN_Active__c,cel_passeport_expiry_date__c,cel_ext_account_id__c,cel_merged_slaves_CEGID__c,
                                 cel_merged_slaves_salesforce__c,cel_birthdate_day__c , cel_birthdate_month__c , cel_birthdate_year__c ,cel_homephone_validity__c,cel_mobile_validity__c
                                 ,cel_otherphone_validity__c,cel_master_account_id__c,cel_homephone_mailable__c,cel_mobile_mailable__c,cel_otherphone_mailable__c
                                 from Account where  cel_potential_related_master__c =: idSfc  and recordtype.name = 'Master'
               ];
        
        }
        
        if(AccountsToProcced.size()>0) {
        CompareMasterSlaveAccounts[] AccList = new List<CompareMasterSlaveAccounts>();
         for (Account acc : AccountsToProcced) {

                    if (acc.cel_ext_account_id__c == null) { 
                        acc.cel_ext_account_id__c = ''; 
                    }
                    if (acc.cel_total_sales_12_months__c == null) {
                        acc.cel_total_sales_12_months__c = 0; 
                    }
                    if (acc.cel_nb_transactions_12_months__c == null) {
                        acc.cel_nb_transactions_12_months__c = 0; 
                    }
                    AccList.add(new CompareMasterSlaveAccounts(acc)) ;
                
            }
        Account ConvertedToAccount ;
        String s ;
        AccList.sort();

           
        for (integer i = 0; i < AccList.size(); i++) {
                //Convert Slaves to accounts
                s = JSON.serialize( AccList.get(i) );
                ConvertedToAccount = (Account)JSON.deserialize(s, Account.class);
                Account SlaveAccount = (account) ConvertedToAccount;
               	accounts.add(SlaveAccount);
            //if(i>=1) {
            //    MergeVICApexController.SlaveAccounts.add(SlaveAccount); 
           // }
               
            }
        accounts.add(0, aAccount.get(0));
        }
        
        return accounts ;       
    }
    
    
  
    @auraenabled
    public static void UpdateAccount( String jsonAccount , List<String> AccList ) {
        Account Master = (Account)JSON.deserialize(jsonAccount, Account.class);
        Master.cel_potential_master__c = false ;
        Cel_LookupMerge.LookupMergeFromSlaveToMaster(AccList, Master);
        Update Master ;
    }   
}