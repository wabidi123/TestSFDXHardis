public class CEL_StoreClaimAssessmentHandler {
    
    
    public CEL_StoreClaimAssessmentHandler(){   
        
    }
    
    public void OnBeforeInsert(List<cel_ccare_store_claim_assesment__c> newItems) {
        
    }
    
    
    public void OnAfterInsert (List<cel_ccare_store_claim_assesment__c> newItems) {
        
        List <cel_ccare_quotation_status_client__c> QuotationStatusToInsert = new List <cel_ccare_quotation_status_client__c>();
        Map<id,List <cel_ccare_store_claim_assesment__c>> MapClaimStoreAssesment = new Map <id,List <cel_ccare_store_claim_assesment__c>>();
        
        List <cel_ccare_store_claim_assesment__c> storeAssesments = [Select id, cel_claim_ID__c,cel_defect_detail_name__c,cel_defect_position_name__c,cel_defect_type_name__c,cel_claim_ID__r.cel_ccare_pricing_proposal_P1_local__c,cel_claim_ID__r.CurrencyIsoCode,cel_price_local__c ,cel_repair_service_name__c
                                                                     from  cel_ccare_store_claim_assesment__c 
                                                                     where id in : newItems
                                                                     and cel_claim_ID__r.cel_ccare_pricing_proposal_P1_local__c != null
                                                                    ];
        
        for(cel_ccare_store_claim_assesment__c sca : storeAssesments ) {
            List<cel_ccare_store_claim_assesment__c> assesments = new List <cel_ccare_store_claim_assesment__c>();
            
            if(MapClaimStoreAssesment.containskey(sca.cel_claim_ID__c)){
                assesments = MapClaimStoreAssesment.get(sca.cel_claim_ID__c) ;
            }
            assesments.add(sca);
            MapClaimStoreAssesment.put(sca.cel_claim_ID__c,assesments);
        }

        for(Id aClaim : MapClaimStoreAssesment.keyset() ){
            for(cel_ccare_store_claim_assesment__c cl :  MapClaimStoreAssesment.get(aClaim) ){
                cel_ccare_quotation_status_client__c  q = new cel_ccare_quotation_status_client__c (cel_claim_ID__c = aClaim,cel_price_local__c = cl.cel_price_local__c,
                                                                                                    cel_defect_detail_name__c = cl.cel_defect_detail_name__c ,
                                                                                                    cel_defect_type_name__c = cl.cel_defect_type_name__c ,
                                                                                                    cel_defect_position_name__c = cl.cel_defect_position_name__c,
                                                                                                    cel_repair_service_name__c = cl.cel_repair_service_name__c,
                                                                                                    CurrencyIsoCode = cl.cel_claim_ID__r.CurrencyIsoCode,
                                                                                                    cel_quotation_client_status__c = 'ARD'  ) ;
                QuotationStatusToInsert.add(q);
            }
        }

        //Insert QuotationStatusToInsert ;
    }    
}