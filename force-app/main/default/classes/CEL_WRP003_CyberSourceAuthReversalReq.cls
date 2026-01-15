/**
 * @File Name          : CEL_WRP003_CyberSourceAuthReversalReq.apxc
 * @Description        : Body constructor for SOM->CyberSource
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 22-09-2022
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-09-2022     Pape Babacar DIOUF         Initial Version
 **/
public with sharing class CEL_WRP003_CyberSourceAuthReversalReq {
    public cls_clientReferenceInformation clientReferenceInformation;
    public cls_reversalInformation reversalInformation;
    public class cls_clientReferenceInformation {
        public String code; //TC50171_3ZZZ
    }
    public class cls_reversalInformation {
        public cls_amountDetails amountDetails;
        public String reason; //testing
    }
    public class cls_amountDetails {
        public String totalAmount; //102.21
        public String cel_currency; //
    }
}