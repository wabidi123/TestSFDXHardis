@istest
public class CEL_StoreClaimAssessmentHandler_test {

    @istest 
    public static void setup () {
        Case c = new Case (recordtypeid = CEL_Constants.caseCCareID, cel_ccare_pricing_proposal_P1_local__c = 21);
        insert c ;
        cel_ccare_store_claim_assesment__c  sca = new cel_ccare_store_claim_assesment__c (cel_claim_ID__c = c.id );
        insert sca;
        
    }
}