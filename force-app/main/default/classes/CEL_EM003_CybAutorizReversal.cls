/**
 * @File Name          : CEL_EM003_CybAutorizReversal.cls
 * @Description        :
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 22-09-2022
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    22/09/2022    Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_EM003_CybAutorizReversal {
    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to build the request body wraper of Autorization reversal
     * @param
     **/
    public static CEL_WRP003_CyberSourceAuthReversalReq buildCybSourceAutorizReversalRequest(PaymentAuthorization paymentAutoriz) {
        CEL_WRP003_CyberSourceAuthReversalReq reverseOAuthRequestWR = new CEL_WRP003_CyberSourceAuthReversalReq();
        // clientReferenceInformation
        CEL_WRP003_CyberSourceAuthReversalReq.cls_clientReferenceInformation cri = new CEL_WRP003_CyberSourceAuthReversalReq.cls_clientReferenceInformation();
        cri.code = paymentAutoriz.AccountId;
        reverseOAuthRequestWR.clientReferenceInformation = cri;

        // clientReferenceInformation
        CEL_WRP003_CyberSourceAuthReversalReq.cls_amountDetails ad = new CEL_WRP003_CyberSourceAuthReversalReq.cls_amountDetails();
        ad.totalAmount = String.valueOf(paymentAutoriz.Amount);
        ad.cel_currency = paymentAutoriz.CurrencyIsoCode;

        // reversalInformation
        CEL_WRP003_CyberSourceAuthReversalReq.cls_reversalInformation ri = new CEL_WRP003_CyberSourceAuthReversalReq.cls_reversalInformation();
        ri.amountDetails = ad;
        ri.reason = CEL_OMS_Constants.reason_total_cancelation;
        reverseOAuthRequestWR.reversalInformation = ri;

        return reverseOAuthRequestWR;
    }
}