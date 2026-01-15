@istest
public class CEL_RCClaimAssessmentHandler_Test {
    
    @istest
    public static void setup() {
        
        Case c = new Case();
        insert c;
        cel_ccare_RC_claim_assesment__c ca = new cel_ccare_RC_claim_assesment__c (cel_claim_ID__c = c.id);
        insert ca;
    }

}