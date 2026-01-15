/**
 * @File Name          : CEL_EM004_AdyenAuthorizReversal.cls
 * @Description        :
 * @Author             : Quentin Debaudringhien
 * * @Created Date     : 05/06/2023
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 05/06/2023
 * Ver       Date            Author      		    Modification
 * 1.0    05/06/2023   Quentin Debaudringhien         Initial Version
 **/
public class CEL_EM004_AdyenAuthorizReversal {
    /**
     * @author Quentin
     * @date 23/06/2022
     * @description This Methode Allow to build the request body wraper of Autorization reversal
     * @param
     **/
    public static CEL_WRP005_AdyenAuthReversalReq buildAdyenAuthorizReversalRequest(PaymentAuthorization paymentAutoriz) {
        CEL_WRP005_AdyenAuthReversalReq reverseOAuthRequestWR = new CEL_WRP005_AdyenAuthReversalReq();

        PaymentAuthorization pAuthReq = [Select OrderPaymentSummary.OrderSummary.SalesChannel.cel_ext_id__c from PaymentAuthorization Where Id = :paymentAutoriz.Id][0];

        reverseOAuthRequestWR.merchantAccount = pAuthReq.OrderPaymentSummary.OrderSummary.SalesChannel.cel_ext_id__c;
        reverseOAuthRequestWR.originalReference = paymentAutoriz.GatewayRefNumber;

        return reverseOAuthRequestWR;
    }
}