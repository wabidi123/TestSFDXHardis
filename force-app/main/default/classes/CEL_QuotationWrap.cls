public class CEL_QuotationWrap {
    

    public cel_ccare_quotation_status_client__c obj { get; set; }
    public Boolean selected { get; set; }

    public CEL_QuotationWrap(cel_ccare_quotation_status_client__c quo) {
        this.obj = quo;
        this.selected = false;
    }


}