public class GetDuplicatedTriggerCallsBatch implements Database.Batchable<SObject> {
    
    private List<Sobject> RecordsToFetchDuplicated;
    Private List<Account> updateAccForSimilarIDList = new List<Account>();
    private List<string> FieldList;
    private List<string> FieldListWithFnLn;
    private List< List<string> > FieldListScenarioAddress;
    private static Id storeRtID = CEL_Constants.storeRtID;
    Private Id personAccountRtID = CEL_Constants.peronAccountRtID;  
    private static Map< string, set<string> > MapOfValues = new Map< string, set<string> >();
    
	Private Map< String , List<account> > DuplicatesMap = new Map<String ,  List<account> >();
	
    
    public GetDuplicatedTriggerCallsBatch( List<Sobject> RecordsToFetchDuplicated , List< String > GlobalFieldList , List< List<string> > FieldListScenarioAddress ){
        
        this.RecordsToFetchDuplicated = RecordsToFetchDuplicated;
        this.FieldList = GlobalFieldList;
        this.FieldListWithFnLn = GlobalFieldList;
        this.FieldListScenarioAddress = FieldListScenarioAddress;
    }
    
    public Database.QueryLocator start(Database.BatchableContext context) { 
        // ADD firstname and lastname local et inter to use them in the dynamic query
            /*FieldListWithFnLn.add('cel_firstname_local_2__c');
            FieldListWithFnLn.add('cel_lastname_local_2__c');
            FieldListWithFnLn.add('cel_firstname_2__c');
            FieldListWithFnLn.add('cel_lastname_2__c');*/
        // ADD firstname and lastname To use them in the dynamic query
       		FieldListWithFnLn.add('cel_firstname_2__c');
            FieldListWithFnLn.add('cel_lastname_2__c');
       		FieldListWithFnLn.add('FirstName');
            FieldListWithFnLn.add('LastName');
        MapOfValues = ObjectUtilDuplicated.GetMapOfValues( FieldListWithFnLn , RecordsToFetchDuplicated );
        return Database.getQueryLocator( ObjectUtilDuplicated.DynamicQueryForDuplicatesWithFirstNameLastName( FieldList , MapOfValues , FieldListScenarioAddress ) );
    
    }

    public void execute(Database.BatchableContext context, List<Account> scope) {
        
        String NewSlaveMasterSimilarVlues ;
        String NewSimilarAddressVlues ;
        string SimilarIdToGroupDuplicatedRecords;
        set<string> IfFieldNull = new Set<string>();
        for (Account acc : scope) {
            if ( acc.RecordTypeId == personAccountRtID ){
                //********** Init Fields ********//
                acc.SlaveMaster_Similar_Vlues__c = null;
                acc.cel_Similar_To_ID__c = null;
                acc.Slave_or_Master__c = 'Master';
                acc.Similar_Address__c = null;
                //acc.cel_master_account_id__c = null;
                //*********************************//
                NewSlaveMasterSimilarVlues = ObjectUtilDuplicated.MapValuesToString( FieldListScenarioAddress, FieldList , (Map<string,object>) JSON.deserializeUntyped(JSON.serialize(acc)) );
                NewSimilarAddressVlues = ObjectUtilDuplicated.MapValuesAddressToString( FieldListScenarioAddress , (Map<string,object>) JSON.deserializeUntyped(JSON.serialize(acc)) );
                if( acc.SlaveMaster_Similar_Vlues__c == null ) {acc.SlaveMaster_Similar_Vlues__c = NewSlaveMasterSimilarVlues;} else { if( !acc.SlaveMaster_Similar_Vlues__c.contains( NewSlaveMasterSimilarVlues ) ) {acc.SlaveMaster_Similar_Vlues__c += NewSlaveMasterSimilarVlues ;} }
               	if( acc.Similar_Address__c == null ) {acc.Similar_Address__c = NewSimilarAddressVlues;} else { if( !acc.Similar_Address__c.contains( NewSimilarAddressVlues ) ) {acc.Similar_Address__c += NewSimilarAddressVlues ;} }

                updateAccForSimilarIDList.add( acc );
                
            } 
           
        }
      
        //update similar Id to identify duplicates
        for (Account acc : updateAccForSimilarIDList) {
        	//if acct similar to a record in trigger.New return id's record
                SimilarIdToGroupDuplicatedRecords = (string) ObjectUtilDuplicated.ReturnSimilartRecordIDScopeAndTriggerNew( acc , updateAccForSimilarIDList );
            if(  SimilarIdToGroupDuplicatedRecords != null ){ acc.cel_Similar_To_ID__c = SimilarIdToGroupDuplicatedRecords;	}
                                                                
        }
        
		// Sort and Merge Similar Accounts
		DuplicatesMap = ObjectUtilDuplicated.ReturnMapOfDuplicates( updateAccForSimilarIDList );
        ObjectUtilDuplicated.SortAndElectMaster( DuplicatesMap , FieldListScenarioAddress );
		
        
    }

    public void finish(Database.BatchableContext context) {
        
       
   
    }

}