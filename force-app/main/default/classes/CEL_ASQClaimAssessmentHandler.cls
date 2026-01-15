public class CEL_ASQClaimAssessmentHandler {

   public static Boolean QuotationStatusFired = True ;
    
    public CEL_ASQClaimAssessmentHandler(){       
        /* This Trigger does not fire the quotation status trigger */
    	QuotationStatusFired = false;
    }
    
    public void OnBeforeInsert(List<cel_ccare_ASQ_claim_assesment__c> newItems) {
        
    }
    
    
    public void OnAfterInsert (List<cel_ccare_ASQ_claim_assesment__c> newItems) {
        
        List <cel_ccare_quotation_status_client__c> QuotationStatusToInsert = new List <cel_ccare_quotation_status_client__c>();
        Map<id,List <cel_ccare_ASQ_claim_assesment__c>> MapClaimASQAssesment = new Map <id,List <cel_ccare_ASQ_claim_assesment__c>>();
        
        List <cel_ccare_ASQ_claim_assesment__c> ASQAssesments = [Select id, cel_claim_ID__c,
                                                                 cel_defect_detail_name__c,cel_defect_position_name__c,cel_defect_type_name__c,cel_claim_ID__r.cel_ccare_pricing_proposal_P1_local__c,
                                                                 	 cel_claim_ID__r.Origin,cel_claim_ID__r.CurrencyIsoCode ,cel_price_local__c,cel_repair_service_name__c
                                                                 	from  cel_ccare_ASQ_claim_assesment__c 
                                                                     where id in : newItems
                                                                     and cel_claim_ID__r.cel_ccare_pricing_proposal_P1_local__c = null
                                                                    ];
        
        for(cel_ccare_ASQ_claim_assesment__c sca : ASQAssesments ) {
            List<cel_ccare_ASQ_claim_assesment__c> assesments = new List <cel_ccare_ASQ_claim_assesment__c>();
            
            if(MapClaimASQAssesment.containskey(sca.cel_claim_ID__c)){
                assesments = MapClaimASQAssesment.get(sca.cel_claim_ID__c) ;
            }
            assesments.add(sca);
            MapClaimASQAssesment.put(sca.cel_claim_ID__c,assesments);
        }
                
        for(Id aClaim : MapClaimASQAssesment.keyset() ){
            for(cel_ccare_ASQ_claim_assesment__c cl :  MapClaimASQAssesment.get(aClaim) ){
                cel_ccare_quotation_status_client__c  q  = new cel_ccare_quotation_status_client__c();
				q.cel_price_local__c = cl.cel_price_local__c ;  
                q.cel_claim_ID__c = aClaim ;
                q.cel_defect_detail_name__c = cl.cel_defect_detail_name__c ;
                q.cel_defect_type_name__c = cl.cel_defect_type_name__c ;
                q.cel_defect_position_name__c = cl.cel_defect_position_name__c;
                q.cel_repair_service_name__c = cl.cel_repair_service_name__c;
                q.CurrencyIsoCode = cl.cel_claim_ID__r.CurrencyIsoCode;

                if(cl.cel_claim_ID__r.Origin == 'CLI'){
                    q.cel_quotation_client_status__c = 'PAL' ;

                } else if (cl.cel_claim_ID__r.Origin == 'STK'){
                    q.cel_quotation_client_status__c = 'ARD'   ;
                }
                QuotationStatusToInsert.add(q);
            }
        }        
    }    
}