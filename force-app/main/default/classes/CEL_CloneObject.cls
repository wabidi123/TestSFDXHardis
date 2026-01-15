public class CEL_CloneObject {
    
    
    Private static Void CreateFieldDynamically( String SobjectName , String fieldApiName , String fieldName , String FieldType ) {
        
        
      if (!Schema.SObjectType.Asset.fields.getMap().keySet().contains(fieldApiName)) {
         
          String objectApiName = SobjectName;
          String toolingApiEndpoint = '/services/data/v41.0/tooling/sobjects/CustomField/';
		  String fieldDef;
          
          HttpRequest createField = new HttpRequest();
          createField.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
          createField.setHeader('Content-Type', 'application/json');
          createField.setEndpoint(URL.getSalesforceBaseUrl().toExternalForm() + toolingApiEndpoint);
          createField.setMethod('POST');
          if( FieldType == 'STRING' ){
              
              fieldDef = ' {"Metadata" : {'
              + '"type" : "Text", ' 
              + ' "inlineHelpText" : "", "precision" : null, "label" : "' + fieldName
              + '", "length" : 255 , "required" : false}, '
              + '"FullName" : "' + objectApiName + '.' + fieldApiName + '"} ';
              
          }else if ( FieldType == 'BOOLEAN' ) {
              
              fieldDef = ' {"Metadata" : {'
              + '"type" : "Checkbox", ' 
              + ' "inlineHelpText" : "", "precision" : null, "label" : "' + fieldName
              + '", "defaultValue" : false, "required" : false}, '
              + '"FullName" : "' + objectApiName + '.' + fieldApiName + '"} ';
              
          }else if ( FieldType == 'DOUBLE' ) {
              system.debug(' integer '+ fieldName);
              fieldDef = ' {"Metadata" : {'
              + '"type" : "Number", "scale" : 2, ' 
              + ' "inlineHelpText" : "", "precision" : 8, "label" : "' + fieldName
              + '", "required" : false}, '
              + '"FullName" : "' + objectApiName + '.' + fieldApiName + '"} ';
              
          }else if ( FieldType == 'DATETIME' ) {
              system.debug(' datetime '+ fieldName);
              fieldDef = ' {"Metadata" : {'
              + '"type" : "DateTime", ' 
              + ' "inlineHelpText" : "", "precision" : null , "label" : "' + fieldName
              + '", "required" : false}, '
              + '"FullName" : "' + objectApiName + '.' + fieldApiName + '"} ';
              
          }
         
          System.debug(fieldDef);
          createField.setBody(fieldDef);
          Http httpInstance = new Http();
          HttpResponse response = httpInstance.send(createField);
          System.debug(response);
        
    	}
    
    } 
    
    Public Static void CloneCustomFieldsObject( String SobjectAPINameToClone , String NewSobjectAPIName  ){
        
        String FieldType;
        String FieldLabelName;
        
        integer CreatedFields = 0;
        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        Schema.SObjectType leadSchema = schemaMap.get( SobjectAPINameToClone );
        Map<String, Schema.SObjectField> fieldMap = leadSchema.getDescribe().fields.getMap();
         
        Map<String, Schema.SObjectType> schemaMapN = Schema.getGlobalDescribe();
        Schema.SObjectType leadSchemaN = schemaMapN.get( NewSobjectAPIName );
        Map<String, Schema.SObjectField> fieldMapN = leadSchemaN.getDescribe().fields.getMap();
        
        for (String fieldName: fieldMap.keySet()) {
			
            if( fieldName.contains('FirstName') || fieldName.contains('LastName') || ( fieldName.contains('__c') && !fieldMapN.keySet().contains( fieldName ) && CreatedFields < 99  )){
                
                Schema.DescribeFieldResult FieldDesc =  fieldMap.get(fieldName).getDescribe();
                
                FieldType = FieldDesc.getType().name();
                FieldLabelName = FieldDesc.getLabel();
                if( FieldType == 'STRING' || FieldType == 'BOOLEAN' || FieldType == 'DOUBLE' || FieldType == 'DateTime' ) { 
                    CreateFieldDynamically( NewSobjectAPIName , fieldName , FieldLabelName , FieldType); CreatedFields++; 
                }
            	
            }
            
        }
        
    }
    
}