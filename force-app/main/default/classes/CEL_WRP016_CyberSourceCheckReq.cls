/**
 * @description       : CEL_WRP016_CyberSourceCheckReq wrapper to call CYB check Status WS
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 26-03-2025
 * @last modified by  : Foued ELGUENBRI 
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   26-03-2025   Foued ELGUENBRI   Initial Version
**/
public with sharing class CEL_WRP016_CyberSourceCheckReq {
    public String ics_applications;
    public String ap_initiate_request_id;
    public String ap_payment_type;
    public String merchant_id;
    public String merchant_ref_number;
}