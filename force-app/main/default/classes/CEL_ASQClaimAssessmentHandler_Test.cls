@istest
public class CEL_ASQClaimAssessmentHandler_Test {
    
    @istest
    public static void setup (){
        
        Case c = new Case();
        Case claim1 = new Case (recordtypeid = CEL_Constants.caseCCareID,Origin='CLI' );
       	Case claim2 = new Case (recordtypeid = CEL_Constants.caseCCareID,Origin='STK' );
	    List <Case> claimsToCreate = new List <Case> ();
        claimsToCreate.add(claim1);
        claimsToCreate.add(claim2);
        insert claimsToCreate;
       
        cel_ccare_ASQ_claim_assesment__c asqAssessment1 = new cel_ccare_ASQ_claim_assesment__c ( cel_claim_ID__c = claim1.id);
        cel_ccare_ASQ_claim_assesment__c asqAssessment2 = new cel_ccare_ASQ_claim_assesment__c ( cel_claim_ID__c = claim2.id);

        List<cel_ccare_ASQ_claim_assesment__c> assessmentsToInsert=new List<cel_ccare_ASQ_claim_assesment__c>();
        assessmentsToInsert.add(asqAssessment1);
        assessmentsToInsert.add(asqAssessment2);
        insert assessmentsToInsert;
        

    }

}