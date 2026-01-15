public class ObjectUtilDuplicated {
	
    private static  Map < Id , Sobject > MasterSlaveToUpdateMap = new Map< Id , Sobject >();
    private static List< String > NamesList = new List< String > {'firstname','lastname','cel_lastname_2__c','cel_firstname_2__c'};
    private static List<String> FieldNamesMergeFromFirstSlave = new list<String> { 'cel_optin_sms__c','cel_food_beverage_preferences__c','cel_Gender__c','cel_id_check__c','cel_leisure__c','cel_MTO__c','cel_nationality__c','cel_other_phone__c','cel_personal_assistant__c','cel_personal_shopper_1__c','cel_personal_shopper_3__c','cel_preferred_appointment_time__c','cel_preferred_brands__c','cel_Preferred_Channel1__c','cel_Preferred_Channel2__c','cel_preferred_contact_method__c','cel_professional_activity__c','cel_Retail_Notes__c','cel_rtw_bottom__c','cel_rtw_bottom_denim__c','cel_rtw_shirt_men__c','cel_rtw_top__c','cel_shoes_size__c','cel_style__c','cel_top_shirt_size__c','cel_trousers_skirt_size__c','cel_written_language__c','cel_age_range__c','cel_celine_wearing_style__c','cel_Client_Is_Company__c','cel_Client_Signature__c','cel_colourtone__c','cel_comment_pref__c','cel_comment_size_style__c','cel_communication_language__c','cel_company_name__c','cel_discount_comment__c','cel_Discount_Country__c','cel_discount_rate__c','cel_discount_reason__c','cel_distant_sales__c','cel_dress_jacketcoat_size__c','cel_optin_postal_mail__c' ,'cel_do_not_email__c' ,'cel_salutation_label__c','PersonDoNotCall','Salutation' };
    private static List<String> NeededFieldsForMerge = new list<String>  {'cel_nb_transactions_12_months__c','cel_origine__c', 'createddate', 'Trace_Similarity__c','cel_desactivation_date__c','cel_active_customer__c','PersonContactId','cel_customer_date_of_merge__c','(select id,Clienteling_Actions_History__c from Campaigns__r)' ,'(select id,cel_Member_Name__c from Campaign_Member_Statuses__r)','(select id, WhatId from Events)','( select id from due__Diduenjoy_Feedbacks__r )','( select id,AccountId from cases )','(select id from VOC_Feedback_Customer__r)','(select id from Transactions1__r)','(select id,whatid,Cel_do_not_display__c,cel_Customer_Task_Type__c from Tasks)','cel_FLEN__c','cel_FLEN_Active__c','cel_passeport_expiry_date__c','cel_ext_account_id__c','cel_merged_slaves_CEGID__c','cel_merged_slaves_salesforce__c','cel_birthdate_day__c' , 'cel_birthdate_month__c' , 'cel_birthdate_year__c' ,'cel_homephone_validity__c','cel_mobile_validity__c','cel_otherphone_validity__c','cel_master_account_id__c','cel_homephone_mailable__c','cel_mobile_mailable__c','cel_otherphone_mailable__c' };
    private static Id storeRtID = CEL_Constants.storeRtID;    
    private static Id MasterRTD = CEL_Constants.peronAccountRtID;
    private static Id SlaveRTD = CEL_Constants.slavePersonAccountRtID;
    private static List< Sobject > SlavesToDelete = new List < Sobject >(); 
    public static Boolean runUpdateOnce = False;
    public static Boolean TransactionTriggerFired = False;
    public static Boolean UpdateComingFromInsert = False;
    private static List< Sobject > LookUpListCases = new List< Sobject >(); 
    private static List< Sobject > LookUpListTRS = new List< Sobject >();
    private static List< Sobject > LookUpListEvents = new List< Sobject >();
    private static List< Sobject > LookUpListVOC = new List< Sobject >();
    private static List< Sobject > LookUpListTasks = new List< Sobject >();
    private static List< Sobject > LookUpListCMS = new List< Sobject >();
    private static List< Sobject > LookUpListCampaigns = new List< Sobject >();
    
   //Trigger part 
   
   //Map {phone : ..... , email : .... , }
   public static  Map< string, set<string> > GetMapOfValues( List<String> FieldList , List<Sobject> RecordsToFetchDuplicated) {
        
        Map< string, set<string> > MapFieldListValues = new Map< string, set<string> >();
        for (String FieldName : FieldList){
            
            Set<String> ListValues = new Set<String> ();
            MapFieldListValues.put( FieldName , new Set<String> () );
            
            for ( Sobject record : RecordsToFetchDuplicated ){
                
                if( (string) record.get(FieldName) != null && ((string) record.get(FieldName)).tolowercase() != 'unknown' ){ ListValues.add( '\'' +  String.escapeSingleQuotes( (String) record.get(FieldName) )+'\'' ); }
                
            }
            
            if( !ListValues.isEmpty() ) { MapFieldListValues.get(FieldName).addAll( ListValues ); } else { MapFieldListValues.remove(FieldName); }
        }
        return MapFieldListValues;
        
    }
    
    // Convert Map values into a string avoiding address fields
   public static  String MapValuesToString( List< List<String> > FieldListScenarioAddress , List<String> FieldList , Map<string,object> RecordsToFetchDuplicated) {
 
      String StringAddress = '';
      for ( List<string>  ListAddress :FieldListScenarioAddress ){ StringAddress += String.join( (Iterable< string >) ListAddress , ',' ); }	
      
		String ValuesIntoString = ','; 
        for( String key :  FieldList ){
            
            if( RecordsToFetchDuplicated.get( key ) != null && !StringAddress.contains( key ) ) { 
               
                   if( !ValuesIntoString.contains( (string) RecordsToFetchDuplicated.get( key ) ) ) { ValuesIntoString +=  RecordsToFetchDuplicated.get( key ) + ',' ;}
            } 
            
        } 
        
        return ValuesIntoString;
        
    }
    // Get String containing all the values for addresses list , [...],[...],[...],---[...],[...],[...],---
    public static  String MapValuesAddressToString( List< List<String> > FieldList , Map<string,object> RecordsToFetchDuplicated) {
 
		String ValuesForAddressListIntoString ='';
        for( List<string> AddressList : FieldList ){
            
            Boolean ZipcodeExist = false;
            Boolean CountrycodeExist = false;
            String ValuesIntoString = '';
            AddressList.sort();
            
                for( String AddressField :  AddressList ){
                
                    if( RecordsToFetchDuplicated.get( AddressField ) != null  ) { 
                        
                        if( AddressField.contains('_zipcode__c') ) { ZipcodeExist=true; }
                        if( AddressField.contains('_country__c') ) { CountrycodeExist=true; }
                        ValuesIntoString +=  RecordsToFetchDuplicated.get( AddressField ) + ',' ;
                    } 
            
        	} 
            
            if( ZipcodeExist && CountrycodeExist ){ ValuesForAddressListIntoString += ValuesIntoString+'---';}
            
        }
        
        return ValuesForAddressListIntoString;
        
    }
    
  
  
    public static  String ListToString( List<String> FieldList , Map<string,object> RecordsToFetchDuplicated) {
 
		String ValuesIntoString = ''; 
        for( String key :  FieldList ){
            
            if( RecordsToFetchDuplicated.get( key ) != null ) { ValuesIntoString +=  RecordsToFetchDuplicated.get( key ) + ',' ;} 
            
        } 
        
        return ValuesIntoString;
        
    }
    
  
  public static String DynamicQueryForDuplicatesWithFirstNameLastName( List<String> FieldList , Map< string, set<string> > MapFieldListValues , List< List<string> > FieldListScenarioAddress ) {
       
      Set<string> ListOFLinesAddedInQuery = new Set<string>();   
      Boolean AddListFirstTime = false;   
      String query = 'select id , RecordTypeId, RecordType.Name , cel_segmentation__c, Slave_or_Master__c, cel_total_sales_12_months__c,cel_creation_date__c , cel_email_validity__c  , cel_Similar_to_id__c, Similar_Address__c ,cel_addr_1_validity__c,';
      query += String.join(FieldNamesMergeFromFirstSlave, ',') + ',';
      query += String.join(NeededFieldsForMerge, ',') + ',';
         query += 'SlaveMaster_Similar_Vlues__c , cel_firstname_local_2__c , cel_lastname_local_2__c , ' + String.join(FieldList, ',') + ' from Account WHERE RecordTypeId = \''+ MasterRTD +'\' AND ' ; // where RecordTypeId = \''+ MasterRTD +'\' AND
        // where ( FirstName IN  (...)  AND  LastName  IN (...) ) AND ( phone in() or email in() or ... )
         if ( MapFieldListValues.get('cel_firstname_2__c') != null && MapFieldListValues.get('cel_lastname_2__c') != null ){
              
              query += '( ( ( FirstName IN ('+ String.join( (Iterable<string>) (MapFieldListValues.get('FirstName') ) , ',')  +') AND  LastName IN ('+ String.join( (Iterable<string>)  MapFieldListValues.get('LastName') , ',')  +') ) OR ( LastName IN ('+ String.join( (Iterable<string>) (MapFieldListValues.get('FirstName') ) , ',')  +') AND  FirstName IN ('+ String.join( (Iterable<string>)  MapFieldListValues.get('LastName') , ',')  +') )  )  ';
              query += ' OR ( ( cel_firstname_2__c IN ('+ String.join( (Iterable<string>) (MapFieldListValues.get('cel_firstname_2__c') ) , ',')  +') AND  cel_lastname_2__c IN ('+ String.join( (Iterable<string>)  MapFieldListValues.get('cel_lastname_2__c') , ',')  +') ) OR ( cel_lastname_2__c IN ('+ String.join( (Iterable<string>) (MapFieldListValues.get('cel_firstname_2__c') ) , ',')  +') AND  cel_firstname_2__c IN ('+ String.join( (Iterable<string>)  MapFieldListValues.get('cel_lastname_2__c') , ',')  +') )  )  )';
              query += ' AND ( '; 
             
         } else {
             query += '(  ( FirstName IN ('+ String.join( (Iterable<string>) (MapFieldListValues.get('FirstName') ) , ',')  +') AND  LastName IN ('+ String.join( (Iterable<string>)  MapFieldListValues.get('LastName') , ',')  +') ) OR ';
          	 query += '( LastName IN ('+ String.join( (Iterable<string>) (MapFieldListValues.get('FirstName') ) , ',')  +') AND  FirstName IN ('+ String.join( (Iterable<string>)  MapFieldListValues.get('LastName') , ',')  +') )  ) AND ( ';
             
         }
         	 //Cross comparison for address
             for (String fieldName : FieldList ){
                 if ( fieldName.contains('addr') && fieldName.contains( 'line_' ) && !ListOFLinesAddedInQuery.contains( fieldName ) ){
                   
                     //exp: line_1__c	
                     ListOFLinesAddedInQuery.add( fieldName );
                     if( MapFieldListValues.get(fieldName) != null ){ query +='  ' + 'cel_addr_1_'+ fieldName.substring( 11, fieldName.length() ) +' IN ('+ String.join( (Iterable<string>) MapFieldListValues.get(fieldName)  , ',')  +')  OR ';  }   
					 if( MapFieldListValues.get(fieldName) != null ){ query +='  ' + 'cel_addr_2_'+ fieldName.substring( 11, fieldName.length() ) +' IN ('+ String.join( (Iterable<string>) MapFieldListValues.get(fieldName)  , ',')  +')  OR ';  }   
					 if( MapFieldListValues.get(fieldName) != null ){ query +='  ' + 'cel_addr_3_'+ fieldName.substring( 11, fieldName.length() ) +' IN ('+ String.join( (Iterable<string>) MapFieldListValues.get(fieldName)  , ',')  +')  OR ';  }   
					 if( MapFieldListValues.get(fieldName) != null ){ query +='  ' + 'cel_addr_4_'+ fieldName.substring( 11, fieldName.length() ) +' IN ('+ String.join( (Iterable<string>) MapFieldListValues.get(fieldName)  , ',')  +')  OR ';  }   
					 
                 }
                 
                 else if( MapFieldListValues.get(fieldName) != null /*&& !NamesList.contains( fieldName.toLowerCase() )*/ ){ query +='  ' + fieldName +' IN ('+ String.join( (Iterable<string>) MapFieldListValues.get(fieldName)  , ',')  +')  OR ';  }   
                    
            }
         
        query = query.removeEnd(' OR ') + '  )';
       
        return query.replace('{','(').replace('}',')') +' LIMIT 1000 ' ;
    }
    
  public static String DynamicQueryForSlavesAccounts( List<String> FieldList ) {
        
          String query = 'select id , Name , RecordTypeId, RecordType.Name , cel_segmentation__c, Slave_or_Master__c, cel_total_sales_12_months__c, cel_creation_date__c , cel_email_validity__c , cel_Similar_to_id__c, Similar_Address__c ,cel_addr_1_validity__c,';
          query += String.join(FieldNamesMergeFromFirstSlave, ',') + ',';
          query += 'SlaveMaster_Similar_Vlues__c , cel_firstname_local_2__c , cel_lastname_local_2__c , ' + String.join(FieldList, ',') + ' from Account WHERE RecordTypeId = \''+ SlaveRTD +'\' ' ; 
           
       if( !Test.isRunningTest() ){ return query.replace('{','(').replace('}',')') ; } else { return query.replace('{','(').replace('}',')')+' LIMIT 100' ; }
    }
    
    
    
     public static string ReturnSimilartRecordIDScopeAndTriggerNew( Account acct ,  List<account> scope ){
        
         String ValidSimilarID;
         Boolean FirstTime = true;
         for( account acctScope : scope ){
           
             if( (acctScope.SlaveMaster_Similar_Vlues__c != '' && acct.SlaveMaster_Similar_Vlues__c != '' && acctScope.SlaveMaster_Similar_Vlues__c != ',' && acct.SlaveMaster_Similar_Vlues__c != ',' ) || (acctScope.Similar_Address__c != '' && acct.Similar_Address__c != '' && acctScope.Similar_Address__c != null && acct.Similar_Address__c != null )  ) {
             
             
                 // Firstname and lastname international exist
                 if( acct.cel_firstname_2__c != null && acctScope.cel_firstname_2__c != null && acct.cel_lastname_2__c != null && acctScope.cel_lastname_2__c != null )  
                 {		
                        if(
                            ( acct.id != acctScope.id  )
                            &&
                           ( 
                             CompareSimilarities( acct.SlaveMaster_Similar_Vlues__c , acctScope.SlaveMaster_Similar_Vlues__c.Split(',') )  
                                ||
                             CompareStringAddressSimilarities( acct.Similar_Address__c.toLowerCase()  , acctScope.Similar_Address__c.toLowerCase().Split('---') ) 
                           )
                            && 
                            ( 
                             (acct.FirstName.toLowerCase() == acctScope.FirstName.toLowerCase() && acct.LastName.toLowerCase() == acctScope.LastName.toLowerCase()) 
                                ||
                             ( acct.FirstName.toLowerCase() == acctScope.LastName.toLowerCase() && acct.LastName.toLowerCase() == acctScope.FirstName.toLowerCase())
                                ||
                             ( acct.cel_firstname_2__c.toLowerCase() == acctScope.cel_firstname_2__c.toLowerCase() && acct.cel_lastname_2__c.toLowerCase() == acctScope.cel_lastname_2__c.toLowerCase()) 
                                ||
                             ( acct.cel_firstname_2__c.toLowerCase() == acctScope.cel_lastname_2__c.toLowerCase() && acct.cel_lastname_2__c.toLowerCase() == acctScope.cel_firstname_2__c.toLowerCase()) 
                            )
                          ) {		
                              if( CompareSimilarities( acct.SlaveMaster_Similar_Vlues__c , acctScope.SlaveMaster_Similar_Vlues__c.Split(',') ) ){ acct.Trace_Similarity__c =  acct.Trace_Similarity__c + ' Similarity '+acct.SlaveMaster_Similar_Vlues__c+' SimilarTo ' +acctScope.SlaveMaster_Similar_Vlues__c; }	  
                              if( CompareStringAddressSimilarities( acct.Similar_Address__c.toLowerCase()  , acctScope.Similar_Address__c.toLowerCase().Split('---') ) ){ acct.Trace_Similarity__c = acct.Trace_Similarity__c + ' Similarity address '+acct.Similar_Address__c+' SimilarToADDRR ' +acctScope.Similar_Address__c; }	  
                              
                                  if( FirstTime &&  acctScope.cel_Similar_to_id__c != null ) { ValidSimilarID = acctScope.cel_Similar_to_id__c ; FirstTime = false; } 
                                  acctScope.cel_Similar_to_id__c = ValidSimilarID;
                            }
                    //Simple firstname and lastname comparison 
                 } else {

                          if( 
                              ( acct.id != acctScope.id  )
                              &&
                             ( 
                             CompareSimilarities( acct.SlaveMaster_Similar_Vlues__c , acctScope.SlaveMaster_Similar_Vlues__c.Split(',') )  
                                ||
                             CompareStringAddressSimilarities( acct.Similar_Address__c.toLowerCase() , acctScope.Similar_Address__c.toLowerCase().Split('---') ) 
                             ) 
                            && 
                            ( 
                             (acct.FirstName.toLowerCase() == acctScope.FirstName.toLowerCase() && acct.LastName.toLowerCase() == acctScope.LastName.toLowerCase()) 
                                ||
                             ( acct.FirstName.toLowerCase() == acctScope.LastName.toLowerCase() && acct.LastName.toLowerCase() == acctScope.FirstName.toLowerCase())
                            )
                          ) 
                          {
                              if( CompareSimilarities( acct.SlaveMaster_Similar_Vlues__c , acctScope.SlaveMaster_Similar_Vlues__c.Split(',') ) ){ acct.Trace_Similarity__c =  acct.Trace_Similarity__c + ' Similarity '+acct.SlaveMaster_Similar_Vlues__c+' SimilarTo ' +acctScope.SlaveMaster_Similar_Vlues__c; }	  
                              if( CompareStringAddressSimilarities( acct.Similar_Address__c.toLowerCase()  , acctScope.Similar_Address__c.toLowerCase().Split('---') ) ){ acct.Trace_Similarity__c = acct.Trace_Similarity__c + ' Similarity address '+acct.Similar_Address__c+' SimilarToADDRR ' +acctScope.Similar_Address__c; }	  
                              
                                  if( FirstTime &&  acctScope.cel_Similar_to_id__c != null ) {ValidSimilarID = acctScope.cel_Similar_to_id__c ; FirstTime = false;} 
                                  acctScope.cel_Similar_to_id__c = ValidSimilarID;
                              
                            }
                    
                     
                    }
                 
             }
              if ( acctScope.cel_Similar_to_id__c == null ){ acctScope.cel_Similar_to_id__c = acctScope.id; }
             
             
              
         }
           
         return ValidSimilarID;
        
    }
    
    //compare similar values except address
    public static Boolean CompareSimilarities( String AccountSimilarity , List<String> NewInsertedRecordSimilaritySplit ){
       
         if( AccountSimilarity != ',' && AccountSimilarity != null && AccountSimilarity != '' ) {
            AccountSimilarity.replaceAll(',,',',');
            for(string SimilarValue : NewInsertedRecordSimilaritySplit ){
           
           if ( SimilarValue != null && SimilarValue != '' && NewInsertedRecordSimilaritySplit != null && !NewInsertedRecordSimilaritySplit.isEmpty() ) {
               
                if( (  AccountSimilarity.toLowerCase().contains( ','+ SimilarValue.toLowerCase() + ',' ) ) ) {
                    	return true; 
                     } 
           		//if( (  AccountSimilarity.toLowerCase().contains( SimilarValue.toLowerCase() + ',' ) ) ) {  return true;  } 
               
           		}
           
        	}
            
        } 
       
        return false;
    }
    
    //compare similar values for address
    public static Boolean CompareStringAddressSimilarities( String AccountSimilarityAddress , List<String> NewInsertedRecordSimilaritySplit ){
        
        for( String ValuesForCurrentAddressList : NewInsertedRecordSimilaritySplit ) {
            
            if( ValuesForCurrentAddressList != null && ValuesForCurrentAddressList != '' && NewInsertedRecordSimilaritySplit != null && AccountSimilarityAddress != null && NewInsertedRecordSimilaritySplit.size() > 0 && AccountSimilarityAddress != '' ){
                
                 if( AccountSimilarityAddress!= null && AccountSimilarityAddress.toLowerCase().contains( ValuesForCurrentAddressList.toLowerCase() ) ) { 
                	return true ;
            	}
                
            } 
        
        }
      		
        return false;
        
    }
    
    //********Sort part********//
    //Get Map of duplicates
    Public Static Map<string , List<account> > ReturnMapOfDuplicates( List<account> scope  ){
            
             Map< String , List<account> > DuplicatesMap = new Map<String ,  List<account>>();
             for ( account acct : scope ){
                    
                    if( DuplicatesMap.get(acct.cel_Similar_to_id__c) == null ){
                        
                        DuplicatesMap.put(acct.cel_Similar_to_id__c, new List<account>());
                        
                    }
                    
                    if( DuplicatesMap.get(acct.cel_Similar_to_id__c) != null ){
                        
                        List<account> RR = DuplicatesMap.get(acct.cel_Similar_to_id__c);
                        RR.add(acct);
                        DuplicatesMap.put(acct.cel_Similar_to_id__c , RR);
                    }
                }
            return DuplicatesMap;
        }

    
    
    // Sorting Master and slaves with multiple criteria using comparator interface
    Public static List<ComparingMasterSlave> SortMasterSlave( List<account> SimilarAccounts ) {
        
        account Master = new account();             
		ComparingMasterSlave[] AcctList = new List<ComparingMasterSlave>();
       
        for( account acc : SimilarAccounts ){
           
            if( acc.cel_ext_account_id__c == null) { acc.cel_ext_account_id__c = ''; }
            if( acc.cel_total_sales_12_months__c == null) { acc.cel_total_sales_12_months__c = 0; }
            if( acc.cel_nb_transactions_12_months__c == null) { acc.cel_nb_transactions_12_months__c = 0; }
            AcctList.add( new ComparingMasterSlave( acc )  ) ;
            
        }
        AcctList.sort();
        return  AcctList ;
    }
    
    // Sort by group of Similar_to_id__c, merge then update
	Public Static void SortAndElectMaster( Map<string , List<account> > DuplicatesMap , List< List<string> > FieldListScenarioAddress  ){
          
         List< Sobject > WholeListAccountsToUpdate = new List< Sobject > ();
         List<ComparingMasterSlave> SortedSimilarAccounts = new List<ComparingMasterSlave>();
        
         for ( string KeySimilarID : DuplicatesMap.KeySet() ) {
            
             if(  DuplicatesMap.get(KeySimilarID).size() > 1 ) {
                 
                 SortedSimilarAccounts = SortMasterSlave( DuplicatesMap.get(KeySimilarID) );
                 //Merge from slaves to master
                 MergeFromFirstSlave( SortedSimilarAccounts , FieldListScenarioAddress );
             
             }else { 
                 DuplicatesMap.get( KeySimilarID )[0].Slave_or_Master__c = 'Master'; 
                 MasterSlaveToUpdateMap.put( DuplicatesMap.get( KeySimilarID )[0].Id, DuplicatesMap.get( KeySimilarID )[0] );
                   }
            
         }
        //********* update whole lists ***********//
        

        if( MasterSlaveToUpdateMap.size() > 0 ) { WholeListAccountsToUpdate.addAll( MasterSlaveToUpdateMap.values() ); } 
        if( LookUpListCases.size() > 0 ) {WholeListAccountsToUpdate.addAll( LookUpListCases );}
        if( LookUpListTRS.size() > 0 ){ WholeListAccountsToUpdate.addAll( LookUpListTRS );}
        if( LookUpListEvents.size() > 0 ){ WholeListAccountsToUpdate.addAll( LookUpListEvents );}
        if( LookUpListVOC.size() > 0 ){ WholeListAccountsToUpdate.addAll( LookUpListVOC );}
        if( LookUpListTasks.size() > 0 ){ WholeListAccountsToUpdate.addAll( LookUpListTasks );}
        if( LookUpListCMS.size() > 0 ){ WholeListAccountsToUpdate.addAll( LookUpListCMS );}
        if( LookUpListCampaigns.size() > 0 ){ WholeListAccountsToUpdate.addAll( LookUpListCampaigns );}

        if( WholeListAccountsToUpdate.size() > 0 && !Test.isRunningTest() ) { Database.update( WholeListAccountsToUpdate, false ); }

    }
    
    Public static List<Sobject> CheckDuplicateId( List<Sobject> MastersAndSlaveToUpdate ) {
        
        List < Sobject > ClientsToUpdate = new List < Sobject >();
        Map < Id , Sobject > MasterSlaveMap = new Map< Id , Sobject >();
        for( Sobject acc : MastersAndSlaveToUpdate ){
            
            MasterSlaveMap.put( acc.Id , acc  );
   			
		}
        
        ClientsToUpdate.addAll( MasterSlaveMap.values() );
        
        return ClientsToUpdate;
    }
    
     //*********Merge Part*********//
     public static void MergeFromFirstSlave( List<ComparingMasterSlave> SortedSimilarAccounts ,  List< List<string> > FieldListScenarioAddress ){
                 
        Boolean Address1Master1Updated = False;
        integer i = 1;
        List < Map< string , Object > > AddressList = new List < Map< string , Object > >();
        List < Map< string , Object > > ValidAddressList = new List < Map< string , Object > >(); 
        Map< String , Map < String , object > > ValidAddressFromSlavesMap = new Map< String , Map < String , object > >();
        String PersonEmailToAddLately;
        String PersonOtherPhoneToAddLately;
        String PersonMobilePhoneToAddLately;
        String PersonHomePhoneToAddLately;
        String MergedSlavesIDsString = '' ;
        String MergedSlavesCegidIDsString = '';
         
        String CelEmailToAddLately;
        String BirthDateString;
        Set< String > BirthdateSet = new Set< String >();
        Set < String > TaskTypes = new Set< String >();
        
       	// SlaveAccount is the Master i
       	
        //Convert Master1 to account
         String s = JSON.serialize( SortedSimilarAccounts[0] );
         SObject ConvertedToAccount = (Account)JSON.deserialize(s, Account.class);
         Account Master1 = (account) ConvertedToAccount;
         Master1.Slave_or_Master__c = 'Master 1';
         Master1.cel_customer_date_of_merge__c = dateTime.now();
         
        // Recover Slaves SF IDS and Cegid IDS for this master 
         if(  (String) Master1.cel_merged_slaves_salesforce__c != null && (string) Master1.cel_merged_slaves_salesforce__c != '' ) { MergedSlavesIDsString += (string) Master1.cel_merged_slaves_salesforce__c; }
         if(  (String) Master1.cel_merged_slaves_CEGID__c != null && (string) Master1.cel_merged_slaves_CEGID__c != '' ) { MergedSlavesCegidIDsString += (string) Master1.cel_merged_slaves_CEGID__c; }
         
         for ( ComparingMasterSlave NextSlave : SortedSimilarAccounts ) {
               
             //Convert Slaves to accounts
              	 s = JSON.serialize( NextSlave );
                 ConvertedToAccount = (Account)JSON.deserialize(s, Account.class);
                 ((account) ConvertedToAccount).Slave_or_Master__c = 'Master '+i;
             	 Account SlaveAccount = (account) ConvertedToAccount;
                 i++;
             
             
             if( SlaveAccount.cel_segmentation__c == 'VIC' || SlaveAccount.cel_segmentation__c == 'VVIC' ){
                 
                 SlaveAccount.RecordTypeId = MasterRTD;
                 MasterSlaveToUpdateMap.put(SlaveAccount.id , SlaveAccount);
                 
                 
                 
                 
             } else {
                 
              // Merge Salesforce Ids in master
                 
                 if( SlaveAccount.cel_merged_slaves_salesforce__c != null && SlaveAccount.cel_merged_slaves_salesforce__c != '' && !MergedSlavesIDsString.contains( (string) SlaveAccount.cel_merged_slaves_salesforce__c ) && SlaveAccount.id != Master1.id ) { MergedSlavesIDsString += (string) SlaveAccount.cel_merged_slaves_salesforce__c+';' ; }
                 if( !MergedSlavesIDsString.contains( (string) SlaveAccount.id ) && SlaveAccount.id != Master1.id ) { MergedSlavesIDsString += (string) SlaveAccount.id + ';'; }
                 if( MergedSlavesIDsString.contains( (string) SlaveAccount.id ) ){ SlaveAccount.cel_master_account_id__c = Master1.id; }
                 
               // Merge Cegid Ids in master  
                 if( SlaveAccount.cel_ext_account_id__c != null ){
                     if( !MergedSlavesCegidIDsString.contains( (string) SlaveAccount.cel_ext_account_id__c ) && SlaveAccount.id != Master1.id ) { MergedSlavesCegidIDsString += (string) SlaveAccount.cel_ext_account_id__c + ';'; }
                 }
                 if( SlaveAccount.id != Master1.id && SlaveAccount.cel_merged_slaves_CEGID__c != null && SlaveAccount.cel_merged_slaves_CEGID__c != '' && !MergedSlavesCegidIDsString.contains( (string) SlaveAccount.cel_merged_slaves_CEGID__c )  ) {
                     MergedSlavesCegidIDsString += (string) SlaveAccount.cel_merged_slaves_CEGID__c + ';';
                 }
                                  
                 
             // Put date of merge
             	
             	SlaveAccount.cel_customer_date_of_merge__c =  dateTime.now();
                SlaveAccount.cel_desactivation_date__c = Date.today();
             
             // Merge fields to the master from highest ranked slave
                 
                 for ( String FieldName : FieldNamesMergeFromFirstSlave ) {
    					
                     if ( ( Master1.get(FieldName) == null || Master1.get(FieldName) == False ) && SlaveAccount.get( FieldName ) != null ){ Master1.put( FieldName , SlaveAccount.get( FieldName ) ) ; }
                     
                 }
             // Merge Flen Fields LineId WechatID and FNinter LNinter FNlocal LNlocal
             
                 if( Master1.get('cel_line_id__c') == null && SlaveAccount.get('cel_line_id__c') != null ) { Master1.cel_line_id__c = SlaveAccount.cel_line_id__c; }
                 if( Master1.get('cel_wechat_id__c') == null && SlaveAccount.get('cel_wechat_id__c') != null ) { Master1.cel_wechat_id__c = SlaveAccount.cel_wechat_id__c;  }
                 if( Master1.get('cel_FLEN__c') == null && SlaveAccount.get('cel_FLEN__c') != null ) { Master1.cel_FLEN__c = SlaveAccount.cel_FLEN__c; Master1.cel_FLEN_Active__c = SlaveAccount.cel_FLEN_Active__c; }
                 if( Master1.get('cel_firstname_2__c') == null && SlaveAccount.get('cel_firstname_2__c') != null ) { Master1.cel_firstname_2__c = SlaveAccount.cel_firstname_2__c; }
                 if( Master1.get('cel_lastname_2__c') == null && SlaveAccount.get('cel_lastname_2__c') != null ) { Master1.cel_lastname_2__c = SlaveAccount.cel_lastname_2__c; }
                 if( Master1.get('cel_firstname_local_2__c') == null && SlaveAccount.get('cel_firstname_local_2__c') != null ) { Master1.cel_firstname_local_2__c = SlaveAccount.cel_firstname_local_2__c; }
                 if( Master1.get('cel_lastname_local_2__c') == null && SlaveAccount.get('cel_lastname_local_2__c') != null ) { Master1.cel_lastname_local_2__c = SlaveAccount.cel_lastname_local_2__c; }
                 
             // RecordType and cel_active_customer__c to false for slave 
                // if( SlaveAccount.cel_merged_slaves_salesforce__c == '' || SlaveAccount.cel_merged_slaves_salesforce__c == null || SlaveAccount.Slave_or_Master__c != 'Master 2' ){
                 if( SlaveAccount.id != Master1.id ){
                     SlaveAccount.RecordTypeId = SlaveRTD;
                     //SlaveAccount.cel_active_customer__c = False;
                 }
				 
             
             // Merge the address
             
                 for ( List<String> AddressBlock : FieldListScenarioAddress ) {
                     
                     Map< String , object > AddressFieldValueMap = new Map< String , object >();
                     Map< String , object > AddressFieldValueMapToCompare = new Map< String , object >();
                     Map< String , object > ValidAddressFieldValueMap = new Map< String , object >();
                     
                     Boolean SlaveHastheAddressBlock = false;
                     if( checkAddress( SlaveAccount , AddressBlock ) ) { SlaveHastheAddressBlock = true; }
                     
                        for ( String FieldName : AddressBlock ) { 

                            
                            //Get the Address1 Block from the first Slaves and master if they're valid and put them into a list of maps
                            if ( FieldName.contains('_addr_1_')  && SlaveAccount.cel_addr_1_validity__c ) {
                                
                                    ValidAddressFieldValueMap.put( FieldName , SlaveAccount.get( FieldName )  );
                                
                                    if( FieldName == AddressBlock[ AddressBlock.size()-1 ] && ValidAddressFieldValueMap.size() > 2 && ValidAddressList.size() < 4 ) { 
                                   
                                        if ( !ValidAddressList.contains( ValidAddressFieldValueMap ) ) { ValidAddressList.add( ValidAddressFieldValueMap );}
                                           ValidAddressFieldValueMap = new Map< String , object >();
                                   
                               		}
                                    
							//If next slave has the address block and it's not a valid address1 block
                            } else if( ( SlaveHastheAddressBlock && !FieldName.contains('_addr_1_') ) || ( SlaveHastheAddressBlock && !SlaveAccount.cel_addr_1_validity__c && FieldName.contains('_addr_1_') )  ) {
                                
                               //get slave address and add it to map 
                               AddressFieldValueMapToCompare.put( FieldName.replace('addr_2','addr_1').replace('addr_3','addr_1').replace('addr_4','addr_1') , SlaveAccount.get( FieldName ) );
                               AddressFieldValueMap.put( FieldName , SlaveAccount.get( FieldName ) );
                               //If we are at the end of the list block we add the block address to the list
                               if( FieldName == AddressBlock[ AddressBlock.size()-1 ] && AddressFieldValueMap.size() > 2 && AddressList.size() < 4 ) { 
                                   
                                   if( !AddressList.contains( AddressFieldValueMap ) && !ValidAddressList.contains( AddressFieldValueMapToCompare ) ) {AddressList.add( AddressFieldValueMap );}
                                   AddressFieldValueMap = new Map< String , object >();
                                   AddressFieldValueMapToCompare = new Map< String , object >();
                               }
                            }
    
                            
                         } 
                    	
                 }// End of Address Merge loop
             
             // Merge Cel_Email and PersonEmail
             
				if ( !Master1.cel_email_validity__c && SlaveAccount.cel_email_validity__c && SlaveAccount.get( 'cel_PersonEmail__c' ) != null  ){ Master1.put( 'cel_PersonEmail__c' , SlaveAccount.get( 'cel_PersonEmail__c' ) ) ; Master1.put('cel_email_validity__c', true); }
             	if ( Master1.cel_email_2__c == null && SlaveAccount.cel_email_validity__c && SlaveAccount.cel_PersonEmail__c != null && SlaveAccount.cel_PersonEmail__c != Master1.cel_PersonEmail__c ) { Master1.cel_email_2__c = SlaveAccount.cel_PersonEmail__c; }
             	
             	if ( Master1.get('cel_email_2__c') != SlaveAccount.get( 'cel_email_2__c' ) && Master1.get('cel_PersonEmail__c') != SlaveAccount.get( 'cel_email_2__c' ) && SlaveAccount.get( 'cel_email_2__c' ) != null && CelEmailToAddLately == null ){ CelEmailToAddLately = (string) SlaveAccount.get('cel_email_2__c') ; }
             	//Get PersonEmail from highest ranked slave if there is no valid one
             	if ( Master1.get('cel_email_2__c') != SlaveAccount.get( 'cel_PersonEmail__c' ) && Master1.get('cel_PersonEmail__c') != SlaveAccount.get( 'cel_PersonEmail__c' )  && SlaveAccount.get( 'cel_PersonEmail__c' ) != null && PersonEmailToAddLately == null ) { PersonEmailToAddLately = (String) SlaveAccount.get( 'cel_PersonEmail__c' ); }
             
             // Merge BirthDate
             	
			 if(   (SlaveAccount.get( 'cel_birthdate_day__c' ) != null && SlaveAccount.get( 'cel_birthdate_month__c' ) != null && SlaveAccount.get( 'cel_birthdate_year__c' ) != null) 
                && (SlaveAccount.get( 'cel_birthdate_day__c' ) != 0 && SlaveAccount.get( 'cel_birthdate_month__c' ) != 0 && SlaveAccount.get( 'cel_birthdate_year__c' ) != 0)
               ) {  
                   
                BirthDateString = String.ValueOf( SlaveAccount.get( 'cel_birthdate_day__c' ) ) +';'+ String.ValueOf( SlaveAccount.get( 'cel_birthdate_month__c' ) ) +';'+ String.ValueOf(SlaveAccount.get( 'cel_birthdate_year__c' ) );
                BirthdateSet.add( BirthDateString ); 
             }   
                    
        
             // Merge Mobile other and home phones
             
				if ( !Master1.cel_homephone_validity__c && SlaveAccount.cel_homephone_validity__c  ){ Master1.put( 'PersonHomePhone' , SlaveAccount.get( 'PersonHomePhone' ) ) ;Master1.cel_homephone_validity__c= true;Master1.put( 'cel_homephone_mailable__c' , SlaveAccount.get( 'cel_homephone_mailable__c' ) ); }
             	if ( !Master1.cel_mobile_validity__c && SlaveAccount.cel_mobile_validity__c  ){ Master1.put( 'PersonMobilePhone' , SlaveAccount.get( 'PersonMobilePhone' ) ) ;Master1.cel_mobile_validity__c= true;Master1.put( 'cel_mobile_mailable__c' ,SlaveAccount.get( 'cel_mobile_mailable__c' ) ); }
				if ( !Master1.cel_otherphone_validity__c && SlaveAccount.cel_otherphone_validity__c  ){ Master1.put( 'PersonOtherPhone' , SlaveAccount.get( 'PersonOtherPhone' ) ) ;Master1.cel_otherphone_validity__c= true;Master1.put( 'cel_otherphone_mailable__c' , SlaveAccount.get( 'cel_otherphone_mailable__c' ) ); }
             
				if ( !SlaveAccount.cel_homephone_validity__c && SlaveAccount.PersonHomePhone != null && Master1.PersonHomePhone == null &&  PersonHomePhoneToAddLately == null ){ PersonHomePhoneToAddLately = (string) SlaveAccount.get( 'PersonHomePhone' ) ; }
				if ( !SlaveAccount.cel_mobile_validity__c && SlaveAccount.PersonMobilePhone != null && Master1.PersonMobilePhone == null &&  PersonMobilePhoneToAddLately == null ){ PersonMobilePhoneToAddLately = (string) SlaveAccount.get( 'PersonMobilePhone' ) ; }
				if ( !SlaveAccount.cel_otherphone_validity__c && SlaveAccount.PersonOtherPhone != null && Master1.PersonOtherPhone == null &&  PersonOtherPhoneToAddLately == null  ){ PersonOtherPhoneToAddLately = (string) SlaveAccount.get( 'PersonOtherPhone' ) ;}

             // Merge Passeport expiry date and number
                 
                 if ( SlaveAccount.get('cel_passeport_number__c') != null &&  SlaveAccount.get('cel_passeport_expiry_date__c') != null && ( Master1.get('cel_passeport_number__c') == null || Master1.get('cel_passeport_expiry_date__c') == null ) ) {
                     Master1.cel_passeport_number__c = SlaveAccount.cel_passeport_number__c; 
                     Master1.cel_passeport_expiry_date__c = SlaveAccount.cel_passeport_expiry_date__c; 
                 }
                   
             // Merge Tasks
             	
             	if( SlaveAccount.Tasks.size() > 0 ) {
                    
                    for ( Task TaskToMerge : SlaveAccount.Tasks ){
                        
                        if ( Master1.Tasks.size() > 0 ){
                            
                                for ( Task MasterTask : Master1.Tasks ){
                                    
                                	TaskTypes.add( MasterTask.cel_Customer_Task_Type__c );
                                    if ( !TaskTypes.contains( TaskToMerge.cel_Customer_Task_Type__c ) ) {
                                        
                                        TaskTypes.add( MasterTask.cel_Customer_Task_Type__c );
                                        LookUpListTasks.add( new task ( WhatID  = Master1.id , Cel_do_not_display__c = True , id = TaskToMerge.id  )  );
                                        
                                    }
                            }
                            
                        } else {
                            if ( TaskTypes.size() == 0 ){
                                TaskTypes.add( TaskToMerge.cel_Customer_Task_Type__c );
                                LookUpListTasks.add( new task ( WhatID  = Master1.id , Cel_do_not_display__c = True , id = TaskToMerge.id  )  );
                            }
                                    if ( !TaskTypes.contains( TaskToMerge.cel_Customer_Task_Type__c ) ) {
                                            
                                            TaskTypes.add( TaskToMerge.cel_Customer_Task_Type__c );
                                            LookUpListTasks.add( new task ( WhatID  = Master1.id , Cel_do_not_display__c = True , id = TaskToMerge.id  )  );
                                            
                                      }        
                       			 }
                   } 
                } 
             
             // Merge Transactions
             	
             	if( SlaveAccount.Transactions1__r.size() > 0 ) {
                    
                    for ( cel_Transaction__c TransactionToMerge : SlaveAccount.Transactions1__r ){
                        
                        LookUpListTRS.add( new cel_Transaction__c ( cel_AccountId__c  = Master1.id , id = TransactionToMerge.id  )  )   ;
                        
                    } 
                  		                    
                } 
             
              // Merge VOC
             	
             	if( SlaveAccount.VOC_Feedback_Customer__r .size() > 0 ) {
                    
                    for ( cel_VOC_Feedback__c VOCFeedbackToMerge : SlaveAccount.VOC_Feedback_Customer__r  ){
                        
                        LookUpListVOC.add( new cel_VOC_Feedback__c ( cel_customer__c  = Master1.id , id = VOCFeedbackToMerge.id  )  )   ;
                        
                    } 
                  		                    
                } 

             // Merge due feedbacks
                if( SlaveAccount.due__Diduenjoy_Feedbacks__r .size() > 0 ) {
                        
                    for ( due__Diduenjoy_Feedback__c aFeedback : SlaveAccount.due__Diduenjoy_Feedbacks__r  ){
                        
                        LookUpListVOC.add( new due__Diduenjoy_Feedback__c ( due__Account__c  = Master1.id , id = aFeedback.id  )  )   ;
                        
                    } 
                                            
                } 

             // Merge due feedbacks
                if( SlaveAccount.due__Diduenjoy_Feedbacks__r .size() > 0 ) {
                        
                    for ( due__Diduenjoy_Feedback__c aFeedback : SlaveAccount.due__Diduenjoy_Feedbacks__r  ){
                        
                        LookUpListVOC.add( new due__Diduenjoy_Feedback__c ( due__Account__c  = Master1.id , id = aFeedback.id  )  )   ;
                        
                    } 
                                            
                } 
             
             // Merge Case
             	
             	if( SlaveAccount.cases.size() > 0 ) {
                    
                    for ( Case CaseToMerge : SlaveAccount.cases  ){
                        
                        LookUpListCases.add( new case ( AccountId  = Master1.id , id = CaseToMerge.id  )  )   ;
                        
                    } 
                  		                    
                } 
             
             // Merge Events
             	
             	if( SlaveAccount.Events.size() > 0 ) {
                    
                    for ( Event EventToMerge : SlaveAccount.Events  ){
                        
                        LookUpListEvents.add( new Event ( WhatId = Master1.id , id = EventToMerge.id  )  )   ;
                        
                    } 
                  		                    
                } 
             
             // Merge Campaign Member Status

             	if( SlaveAccount.Campaign_Member_Statuses__r.size() > 0 ) {
                    
                    for ( cel_Campaign_Member_Status__c CompaignToMerge : SlaveAccount.Campaign_Member_Statuses__r  ){
                        
                        LookUpListCMS.add( new cel_Campaign_Member_Status__c ( cel_Member_Name__c = Master1.id , id = CompaignToMerge.id , cel_Contact__c = Master1.PersonContactId )  )   ;
                        
                    } 
                  		                    
                }
             
             // Merge Clienteling_Actions_History__c from Campaign

             	if( SlaveAccount.Campaigns__r.size() > 0 ) {
                    
                    for ( Campaign CompaignToMerge : SlaveAccount.Campaigns__r ){
                        
                        LookUpListCampaigns.add( new Campaign ( Clienteling_Actions_History__c = Master1.id , id = CompaignToMerge.id  )  )   ;
                        
                    } 
                  		                    
                }
             
             
             // Add Slaves to list for update
             if ( SlaveAccount.id != Master1.id  ) { 
                     
                     MasterSlaveToUpdateMap.put( SlaveAccount.Id , SlaveAccount ); 
                    // if( !SlavesToDelete.contains( SlaveAccount ) ) {SlavesToDelete.add(SlaveAccount);}
            	 
            	 }
                 
            } 
             
            
         }//End of Sorted Slaves loop

         //****** Merge for Master1*******//
         // Salesforce slaves Ids in Master1
         Master1.cel_merged_slaves_salesforce__c = MergedSlavesIDsString;
         Master1.cel_merged_slaves_CEGID__c = MergedSlavesCegidIDsString;
         MergeAddressForMaster( Master1 , ValidAddressList , AddressList , FieldListScenarioAddress );
         // Phones
         if( Master1.get('PersonHomePhone') == null  ) {Master1.put('PersonHomePhone' , PersonHomePhoneToAddLately);}
         if( Master1.get('PersonMobilePhone') == null  ) {Master1.put('PersonMobilePhone' , PersonMobilePhoneToAddLately);}
         if( Master1.get('PersonOtherPhone') == null  ) {Master1.put('PersonOtherPhone' , PersonOtherPhoneToAddLately);}
         // Email2 PersonEmail if no valid one
         if( Master1.get('cel_email_2__c') == null && CelEmailToAddLately != null ) {Master1.put('cel_email_2__c' , CelEmailToAddLately);}
         if( Master1.get('cel_PersonEmail__c') == null && PersonEmailToAddLately != null ) {Master1.put('cel_PersonEmail__c' , PersonEmailToAddLately);}
		 if( Master1.get('cel_PersonEmail__c') == null && CelEmailToAddLately != null ) {Master1.put('cel_PersonEmail__c' , CelEmailToAddLately);}
         if( Master1.get('cel_email_2__c') == null && PersonEmailToAddLately != null ) {Master1.put('cel_email_2__c' , PersonEmailToAddLately);}
         //Merge Birthdate
         MergeBirthDate( Master1 , BirthdateSet );
         // Modify Recordtype and Active to true
          Master1.RecordTypeId = MasterRTD;
          //Master1.cel_active_customer__c = True;
         //**********************************//
                     
         if( ( Master1.cel_segmentation__c != 'VIC' && Master1.cel_segmentation__c != 'VVIC' )  ) {  MasterSlaveToUpdateMap.put( Master1.Id , Master1 );}
         
            
     	
    }
    
    //Merge BirthDate to master if it's unique
    Public static void MergeBirthDate( Account Master1 , Set< String > BirthdateSet ) {
        
        List< String > BirthdateList = new List< String >(); 
        BirthdateList.addAll( BirthdateSet );
        if( BirthdateSet.size() == 1 ) { 
            
            Master1.cel_birthdate_day__c = Integer.valueOf( BirthdateList[0].split(';')[0] );
            Master1.cel_birthdate_month__c = Integer.valueOf( BirthdateList[0].split(';')[1] );
            Master1.cel_birthdate_year__c = Integer.valueOf( BirthdateList[0].split(';')[2] );
                
        }else if( BirthdateSet.size() > 1 )  { 
        
       		Master1.cel_birthdate_day__c = null;
            Master1.cel_birthdate_month__c = null;
            Master1.cel_birthdate_year__c = null;
        }
        
    }
    
    //Merge addresses to the master
    Public static void MergeAddressForMaster( Account Master1 , List < Map< string , Object > > ValidAddressList , List < Map< string , Object > > AddressList , List< List<String> > FieldListScenarioAddress ){
        
        Integer IndexForAddressBlock = 0;
        //If there is 4 valid address1 blocks
        if( ValidAddressList.size() >= 4 ){
            
            for( Map< string , Object > FieldValueMap : ValidAddressList ) {
                
                IndexForAddressBlock = ValidAddressList.indexOf(FieldValueMap);
                AddAddressToMaster( FieldValueMap , Master1 , FieldListScenarioAddress , IndexForAddressBlock , 'ALL' );
                Master1.cel_addr_1_validity__c = True;

            }           
         //If there is no valid address1 blocks 
        } else if( ValidAddressList.size() == 0 && AddressList.size() > 0 ) {
            
            
             for( Map< string , Object > FieldValueMap : AddressList ) {
                 
                IndexForAddressBlock = AddressList.indexOf(FieldValueMap);
                AddAddressToMaster( FieldValueMap , Master1 , FieldListScenarioAddress , IndexForAddressBlock , 'ALL' );

            }   
            
        //If there is less than 4 valid address1 blocks   
        } else {
            
            /*if ( ValidAddressList.size() > 0 && AddressList.size() > 0 ){
                     
                 for( Map< string , Object > FieldValueMap : ValidAddressList ) {

					IndexForAddressBlock = ValidAddressList.indexOf(FieldValueMap);
                    AddValidAddress1AndOtherAddressToMaster( ValidAddressList.size(), FieldValueMap , Master1 , FieldListScenarioAddress , IndexForAddressBlock  ) ;

            	} 
               
            }*/
            
            if ( ValidAddressList.size() > 0  ){
                for( Map< string , Object > FieldValueMap : ValidAddressList ) {
                	
                    IndexForAddressBlock = ValidAddressList.indexOf(FieldValueMap);
               		AddAddressToMaster( FieldValueMap , Master1 , FieldListScenarioAddress , IndexForAddressBlock , 'ValidAddressFirst' );
                    Master1.cel_addr_1_validity__c = True;

            	} 
            }
            if ( AddressList.size() > 0 ){
                integer i=0;
                 for( Map< string , Object > FieldValueMap : AddressList ) {
                    
                     integer MasterAddressBlockToEdit = ValidAddressList.size() + i;
                     if( MasterAddressBlockToEdit < 4 ) {
                         
                         AddOtherAddressToMaster( MasterAddressBlockToEdit, FieldValueMap , Master1 , FieldListScenarioAddress   ) ;
                        i++;
                         
                     }
  
                }
            }
            
        }
        
    }
    
    //Add other addresses after adding the valid ones to the master
    Public Static void AddOtherAddressToMaster( Integer AddressBlockToEdit, Map< string , Object > FieldValueMap , Account Master1 , List<  List<String> >  FieldListScenarioAddress ){
        
        List<String> AddressBlock = new List<String>();
        List<String> AddressFieldCategories = new List<String>{ 'zipcode', 'country' , 'city' , 'region', 'line_3' , 'line_2' , 'line_1' } ;
        	//FieldValueMap is the address block to put in master
            for( String FieldNameForAddress : FieldValueMap.KeySet() ) {
                 
                //AddressBlock is the address block fields names to modify for the master1
                    AddressBlock = FieldListScenarioAddress.get( AddressBlockToEdit )  ;//1  2
                    for( String FieldName : AddressBlock ) {
                             
                    	for( String FieldCategory : AddressFieldCategories ) { 
                            	 if( FieldName.contains(FieldCategory) && FieldNameForAddress.contains(FieldCategory) ) {Master1.put(FieldName , FieldValueMap.get( FieldNameForAddress ) ) ;}
                            }
                             
                         }
                    
                }
        
    }
    
    //Get address Block into the master
    Public Static void AddAddressToMaster( Map< string , Object > FieldValueMap , Account Master1 , List<  List<String> >  FieldListScenarioAddress , Integer IndexForAddressBlock , String MergeType ){
        
        List<String> AddressBlock = new List<String>();
        List<String> AddressFieldCategories = new List<String>{ 'zipcode', 'country' , 'city' , 'region', 'line_3' , 'line_2' , 'line_1' } ;
        //All the addresses to add to the master are valid addresses1 blocks
        if ( MergeType == 'ALL'){
            
            //FieldValueMap is the address block to put in master
            for( String FieldNameForAddress : FieldValueMap.KeySet() ) {
                     //AddressBlock is the address block fields names
                	 AddressBlock = FieldListScenarioAddress.get(IndexForAddressBlock)  ;
                     
                         for( String FieldName : AddressBlock ) {
                             
                            for( String FieldCategory : AddressFieldCategories ) { 
                            	 if( FieldName.contains(FieldCategory) && FieldNameForAddress.contains(FieldCategory) ) {Master1.put(FieldName , FieldValueMap.get( FieldNameForAddress ) ) ;}
                            }
                             
                         }
                     
                    
                }
            
        //The addresses to add to the master are valid addresses1 blocks and other addresses from highest ranked slaves   
        } else if ( MergeType == 'ValidAddressFirst' ) {
            
            //FieldValueMap is the address block to put in master
            for( String FieldNameForAddress : FieldValueMap.KeySet() ) {
                     //AddressBlock is the address block fields names
                	 AddressBlock = FieldListScenarioAddress.get(IndexForAddressBlock)  ;
                     
                         for( String FieldName : AddressBlock ) {
                             
                            for( String FieldCategory : AddressFieldCategories ) { 
                            	 if( FieldName.contains(FieldCategory) && FieldNameForAddress.contains(FieldCategory) ) {Master1.put(FieldName , FieldValueMap.get( FieldNameForAddress ) ) ;}
                            }
                             
                         }
                    
                }
            
        }
        

    }
    
    //Check if Slave has this block of address
    Public static Boolean CheckAddress( Account MasterOrSlave , List<String> AddressBlock ){
        
        for( String FieldName : AddressBlock ) {
            
            if( MasterOrSlave.get( FieldName ) != null && MasterOrSlave.get( FieldName ) != '' ) { return true; }
            
        }
        return false;
    }
    
 // Fields for Merge Detection
 	
      public static List< List<string> > DuplicationFieldListScenarioAddress() {
      
            List<String> FieldListScenarioAddress1 = new List<String>();
            List<String> FieldListScenarioAddress2 = new List<String>();
            List<String> FieldListScenarioAddress3 = new List<String>();
            List<String> FieldListScenarioAddress4 = new List<String>();
            List< List<string> >  FieldListScenarioAddress = new List< List<string> >();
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
    
    
}