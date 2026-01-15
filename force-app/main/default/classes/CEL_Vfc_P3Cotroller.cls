public class CEL_Vfc_P3Cotroller {
    
   public String searchKey {get;set;}
   public String searchemail {get;set;}
   public List<cel_ccare_quotation_status_client__c> quotationStatus {get;set;}   
   //public List<CEL_QuotationWrap> wrappedquos = new List<CEL_QuotationWrap>();
   //public cel_ccare_quotation_status_client__c selectedOp {get;set;}
   public ApexPages.StandardController stdCntrlr {get; set;}
  

    public CEL_Vfc_P3Cotroller (ApexPages.StandardController controller) {    
        stdCntrlr = controller;
    }
        
    public  void search () {
        
     string searchquery = 'SELECT Id,cel_claim_ID__c, cel_claim_ID__r.CaseNumber ,cel_quotation_client_status__c,cel_defect_detail_name__c,cel_quotation_sent_to_client_date__c  from cel_ccare_quotation_status_client__c  where cel_claim_ID__r.CaseNumber = \''+searchKey+'\'  and cel_claim_ID__r.cel_ccare_client_email__c  = \''+searchemail+'\' ' ;
        
        System.debug(searchquery);
        if(Database.query(searchquery).size()> 0) {
             quotationStatus=  Database.query(searchquery);

        } else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Info, 'No record Found'));
        }
	}
    
    public void saveme () {
        boolean ins  = true;
        for(cel_ccare_quotation_status_client__c q : quotationStatus) {
            if(q.cel_quotation_client_status__c == null || q.cel_quotation_client_status__c == 'PAL') {
                ins = false ;

            }
        }
        
        if(ins) {
            try {
                Update quotationStatus ;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Confirm, 'OH YEEEES'));
            } catch (Exception e) {
                System.debug('Exception occurred '+String.valueOf(e));
            	}
            }else {
            System.debug('test');
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, 'OH NOOOOOO'));
        }
        
        
    }

    
}