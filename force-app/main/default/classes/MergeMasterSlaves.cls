public class MergeMasterSlaves {
    
    private static Map <Id , Sobject> MasterSlaveToUpdateMap = new Map< Id , Sobject >();
    private static List<String> FieldNamesMergeFromFirstSlave = new list<String> {'cel_kr_connecting_information__c','cel_optin_kakao_alimtalk__c','cel_optin_kakao_friendtalk__c','cel_customer_union_ID__c','cel_food_beverage_preferences__c', 'cel_Gender__c','cel_id_check__c','cel_leisure__c','cel_MTO__c','cel_nationality__c','cel_other_phone__c','cel_personal_assistant__c','cel_personal_shopper_1__c','cel_personal_shopper_3__c','cel_preferred_appointment_time__c','cel_preferred_brands__c','cel_Preferred_Channel1__c','cel_Preferred_Channel2__c','cel_preferred_contact_method__c','cel_professional_activity__c','cel_Retail_Notes__c','cel_rtw_bottom__c','cel_rtw_bottom_denim__c','cel_rtw_shirt_men__c','cel_rtw_top__c','cel_shoes_size__c','cel_style__c','cel_top_shirt_size__c','cel_trousers_skirt_size__c','cel_written_language__c','cel_age_range__c','cel_celine_wearing_style__c','cel_Client_Is_Company__c','cel_Client_Signature__c','cel_colourtone__c','cel_comment_pref__c','cel_comment_size_style__c','cel_communication_language__c','cel_company_name__c','cel_distant_sales__c','cel_dress_jacketcoat_size__c'  ,'cel_salutation_label__c','Salutation','cel_top_knitwear__c', 'cel_belts_size__c', 'cel_shoes__c' };
    private static List<String> FieldSocialCRM = new list<String> {'cel_optin_sms__c','cel_do_not_email__c' ,'cel_optin_postal_mail__c','PersonDoNotCall','cel_second_email_optin__c','cel_legal_terms_consent__c','cel_mandatory_data_consent__c','cel_optional_data_consent__c','cel_third_party_data_consent__c','cel_overseas_transfer_consent__c' };
    private static map< id, Sobject > LookUpListCases = new Map< id, Sobject >(); 
    private static map< id, Sobject > LookUpListFeedbacks = new Map< id, Sobject >(); 
    private static map< id, Sobject > LookUpListTRS = new map< id, Sobject >();
    private static map< id, Sobject > LookUpListEvents = new map< id, Sobject >();
    private static map< id, Sobject > LookUpListVOC = new map< id, Sobject >();
    private static map< id, Sobject > LookUpListTasks = new map< id, Sobject >();
    private static map< id, Sobject > LookUpListCMS = new map< id, Sobject >();
    private static map< id, Sobject > LookUpListCampaigns = new map< id, Sobject >();
    private static map< id, Sobject > LookUpListIMR = new map< id, Sobject >(); 
    private static map< id, Sobject > LookUpListWishlist = new map< id, Sobject >(); 
    private static Id storeRtID = CEL_Constants.storeRtID;    
    private static Id MasterRTD = CEL_Constants.peronAccountRtID;
    private static Id SlaveRTD = CEL_Constants.slavePersonAccountRtID;


      public void MergeMasterSlavesFieldsAndLookup(List<CompareMasterSlaveAccounts> SortedAccounts) {
        List<SObject> WholeListAccountsToUpdate = this.mergeAccount(SortedAccounts);
        if (WholeListAccountsToUpdate.size() > 0) {
            update WholeListAccountsToUpdate;
        }
    }
        
    public List<SObject> mergeAccount(List<CompareMasterSlaveAccounts> SortedAccounts) {
            String MergedSlavesIDsString = '' ;
            String MergedSlavesCegidIDsString = '';
            String CelEmailToAddLately;
            String BirthDateString;
            String PersonEmailToAddLately;
            String PersonOtherPhoneToAddLately;
            String PersonMobilePhoneToAddLately;
            String PersonHomePhoneToAddLately;
            Set<String> BirthdateSet = new Set<String>();
            List<String> EmailsToAddForMasterList = new List<String>();
            List<String> ValidEmailsToAddForMasterList = new List<String>();
            Set<String> EmailsToAddForMaster = new Set<String>();
            Set<String> ValidEmailsToAddForMaster = new Set<String>();
            List <List<String>> FieldListScenarioAddress = DuplicationFieldListScenarioAddress();
            // Fields for duplicates detection
            List< String > FieldListScenario = DuplicationFieldListScenario();
            Set < String > TaskTypes = new Set< String >();
            List <Map<string , Object>> AddressList = new List <Map<string , Object>>();
            List <Map<string , Object>> ValidAddressList = new List <Map<string , Object>>(); 
            List <Sobject> WholeListAccountsToUpdate = new List<Sobject> ();
            List<Account> premiumAccounts = new List<Account>();
            
            //Convert Master1 to account
            String s = JSON.serialize(SortedAccounts[0]);
            SObject ConvertedToAccount = (Account)JSON.deserialize(s, Account.class);
            Account Master1 = (account) ConvertedToAccount;
            Master1.cel_customer_date_of_merge__c = dateTime.now();            
            // Get Master informations
            // get discount
            Decimal discountComp = Master1.cel_discount_rate__c;
            String discountReason = Master1.cel_discount_reason__c;
            String discountCountry = Master1.cel_Discount_Country__c;
            String discountComment = Master1.cel_discount_comment__c;
            
            // Get salesforce and cegid ids from the master
            if (Master1.cel_merged_slaves_salesforce__c != null && Master1.cel_merged_slaves_salesforce__c != '') {
                MergedSlavesIDsString = Master1.cel_merged_slaves_salesforce__c;
            }
            if (Master1.cel_merged_slaves_CEGID__c != null && Master1.cel_merged_slaves_CEGID__c != '') {
                MergedSlavesCegidIDsString = Master1.cel_merged_slaves_CEGID__c;
            }

            // get master email
           	if (Master1.cel_email_validity__c && !String.isEmpty(Master1.cel_PersonEmail__c)) {
                ValidEmailsToAddForMaster.add((string) Master1.get('cel_PersonEmail__c')); 
            } else {
                EmailsToAddForMaster.add((string) Master1.get('cel_PersonEmail__c')) ; 
            }
            if (Master1.cel_second_email_validity__c && !String.isEmpty(Master1.cel_email_2__c)) {
                ValidEmailsToAddForMaster.add((string) Master1.get('cel_email_2__c')); 
            } else {
                EmailsToAddForMaster.add((string) Master1.get('cel_email_2__c')) ; 
            }
            // get master's address
           	for (List<String> AddressBlock : FieldListScenarioAddress) {
                     
                Map<String ,object> AddressFieldValueMap = new Map<String , object>();
                Map<String ,object> AddressFieldValueMapToCompare = new Map<String , object>();
                Map<String ,object> ValidAddressFieldValueMap = new Map<String , object>();
                     Boolean MasterHastheAddressBlock = false;
                     if (CheckAddress( Master1 , AddressBlock )) {
                         MasterHastheAddressBlock = true; 
                     }
                     
                for (String FieldName : AddressBlock) { 
                //Get the Address1 Block from the first Slaves and master if they're valid and put them into a list of maps
                if (FieldName.contains('_addr_1_') && Master1.cel_addr_1_validity__c 
                     && Master1.cel_customer_address_1__c != null) {
                       ValidAddressFieldValueMap.put(FieldName , Master1.get(FieldName));
                       if (FieldName == AddressBlock[ AddressBlock.size()-1 ] && ValidAddressFieldValueMap.size() > 2 && ValidAddressList.size() < 4) { 
                          if (!ValidAddressList.contains( ValidAddressFieldValueMap )) { 
                               ValidAddressList.add(ValidAddressFieldValueMap);
                          }
                       	  ValidAddressFieldValueMap = new Map<String ,object>();
                        }
                                    
				//If next slave has the address block and it's not a valid address1 block
                 } else if ((MasterHastheAddressBlock && !FieldName.contains('_addr_1_')) 
                                       || (MasterHastheAddressBlock && FieldName.contains('_addr_1_') && Master1.cel_customer_address_1__c != null)
                                       || (MasterHastheAddressBlock && FieldName.contains('_addr_2_') && Master1.cel_customer_address_2__c != null)
                                       || (MasterHastheAddressBlock && FieldName.contains('_addr_3_') && Master1.cel_customer_address_3__c != null)
                                       || (MasterHastheAddressBlock && FieldName.contains('_addr_4_') && Master1.cel_customer_address_4__c != null)) {
                                
                  	//get slave address and add it to map 
                  	AddressFieldValueMapToCompare.put(FieldName.replace('addr_2','addr_1').replace('addr_3','addr_1').replace('addr_4','addr_1'), Master1.get(FieldName));
                  	AddressFieldValueMap.put(FieldName , Master1.get(FieldName));
                    //If we are at the end of the list block we add the block address to the list          
                    if (FieldName == AddressBlock[ AddressBlock.size()-1 ] && AddressFieldValueMap.size() > 2 && AddressList.size() < 4) { 
                       if (!AddressList.contains( AddressFieldValueMap ) && !ValidAddressList.contains(AddressFieldValueMapToCompare)) {
                            AddressList.add(AddressFieldValueMap);
                       }
                       AddressFieldValueMap = new Map <String , object>();
                       AddressFieldValueMapToCompare = new Map <String , object>();
                      }
                   }
     
               } 
                    	
            }// End of Address Merge loop
            
            integer addrCount = 0;
            
            for (integer i = 1; i < SortedAccounts.size(); i++) {
                Boolean VICExists = false; 
                //Convert Slaves to accounts
                s = JSON.serialize( SortedAccounts.get(i) );
                ConvertedToAccount = (Account)JSON.deserialize(s, Account.class);
                ((account) ConvertedToAccount).Slave_or_Master__c = 'Master';
                Account SlaveAccount = (account) ConvertedToAccount;
                if (Master1.cel_is_eco_guest__c){
                    if (!SlaveAccount.cel_is_eco_guest__c){
                        Master1.cel_is_eco_guest__c = false;
                    }
                }    
                else {
                    SlaveAccount.cel_is_eco_guest__c = false ;
                }
             if (SlaveAccount.cel_segmentation__c == 'VIC' || SlaveAccount.cel_segmentation__c == 'VVIC' || SlaveAccount.cel_segmentation__c == 'ELITE') {
                 premiumAccounts.add(SlaveAccount);
             } else {
                       
              	 // Merge Salesforce Ids in master
                 if (SlaveAccount.cel_merged_slaves_salesforce__c != null && SlaveAccount.cel_merged_slaves_salesforce__c != '' 
                     && !MergedSlavesIDsString.contains((string) SlaveAccount.cel_merged_slaves_salesforce__c) && SlaveAccount.id != Master1.id) {
                     MergedSlavesIDsString += (string) SlaveAccount.cel_merged_slaves_salesforce__c+';' ; 
                 }
                 
                 if (!MergedSlavesIDsString.contains((string) SlaveAccount.id) && SlaveAccount.id != Master1.id) {
                     MergedSlavesIDsString += (string) SlaveAccount.id + ';'; 
                 }
                 if (MergedSlavesIDsString.contains((string) SlaveAccount.id)) {
                     SlaveAccount.cel_master_account_id__c = Master1.id; 
                 }
                 
               // Merge Cegid Ids in master  
                 if (SlaveAccount.cel_ext_account_id__c != null) {
                     if (SlaveAccount.cel_ext_account_id__c != '' && !MergedSlavesCegidIDsString.contains((string) SlaveAccount.cel_ext_account_id__c) && SlaveAccount.id != Master1.id) {
                         MergedSlavesCegidIDsString += SlaveAccount.cel_ext_account_id__c + ';'; 
                     }
                 }
                 if (SlaveAccount.id != Master1.id && SlaveAccount.cel_merged_slaves_CEGID__c != null 
                     && SlaveAccount.cel_merged_slaves_CEGID__c != '' && !MergedSlavesCegidIDsString.contains((string) SlaveAccount.cel_merged_slaves_CEGID__c)) {
                     MergedSlavesCegidIDsString += SlaveAccount.cel_merged_slaves_CEGID__c + ';';
                 }              
                 
             // Put date of merge
             	SlaveAccount.cel_customer_date_of_merge__c =  dateTime.now();
                SlaveAccount.cel_desactivation_date__c = Date.today();
            
              // Merge Social CRM field
              if (SlaveAccount.cel_origine__c == 'WCS' && Master1.cel_origine__c != 'WSC' ) {
                  for (String FieldName : FieldSocialCRM) {
						Master1.put(FieldName , SlaveAccount.get(FieldName)); 
                  }

              }
              
             // Merge fields to the master from highest ranked slave
                 for (String FieldName : FieldNamesMergeFromFirstSlave) {
                     if ((Master1.get(FieldName) == null || Master1.get(FieldName) == False) && SlaveAccount.get(FieldName) != null) {
                         Master1.put(FieldName , SlaveAccount.get(FieldName)); 
                     } 
                 }
                 
                 
             // Creation date
                 if (SlaveAccount.cel_creation_date__c < Master1.cel_creation_date__c) {
                     Master1.cel_creation_date__c = SlaveAccount.cel_creation_date__c;
                     Master1.cel_SA_code_creator__c = SlaveAccount.cel_SA_code_creator__c;
                     Master1.cel_origine__c = SlaveAccount.cel_origine__c;
                     Master1.cel_customer_store_code_creation__c = SlaveAccount.cel_customer_store_code_creation__c;
                 }
                 
             // Merge / Comparing discount
                 if (discountComp == null || (SlaveAccount.cel_discount_rate__c != null && SlaveAccount.cel_discount_rate__c > discountComp)) {
                     discountComp = SlaveAccount.cel_discount_rate__c;
                     discountReason = SlaveAccount.cel_discount_reason__c;
            		 discountCountry = SlaveAccount.cel_Discount_Country__c;
            		 discountComment = SlaveAccount.cel_discount_comment__c;
                 }
 
             // Merge Flen Fields LineId WechatID and FNinter LNinter FNlocal LNlocal
             
                 if (Master1.get('cel_line_id__c') == null && SlaveAccount.get('cel_line_id__c') != null) {
                     Master1.cel_line_id__c = SlaveAccount.cel_line_id__c; 
                 }
                 if (Master1.get('cel_line_channel_id__c') == null && SlaveAccount.get('cel_line_channel_id__c') != null) {
                    Master1.cel_line_channel_id__c = SlaveAccount.cel_line_channel_id__c; 
                 }
                 if (Master1.get('cel_kakao_retail_id__c') == null && SlaveAccount.get('cel_kakao_retail_id__c') != null) {
                    Master1.cel_kakao_retail_id__c = SlaveAccount.cel_kakao_retail_id__c;
                 }
                 if (Master1.get('cel_line_retail_id__c') == null && SlaveAccount.get('cel_line_retail_id__c') != null) {
                    Master1.cel_line_retail_id__c = SlaveAccount.cel_line_retail_id__c; 
                 }
                 if (Master1.get('cel_kakao_id__c') == null && SlaveAccount.get('cel_kakao_id__c') != null) {
                    Master1.cel_kakao_id__c = SlaveAccount.cel_kakao_id__c; 
                 }
                 if (Master1.get('cel_wechat_id__c') == null && SlaveAccount.get('cel_wechat_id__c') != null) {
                     Master1.cel_wechat_id__c = SlaveAccount.cel_wechat_id__c;  
                 }
                 if (Master1.get('cel_FLEN__c') == null && SlaveAccount.get('cel_FLEN__c') != null) {
                     Master1.cel_FLEN__c = SlaveAccount.cel_FLEN__c; 
                     Master1.cel_FLEN_Active__c = SlaveAccount.cel_FLEN_Active__c; 
                 }
                 if (Master1.get('cel_firstname_2__c') == null && SlaveAccount.get('cel_firstname_2__c') != null) {
                     Master1.cel_firstname_2__c = SlaveAccount.cel_firstname_2__c; 
                 }
                 if (Master1.get('cel_lastname_2__c') == null && SlaveAccount.get('cel_lastname_2__c') != null) {
                     Master1.cel_lastname_2__c = SlaveAccount.cel_lastname_2__c; 
                 }
                 if (Master1.get('cel_firstname_local_2__c') == null && SlaveAccount.get('cel_firstname_local_2__c') != null) {
                     Master1.cel_firstname_local_2__c = SlaveAccount.cel_firstname_local_2__c; 
                 }
                 if (Master1.get('cel_lastname_local_2__c') == null && SlaveAccount.get('cel_lastname_local_2__c') != null) {
                     Master1.cel_lastname_local_2__c = SlaveAccount.cel_lastname_local_2__c; 
                 }
                if (Master1.get('cel_line_id_tha__c') == null && SlaveAccount.get('cel_line_id_tha__c') != null) {
                   Master1.cel_line_id_tha__c = SlaveAccount.cel_line_id_tha__c; 
                }
                if (Master1.get('cel_line_channel_id_tha__c') == null && SlaveAccount.get('cel_line_channel_id_tha__c') != null) {
                    Master1.cel_line_channel_id_tha__c = SlaveAccount.cel_line_channel_id_tha__c; 
                }
                if (Master1.get('cel_line_id_twn__c') == null && SlaveAccount.get('cel_line_id_twn__c') != null) {
                   Master1.cel_line_id_twn__c = SlaveAccount.cel_line_id_twn__c; 
                }
                if (Master1.get('cel_line_channel_id_twn__c') == null && SlaveAccount.get('cel_line_channel_id_twn__c') != null) {
                    Master1.cel_line_channel_id_twn__c = SlaveAccount.cel_line_channel_id_twn__c; 
                }

                 // Merge know your client
            if (Master1.cel_know_your_client_SA_ID__c == null && SlaveAccount.cel_know_your_client_SA_ID__c != null) {
                Master1.cel_know_your_client_SA_ID__c = SlaveAccount.cel_know_your_client_SA_ID__c; 
                SlaveAccount.cel_know_your_client_SA_ID__c = null;
            }  
            if ( !Master1.cel_know_your_client__c && SlaveAccount.cel_know_your_client__c) {
                Master1.cel_know_your_client__c = SlaveAccount.cel_know_your_client__c; 
                SlaveAccount.cel_know_your_client__c = false;
            } 
                 
             // RecordType and cel_active_customer__c to false for slave 
                // if( SlaveAccount.cel_merged_slaves_salesforce__c == '' || SlaveAccount.cel_merged_slaves_salesforce__c == null || SlaveAccount.Slave_or_Master__c != 'Master 2' ){
                 if (SlaveAccount.id != Master1.id && !VICExists) {
                     SlaveAccount.RecordTypeId = SlaveRTD;
                 }
				 
             // Merge the address
                 for (List<String> AddressBlock : FieldListScenarioAddress) {
                     
                     Map< String , object > AddressFieldValueMap = new Map< String , object >();
                     Map< String , object > AddressFieldValueMapToCompare = new Map< String , object >();
                     Map< String , object > ValidAddressFieldValueMap = new Map< String , object >();
                     boolean toAdd = true;
                     
                     Boolean SlaveHastheAddressBlock = false;
                     if (CheckAddress( SlaveAccount , AddressBlock )) {
                         SlaveHastheAddressBlock = true; 
                     }
                     
                        for (String FieldName : AddressBlock) { 
                            //Get the Address1 Block from the first Slaves and master if they're valid and put them into a list of maps
                            if (FieldName.contains('_addr_1_') && SlaveAccount.cel_addr_1_validity__c 
                                && SlaveAccount.cel_customer_address_1__c != null) {
                                    ValidAddressFieldValueMap.put(FieldName , SlaveAccount.get( FieldName ));
                                    if (FieldName == AddressBlock[ AddressBlock.size()-1 ] && ValidAddressFieldValueMap.size() > 2 && ValidAddressList.size() < 4) { 
                                        if ( !ValidAddressList.contains( ValidAddressFieldValueMap ) ) { 
                                            ValidAddressList.add( ValidAddressFieldValueMap );
                                        }
                                        ValidAddressFieldValueMap = new Map< String , object >();
                               		}
                                    
							//If next slave has the address block and it's not a valid address1 block
                            } else if ((SlaveHastheAddressBlock && !FieldName.contains('_addr_1_')) 
                                       || (SlaveHastheAddressBlock && FieldName.contains('_addr_1_') && SlaveAccount.cel_customer_address_1__c != null)
                                       || (SlaveHastheAddressBlock && FieldName.contains('_addr_2_') && SlaveAccount.cel_customer_address_2__c != null)
                                       || (SlaveHastheAddressBlock && FieldName.contains('_addr_3_') && SlaveAccount.cel_customer_address_3__c != null)
                                       || (SlaveHastheAddressBlock && FieldName.contains('_addr_4_') && SlaveAccount.cel_customer_address_4__c != null)) {
                                
                               //get slave address and add it to map 
                               AddressFieldValueMapToCompare.put(FieldName.replace('addr_2','addr_1').replace('addr_3','addr_1').replace('addr_4','addr_1'), SlaveAccount.get( FieldName ));
                                    
                               //If we are at the end of the list block we add the block address to the list
                               AddressFieldValueMap.put(FieldName , SlaveAccount.get( FieldName ));             
                               
                               if (FieldName == AddressBlock[ AddressBlock.size()-1 ] && AddressFieldValueMap.size() > 2 && AddressList.size() < 4) { 
                                   if (!AddressList.contains( AddressFieldValueMap ) && !ValidAddressList.contains( AddressFieldValueMapToCompare )) {
                                       if (AddressList.size() > 0) {
                                           for (Map <String , object> address : AddressList) {
                                               if (address.values().contains(SlaveAccount.get( FieldName ))) {
                                                   toAdd = false;
                                                   break;
                                               }
                                           }
                                       }
                                       if (toAdd) {
                                          AddressList.add( AddressFieldValueMap );
                                       }
                                   }
                                   AddressFieldValueMap = new Map< String , object >();
                                   AddressFieldValueMapToCompare = new Map< String , object >();
                               }
                            }
     
                         } 
                    	
                 }// End of Address Merge loop
             
             // Merge Cel_Email and PersonEmail
				
                 if (SlaveAccount.cel_email_validity__c && SlaveAccount.get( 'cel_PersonEmail__c' ) != null && ValidEmailsToAddForMaster.size() < 2) {
                     ValidEmailsToAddForMaster.add((string) SlaveAccount.get('cel_PersonEmail__c')); 
                 }
                 
                 if (SlaveAccount.cel_second_email_validity__c && SlaveAccount.get( 'cel_email_2__c' ) != null && ValidEmailsToAddForMaster.size() < 2) {
                     ValidEmailsToAddForMaster.add((string) SlaveAccount.get('cel_email_2__c')); 
                 }
                 
             	 if (!SlaveAccount.cel_email_validity__c && SlaveAccount.get( 'cel_PersonEmail__c' ) != null && EmailsToAddForMaster.size() < 2) {
                     EmailsToAddForMaster.add( (string) SlaveAccount.get('cel_PersonEmail__c')) ; 
                 }
                 if (!SlaveAccount.cel_second_email_validity__c && SlaveAccount.get( 'cel_email_2__c' ) != null && EmailsToAddForMaster.size() < 2) {
                     EmailsToAddForMaster.add((string) SlaveAccount.get('cel_email_2__c')) ; 
                 }
             
             // Merge BirthDate
             	
			 if ((SlaveAccount.get('cel_birthdate_day__c') != null && SlaveAccount.get( 'cel_birthdate_month__c' ) != null && SlaveAccount.get( 'cel_birthdate_year__c' ) != null) 
                && (SlaveAccount.get('cel_birthdate_day__c') != 0 && SlaveAccount.get( 'cel_birthdate_month__c' ) != 0 && SlaveAccount.get( 'cel_birthdate_year__c' ) != 0)) {  
                   
                BirthDateString = String.ValueOf( SlaveAccount.get( 'cel_birthdate_day__c' ) ) +';'+ String.ValueOf( SlaveAccount.get( 'cel_birthdate_month__c' ) ) +';'+ String.ValueOf(SlaveAccount.get( 'cel_birthdate_year__c' ) );
                BirthdateSet.add( BirthDateString ); 
             }   
                   
             // Merge Mobile other and home phones

				if (Master1.PersonHomePhone == null && String.isEmpty(Master1.PersonHomePhone) 
                    && SlaveAccount.PersonHomePhone != null && !String.isEmpty(SlaveAccount.PersonHomePhone)) {
                   	Master1.put('PersonHomePhone' , SlaveAccount.get( 'PersonHomePhone' ) ) ;
                    // Master1.cel_homephone_validity__c= true;
                    Master1.put('cel_homephone_mailable__c' , SlaveAccount.get( 'cel_homephone_mailable__c' ) ); 
                    Master1.get('PersonHomePhone');
                }
             	
                if (Master1.PersonMobilePhone == null && String.isEmpty(Master1.PersonMobilePhone) 
                    && SlaveAccount.PersonMobilePhone != null && !String.isEmpty(SlaveAccount.PersonMobilePhone)) {
                    Master1.put('PersonMobilePhone' , SlaveAccount.get('PersonMobilePhone')) ;
                    // Master1.cel_mobile_validity__c= true;
                    Master1.put('cel_mobile_mailable__c' ,SlaveAccount.get('cel_mobile_mailable__c')); 
                }
				if (Master1.PersonOtherPhone == null && String.isEmpty(Master1.PersonOtherPhone) 
                    && SlaveAccount.PersonOtherPhone != null && !String.isEmpty(SlaveAccount.PersonOtherPhone)) {
                    Master1.put('PersonOtherPhone' , SlaveAccount.get('PersonOtherPhone' ));
                    // Master1.cel_otherphone_validity__c= true;
                    Master1.put('cel_otherphone_mailable__c' , SlaveAccount.get('cel_otherphone_mailable__c')); 
                }
				if (SlaveAccount.PersonHomePhone != null && Master1.PersonHomePhone == null &&  PersonHomePhoneToAddLately == null) {
                    PersonHomePhoneToAddLately = (string) SlaveAccount.get('PersonHomePhone'); 
                }
				if (SlaveAccount.PersonMobilePhone != null && Master1.PersonMobilePhone == null &&  PersonMobilePhoneToAddLately == null) {
                    PersonMobilePhoneToAddLately = (string) SlaveAccount.get('PersonMobilePhone'); 
                }
				if (SlaveAccount.PersonOtherPhone != null && Master1.PersonOtherPhone == null &&  PersonOtherPhoneToAddLately == null) {
                    PersonOtherPhoneToAddLately = (string) SlaveAccount.get( 'PersonOtherPhone' );
                }

             // Merge Passeport expiry date and number
                 
                 if (SlaveAccount.get('cel_passeport_number__c') != null &&  SlaveAccount.get('cel_passeport_expiry_date__c') != null 
                     && (Master1.get('cel_passeport_number__c') == null || Master1.get('cel_passeport_expiry_date__c') == null )) {
                     Master1.cel_passeport_number__c = SlaveAccount.cel_passeport_number__c; 
                     Master1.cel_passeport_expiry_date__c = SlaveAccount.cel_passeport_expiry_date__c; 
                 }
                   
             // Merge Tasks
             	
                    for (Task TaskToMerge : SlaveAccount.Tasks) {
                        if (Master1.Tasks.size() > 0) {
                                for ( Task MasterTask : Master1.Tasks ) {
                                	TaskTypes.add( MasterTask.cel_Customer_Task_Type__c );
                                    if ( !TaskTypes.contains( TaskToMerge.cel_Customer_Task_Type__c ) ) {
                                        TaskTypes.add( MasterTask.cel_Customer_Task_Type__c );
                                        LookUpListTasks.put( TaskToMerge.id,  new task (WhatID  = Master1.id ,Cel_do_not_display__c = True ,id = TaskToMerge.id));
                                    }
                            }
                        } else {
                            if (TaskTypes.size() == 0) {
                                TaskTypes.add(TaskToMerge.cel_Customer_Task_Type__c);
                                LookUpListTasks.put(TaskToMerge.id , new task (WhatID  = Master1.id , Cel_do_not_display__c = True , id = TaskToMerge.id));
                            }
                            if (!TaskTypes.contains(TaskToMerge.cel_Customer_Task_Type__c)) {
                                TaskTypes.add( TaskToMerge.cel_Customer_Task_Type__c );
                                LookUpListTasks.put(TaskToMerge.id , new task (WhatID  = Master1.id , Cel_do_not_display__c = True , id = TaskToMerge.id));
                            }        
                        }
                   } 

                Id slavePersonId = SlaveAccount.PersonContactId;
                Id slaveId = SlaveAccount.id;
                // Merge Transactions
                for (cel_Transaction__c TransactionToMerge : [
                    SELECT id, cel_AccountId__c
                    FROM cel_Transaction__c
                    WHERE cel_AccountId__c = :slaveId
                ]) {
                    LookUpListTRS.put(TransactionToMerge.id, new cel_Transaction__c(cel_AccountId__c = Master1.id, id = TransactionToMerge.id));
                }

                // Merge VOC
                for (cel_VOC_Feedback__c VOCFeedbackToMerge : [
                    SELECT id, cel_customer__c
                    FROM cel_VOC_Feedback__c
                    WHERE cel_customer__c = :slaveId
                ]) {
                    LookUpListVOC.put(VOCFeedbackToMerge.id, new cel_VOC_Feedback__c(cel_customer__c = Master1.id, id = VOCFeedbackToMerge.id));
                }

                // Merge Case
                for (Case CaseToMerge : [SELECT id, AccountId FROM case WHERE AccountId = :slaveId AND Owner.isActive = true ]) {
                    LookUpListCases.put(CaseToMerge.id, new case(AccountId = Master1.id, id = CaseToMerge.id));
                }

                // Merge DUE feedbacks
                for (due__Diduenjoy_Feedback__c aFeedback : [SELECT id FROM due__Diduenjoy_Feedback__c WHERE due__Account__c = :slaveId]) {
                    LookUpListFeedbacks.put(aFeedback.id, new due__Diduenjoy_Feedback__c(due__Account__c = Master1.id, id = aFeedback.id));
                }

                // Merge Events
                for (Event EventToMerge : [SELECT id FROM Event WHERE WhatId = :slaveId]) {
                    LookUpListEvents.put(EventToMerge.id, new Event(WhatId = Master1.id, id = EventToMerge.id));
                }

                // Merge Campaign Member Status
                for (cel_Campaign_Member_Status__c CompaignToMerge : [
                    SELECT id
                    FROM cel_Campaign_Member_Status__c
                    WHERE cel_Member_Name__c = :slaveId
                ]) {
                    LookUpListCMS.put(
                        CompaignToMerge.id,
                        new cel_Campaign_Member_Status__c(
                            cel_Member_Name__c = Master1.id,
                            id = CompaignToMerge.id,
                            cel_Contact__c = Master1.PersonContactId
                        )
                    );
                }

                // Merge Clienteling_Actions_History__c from Campaign
                for (Campaign CompaignToMerge : [SELECT id FROM Campaign WHERE Clienteling_Actions_History__c = :slaveId]) {
                    LookUpListCampaigns.put(CompaignToMerge.id, new Campaign(Clienteling_Actions_History__c = Master1.id, id = CompaignToMerge.id));
                }

                // Merge SFMC et4ae5__IndividualEmailResults__c
                for (et4ae5__IndividualEmailResult__c IMRToMerge : [
                    SELECT id, et4ae5__Contact__c
                    FROM et4ae5__IndividualEmailResult__c
                    WHERE et4ae5__Contact__c = :slavePersonId
                ]) {
                    LookUpListIMR.put(
                        IMRToMerge.id,
                        new et4ae5__IndividualEmailResult__c(et4ae5__Contact__c = Master1.PersonContactId, id = IMRToMerge.id)
                    );
                }
                // Merge wishlist
                for (cel_wishlist__c wishlistToMerge : [SELECT id FROM cel_wishlist__c WHERE cel_customer__c = :slaveId]) {
                    LookUpListWishlist.put(wishlistToMerge.id, new cel_wishlist__c(cel_customer__c = Master1.id, id = wishlistToMerge.id));
                }

                // Add Slaves to list for update
                if (SlaveAccount.id != Master1.id) {
                    MasterSlaveToUpdateMap.put(SlaveAccount.Id, SlaveAccount);
                }
            }
        } //End of Sorted Slaves loop

         //****** Merge for Master1*******//
         // Salesforce slaves Ids in Master1
         MergedSlavesIDsString = MergedSlavesIDsString.replace(';;', ';');
         MergedSlavesCegidIDsString = MergedSlavesCegidIDsString.replace(';;', ';');
         Master1.cel_merged_slaves_salesforce__c = MergedSlavesIDsString;
         Master1.cel_merged_slaves_CEGID__c = MergedSlavesCegidIDsString;
         // Merge discount 
         Master1.cel_discount_rate__c = discountComp;
         Master1.cel_discount_reason__c = discountReason;
         Master1.cel_Discount_Country__c = discountCountry;
         Master1.cel_discount_comment__c = discountComment;
            
         MergeAddressForMaster (Master1 , ValidAddressList , AddressList , FieldListScenarioAddress);
            
            // Set premium account with their similar account
            if (premiumAccounts != null && premiumAccounts.size() == 1) {
                    Master1.cel_potential_related_master__c = premiumAccounts.get(0).Id;
                    Master1.cel_potential_duplicates_identified__c = true;
                    premiumAccounts.get(0).cel_potential_master__c = true;
                    premiumAccounts.get(0).cel_potential_duplicates_identified__c = true;
                    MasterSlaveToUpdateMap.put(premiumAccounts.get(0).Id , premiumAccounts.get(0));
            } else if (premiumAccounts.size() != null && premiumAccounts.size() > 1) {
                premiumAccounts.get(0).cel_potential_master__c = true;
                premiumAccounts.get(0).cel_potential_duplicates_identified__c = true;
                MasterSlaveToUpdateMap.put(premiumAccounts.get(0).Id , premiumAccounts.get(0));
                for (integer i = 1; i < premiumAccounts.size() - 1; i++) {
                    premiumAccounts.get(i).cel_potential_duplicates_identified__c = true;
                    premiumAccounts.get(i).cel_potential_master__c = true;
                    premiumAccounts.get(i).cel_potential_related_master__c = premiumAccounts.get(0).Id;
                    MasterSlaveToUpdateMap.put(premiumAccounts.get(i).Id , premiumAccounts.get(i));
                }
            }
            
         // Phones
         if (Master1.get('PersonHomePhone') == null) {Master1.put('PersonHomePhone' , PersonHomePhoneToAddLately);}
         if (Master1.get('PersonMobilePhone') == null) {Master1.put('PersonMobilePhone' , PersonMobilePhoneToAddLately);}
         if (Master1.get('PersonOtherPhone') == null) {Master1.put('PersonOtherPhone' , PersonOtherPhoneToAddLately);}
         // Email2 PersonEmail if no valid one
         ValidEmailsToAddForMaster.remove(null);
         ValidEmailsToAddForMasterList.addAll( ValidEmailsToAddForMaster );
         EmailsToAddForMaster.remove(null);
         EmailsToAddForMasterList.addAll( EmailsToAddForMaster );

         if (ValidEmailsToAddForMasterList.size() == 1) {
             Master1.cel_email_validity__c = true; 
             Master1.cel_PersonEmail__c = ValidEmailsToAddForMasterList[0];
         } 
         if (ValidEmailsToAddForMasterList.size() == 2) {
             Master1.cel_email_validity__c = true; 
             Master1.cel_second_email_validity__c = true;
             Master1.cel_PersonEmail__c = ValidEmailsToAddForMasterList[0];
             Master1.cel_email_2__c = ValidEmailsToAddForMasterList[1]; 
         } 
         if (ValidEmailsToAddForMasterList.size() == 1 && EmailsToAddForMasterList.size() > 0) {
             Master1.cel_email_validity__c = true; 
             Master1.cel_PersonEmail__c = ValidEmailsToAddForMasterList[0];
             if (EmailsToAddForMasterList[0] != ValidEmailsToAddForMasterList[0]) {
                 Master1.cel_email_2__c = EmailsToAddForMasterList[0];
             } 
         } 
         if ((ValidEmailsToAddForMasterList == null || ValidEmailsToAddForMasterList.size() == 0) && EmailsToAddForMasterList.size() == 2) {
             Master1.cel_PersonEmail__c = EmailsToAddForMasterList[0];
             Master1.cel_email_2__c = EmailsToAddForMasterList[1];
         } 
         if ((ValidEmailsToAddForMasterList == null || ValidEmailsToAddForMasterList.size() == 0) && EmailsToAddForMasterList.size() == 1) {
             Master1.cel_PersonEmail__c = EmailsToAddForMasterList[0]; 
         } 
         
         //Merge Birthdate
         MergeBirthDate(Master1 , BirthdateSet);
         // Modify Recordtype and Active to true
          Master1.RecordTypeId = MasterRTD;

            
          //Master1.cel_active_customer__c = True;
         //**********************************//
                     
         if ((Master1.cel_segmentation__c != 'VIC' && Master1.cel_segmentation__c != 'VVIC' && Master1.cel_segmentation__c != 'ELITE')) {
             MasterSlaveToUpdateMap.put( Master1.Id , Master1 );
             
         }
         
        if (MasterSlaveToUpdateMap.size() > 0) {
            WholeListAccountsToUpdate.addAll(MasterSlaveToUpdateMap.values());
        }    
        if (LookUpListCases.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListCases.values());
        }
        if (LookUpListFeedbacks.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListFeedbacks.values());
        }
        if (LookUpListTRS.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListTRS.values() );
        }
        if (LookUpListEvents.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListEvents.values());
        }
        if (LookUpListVOC.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListVOC.values() );
        }
        if (LookUpListTasks.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListTasks.values() );
        }
        if (LookUpListCMS.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListCMS.values() );
        }
        if (LookUpListCampaigns.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListCampaigns.values());
        }
        if (LookUpListIMR.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListIMR.values());
        }
        if (LookUpListWishlist.size() > 0) {
            WholeListAccountsToUpdate.addAll(LookUpListWishlist.values());
        }

        return WholeListAccountsToUpdate ;
                            
    }
    
    
    //Check if Slave has this block of address
    Public static Boolean CheckAddress( Account MasterOrSlave , List<String> AddressBlock ){
        
        for (String FieldName : AddressBlock) {
            if (MasterOrSlave.get(FieldName) != null && MasterOrSlave.get( FieldName ) != '') {
                return true; 
            }
        }
        return false;
    }
    
    //Merge addresses to the master
    Public static void MergeAddressForMaster( Account Master1 , List <Map<string , Object>> ValidAddressList, List <Map<string , Object>> AddressList , List<List<String>> FieldListScenarioAddress) {
        
        Integer IndexForAddressBlock = 0;
        //If there is 4 valid address1 blocks
        if (ValidAddressList.size() >= 4) {
            
            for (Map<string , Object> FieldValueMap : ValidAddressList) {
                
                IndexForAddressBlock = ValidAddressList.indexOf(FieldValueMap);
                AddAddressToMaster(FieldValueMap , Master1 , FieldListScenarioAddress , IndexForAddressBlock , 'ALL');
                Master1.cel_addr_1_validity__c = True;
                
            }   
            
            //If there is no valid address1 blocks 
        } else if (ValidAddressList.size() == 0 && AddressList.size() > 0) {
            
            for(Map<string , Object> FieldValueMap : AddressList) {
                
                IndexForAddressBlock = AddressList.indexOf(FieldValueMap);
                AddAddressToMaster(FieldValueMap , Master1 , FieldListScenarioAddress , IndexForAddressBlock , 'ALL');
                
            }   
            
            //If there is less than 4 valid address1 blocks   
        } else {
            
            if (ValidAddressList.size() > 0) {
                for(Map<string , Object> FieldValueMap : ValidAddressList) {
                    
                    IndexForAddressBlock = ValidAddressList.indexOf(FieldValueMap);
                    AddAddressToMaster(FieldValueMap , Master1 , FieldListScenarioAddress , IndexForAddressBlock , 'ValidAddressFirst');
                    // Master1.cel_addr_1_validity__c = True;
                    
                } 
            }

            if (AddressList.size() > 0) {
                integer i=0;
                
                for(Map<string , Object> FieldValueMap : AddressList) {
                    integer MasterAddressBlockToEdit = ValidAddressList.size() + i;
                    if (MasterAddressBlockToEdit < 4) {
                        AddOtherAddressToMaster(MasterAddressBlockToEdit, FieldValueMap , Master1 , FieldListScenarioAddress);
                        i++;
                    }
                }
            }
        }
    }
    
    //Add other addresses after adding the valid ones to the master
    Public Static void AddOtherAddressToMaster (Integer AddressBlockToEdit, Map<string , Object> FieldValueMap , Account Master1 , List<List<String>>  FieldListScenarioAddress) {
        
        List<String> AddressBlock = new List<String>();
        List<String> AddressFieldCategories = new List<String>{ 'zipcode', 'country' , 'city' , 'region', 'line_3' , 'line_2' , 'line_1' } ;
            //FieldValueMap is the address block to put in master
            for( String FieldNameForAddress : FieldValueMap.KeySet() ) {
                
                //AddressBlock is the address block fields names to modify for the master1
                AddressBlock = FieldListScenarioAddress.get(AddressBlockToEdit)  ;//1  2
                for (String FieldName : AddressBlock) {
                    for (String FieldCategory : AddressFieldCategories) { 
                        if (FieldName.contains(FieldCategory) && FieldNameForAddress.contains(FieldCategory)) {
                            Master1.put(FieldName , FieldValueMap.get(FieldNameForAddress)) ;
                        }
                    }
                }
            }
    }
    
    //Merge BirthDate to master if it's unique
    Public static void MergeBirthDate( Account Master1 , Set< String > BirthdateSet ) {
        
        List< String > BirthdateList = new List< String >(); 
        BirthdateList.addAll( BirthdateSet );
        if (BirthdateSet.size() == 1 ) { 
            
            Master1.cel_birthdate_day__c = Integer.valueOf( BirthdateList[0].split(';')[0] );
            Master1.cel_birthdate_month__c = Integer.valueOf( BirthdateList[0].split(';')[1] );
            Master1.cel_birthdate_year__c = Integer.valueOf( BirthdateList[0].split(';')[2] );
            
        } else if (BirthdateSet.size() > 1)  { 
            
            Master1.cel_birthdate_day__c = 0;
            Master1.cel_birthdate_month__c = 0;
            Master1.cel_birthdate_year__c = 0;
        }
        
    }
    
    //Get address Block into the master
    Public Static void AddAddressToMaster (Map<string , Object> FieldValueMap , Account Master1 , List<List<String>>  FieldListScenarioAddress , Integer IndexForAddressBlock , String MergeType ){
        
        List<String> AddressBlock = new List<String>();
        List<String> AddressFieldCategories = new List<String>{ 'zipcode', 'country' , 'city' , 'region', 'line_3' , 'line_2' , 'line_1' } ;
            //All the addresses to add to the master are valid addresses1 blocks
            if (MergeType == 'ALL') {
                
                //FieldValueMap is the address block to put in master
                for (String FieldNameForAddress : FieldValueMap.KeySet()) {
                    //AddressBlock is the address block fields names
                    AddressBlock = FieldListScenarioAddress.get(IndexForAddressBlock)  ;
                    
                    for (String FieldName : AddressBlock) {
                        for (String FieldCategory : AddressFieldCategories) { 
                            if (FieldName.contains(FieldCategory) && FieldNameForAddress.contains(FieldCategory)) {
                                Master1.put(FieldName , FieldValueMap.get(FieldNameForAddress ));
                            }
                        }
                    }
                }
                
                //The addresses to add to the master are valid addresses1 blocks and other addresses from highest ranked slaves   
            } else if (MergeType == 'ValidAddressFirst') {
                
                //FieldValueMap is the address block to put in master
                for (String FieldNameForAddress : FieldValueMap.KeySet()) {
                    //AddressBlock is the address block fields names
                    AddressBlock = FieldListScenarioAddress.get(IndexForAddressBlock)  ;
                    
                    for (String FieldName : AddressBlock) {
                        for( String FieldCategory : AddressFieldCategories ) { 
                            if (FieldName.contains(FieldCategory) && FieldNameForAddress.contains(FieldCategory)) {
                                Master1.put(FieldName , FieldValueMap.get(FieldNameForAddress));
                            }
                        }
                        
                    }
                    
                }
                
            }

    }
    
    public static List< List<string> > DuplicationFieldListScenarioAddress() {
        
        List<String> FieldListScenarioAddress1 = new List<String>();
        List<String> FieldListScenarioAddress2 = new List<String>();
        List<String> FieldListScenarioAddress3 = new List<String>();
        List<String> FieldListScenarioAddress4 = new List<String>();
        List<List<string>> FieldListScenarioAddress = new List< List<string> >();
        //Address scenario
        FieldListScenarioAddress1.add('cel_addr_1_line_1__c');
        FieldListScenarioAddress1.add('cel_addr_1_line_2__c');
        FieldListScenarioAddress1.add('cel_addr_1_line_3__c');
        FieldListScenarioAddress1.add('cel_addr_1_zipcode__c');
        FieldListScenarioAddress1.add('cel_addr_1_country__c');
        FieldListScenarioAddress1.add('cel_addr_1_city__c');
        FieldListScenarioAddress1.add('cel_addr_1_region__c');

        FieldListScenarioAddress.add( FieldListScenarioAddress1 );
        
        FieldListScenarioAddress2.add('cel_addr_2_line_1__c');
        FieldListScenarioAddress2.add('cel_addr_2_line_2__c');
        FieldListScenarioAddress2.add('cel_addr_2_line_3__c');
        FieldListScenarioAddress2.add('cel_addr_2_zipcode__c');
        FieldListScenarioAddress2.add('cel_addr_2_country__c');
        FieldListScenarioAddress2.add('cel_addr_2_city__c');
        FieldListScenarioAddress2.add('cel_addr_2_region__c');
        
        FieldListScenarioAddress.add( FieldListScenarioAddress2 );
        
        FieldListScenarioAddress3.add('cel_addr_3_line_1__c');
        FieldListScenarioAddress3.add('cel_addr_3_line_2__c');
        FieldListScenarioAddress3.add('cel_addr_3_line_3__c');
        FieldListScenarioAddress3.add('cel_addr_3_zipcode__c');
        FieldListScenarioAddress3.add('cel_addr_3_country__c');
        FieldListScenarioAddress3.add('cel_addr_3_city__c');
        FieldListScenarioAddress3.add('cel_addr_3_region__c');
        
        FieldListScenarioAddress.add( FieldListScenarioAddress3 );
        
        FieldListScenarioAddress4.add('cel_addr_4_line_1__c');
        FieldListScenarioAddress4.add('cel_addr_4_line_2__c');
        FieldListScenarioAddress4.add('cel_addr_4_line_3__c');
        FieldListScenarioAddress4.add('cel_addr_4_zipcode__c');
        FieldListScenarioAddress4.add('cel_addr_4_country__c');
        FieldListScenarioAddress4.add('cel_addr_4_city__c');
        FieldListScenarioAddress4.add('cel_addr_4_region__c');
        
        FieldListScenarioAddress.add( FieldListScenarioAddress4 );
        
        return FieldListScenarioAddress;
    }
    
    public static List<string> DuplicationFieldListScenario() {
        
        List<string> FieldListScenario = new List<string> ();
        //Address In scenario
        FieldListScenario.add('cel_addr_1_line_1__c');
        FieldListScenario.add('cel_addr_1_line_2__c');
        FieldListScenario.add('cel_addr_1_line_3__c');
        FieldListScenario.add('cel_addr_1_zipcode__c');
        FieldListScenario.add('cel_addr_1_country__c');
        FieldListScenario.add('cel_addr_1_city__c');
        FieldListScenario.add('cel_addr_1_region__c');
        
        FieldListScenario.add('cel_addr_2_line_1__c');
        FieldListScenario.add('cel_addr_2_line_2__c');
        FieldListScenario.add('cel_addr_2_line_3__c');
        FieldListScenario.add('cel_addr_2_zipcode__c');
        FieldListScenario.add('cel_addr_2_country__c');
        FieldListScenario.add('cel_addr_2_city__c');
        FieldListScenario.add('cel_addr_2_region__c');
        
        FieldListScenario.add('cel_addr_3_line_1__c');
        FieldListScenario.add('cel_addr_3_line_2__c');
        FieldListScenario.add('cel_addr_3_line_3__c');
        FieldListScenario.add('cel_addr_3_zipcode__c');
        FieldListScenario.add('cel_addr_3_country__c');
        FieldListScenario.add('cel_addr_3_city__c');
        FieldListScenario.add('cel_addr_3_region__c');
        
        FieldListScenario.add('cel_addr_4_line_1__c');
        FieldListScenario.add('cel_addr_4_line_2__c');
        FieldListScenario.add('cel_addr_4_line_3__c');
        FieldListScenario.add('cel_addr_4_zipcode__c');
        FieldListScenario.add('cel_addr_4_country__c');
        FieldListScenario.add('cel_addr_4_city__c');
        FieldListScenario.add('cel_addr_4_region__c');
        
        //we chat ID scenario
        FieldListScenario.add('cel_wechat_id__c');
        
        //Passport Number scenario
        FieldListScenario.add('cel_passeport_number__c');
        
        //PersonMobilePhone scenario
        FieldListScenario.add('PersonMobilePhone');
        
        //PersonHomePhone scenario
        FieldListScenario.add('PersonHomePhone');
        
        //cel_email_2__c scenario
        FieldListScenario.add('cel_email_2__c');
        
        //cel_PersonEmail__c scenario
        FieldListScenario.add('cel_PersonEmail__c');
        
        
        //cel_line_id__c scenario
        FieldListScenario.add('cel_line_id__c');
        
        //PersonOtherPhone scenario
        FieldListScenario.add('PersonOtherPhone');
        
        return FieldListScenario;
    }	
    
    public static void mergeConsentments (Account Master1, Account SlaveAccount){
        Master1.cel_privacy_policy_consent__c = SlaveAccount.cel_privacy_policy_consent__c;
        Master1.cel_third_party_data_transfer_consent__c = SlaveAccount.cel_third_party_data_transfer_consent__c;
        Master1.cel_cross_border_data_transfer_consent__c = SlaveAccount.cel_cross_border_data_transfer_consent__c;
    }
    
}