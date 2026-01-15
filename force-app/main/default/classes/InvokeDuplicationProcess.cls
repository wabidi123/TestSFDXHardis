public  class InvokeDuplicationProcess {

    
    private static List<account> RecordsToFetchDuplicated;
    Private static List<Account> updateAccForSimilarIDList = new List<Account>();
    private static List< List<String> > GlobalFieldList;
    private static List<string> FieldList;
    private static List<string> FieldListWithFnLn;
    private  List< List<string> > FieldListScenarioAddress;
    private static Id storeRtID = CEL_Constants.storeRtID;
    public static Boolean UpdateOnce = true;
    
	Private static Map< String , List<account> > DuplicatesMap = new Map<String ,  List<account> >();

    
    public InvokeDuplicationProcess( List<account> RecordsToFetchDuplicated , List< String > FieldList , List< String > FieldListWithFnLn , List< List<string> > FieldListScenarioAddress ){
        
  
        
    }
    
    public static void DetectSortAndMerge( List<account> scope , List <String> FieldList , List< String > FieldListWithFnLn , List < List < String > > FieldListScenarioAddress ) {
    	
        String NewSlaveMasterSimilarVlues ;
        String NewSimilarAddressVlues ;
        string SimilarIdToGroupDuplicatedRecords;
        set<string> IfFieldNull = new Set<string>();
        
        for (Account acc : scope) {
            if ( acc.RecordTypeId != storeRtID ){
                //********** Init Fields ********//
                acc.SlaveMaster_Similar_Vlues__c = null;
                acc.cel_Similar_To_ID__c = null;
                acc.Slave_or_Master__c = 'Master';
                acc.Similar_Address__c = null;
                //acc.cel_master_account_id__c = null;
                //*********************************//
                NewSlaveMasterSimilarVlues = ObjectUtilDuplicated.MapValuesToString( FieldListScenarioAddress, FieldList , (Map<string,object>) JSON.deserializeUntyped(JSON.serialize(acc)) );
                NewSimilarAddressVlues = ObjectUtilDuplicated.MapValuesAddressToString( FieldListScenarioAddress , (Map<string,object>) JSON.deserializeUntyped(JSON.serialize(acc)) );            
                if( acc.SlaveMaster_Similar_Vlues__c == null ) { acc.SlaveMaster_Similar_Vlues__c = NewSlaveMasterSimilarVlues;} else { if( !acc.SlaveMaster_Similar_Vlues__c.contains( NewSlaveMasterSimilarVlues ) ) {acc.SlaveMaster_Similar_Vlues__c += NewSlaveMasterSimilarVlues ;} }
               	if( acc.Similar_Address__c == null ) {acc.Similar_Address__c = NewSimilarAddressVlues;} else { if( !acc.Similar_Address__c.contains( NewSimilarAddressVlues ) ) {acc.Similar_Address__c += NewSimilarAddressVlues ;} }

                updateAccForSimilarIDList.add( acc );
                
            } 
           
        }
        
       
        //update similar Id to identify duplicates
        for (Account acc : updateAccForSimilarIDList) {
            //if acct similar to a record in trigger.New return id's record
            SimilarIdToGroupDuplicatedRecords = (string) ObjectUtilDuplicated.ReturnSimilartRecordIDScopeAndTriggerNew( acc , updateAccForSimilarIDList ); 
            if( SimilarIdToGroupDuplicatedRecords != null ){ acc.cel_Similar_To_ID__c = SimilarIdToGroupDuplicatedRecords;	}
            
        }
           
        
        // Sort Similar Accounts
        DuplicatesMap = ObjectUtilDuplicated.ReturnMapOfDuplicates( updateAccForSimilarIDList );
        ObjectUtilDuplicated.SortAndElectMaster( DuplicatesMap , FieldListScenarioAddress );
        
				
    }
    
}