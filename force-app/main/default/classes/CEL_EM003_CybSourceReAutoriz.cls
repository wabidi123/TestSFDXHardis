/**
 * @File Name          : CEL_EM003_CybSourceReAutoriz.cls
 * @Description        :
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 03-05-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    31/01/2023    Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_EM003_CybSourceReAutoriz {
    /**
     * @author Babacar
     * @date 31/01/2023
     * @description This Methode Allow to build the request body wraper of ReAutorization
     * @param
     **/
    public static CEL_WRP004_CyberSourceReAuthRequest buildCybSourceReAutorizRequest(
        String OrderSummaryId,
        String orderPaymentSummaryId,
        PaymentAuthorization paymentAutoriz
    ) {
        CEL_WRP004_CyberSourceReAuthRequest reAuthRequestWR = new CEL_WRP004_CyberSourceReAuthRequest();

        // clientReferenceInformation
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_clientReferenceInformation clientReferenceInformation = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_clientReferenceInformation();
        clientReferenceInformation.code = paymentAutoriz.AccountId;
        reAuthRequestWR.clientReferenceInformation = clientReferenceInformation;

        // processingInformation
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_processingInformation processingInformation = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_processingInformation();
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_authorizationOptions authorizationOptions = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_authorizationOptions();
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_initiator initiator = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_initiator();
        initiator.type = CEL_OMS_Constants.cybersourceInitiatorTypeMerchant;
        initiator.storedCredentialUsed = true;
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_merchantInitiatedTransaction merchantInitiatedTransaction = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_merchantInitiatedTransaction();
        merchantInitiatedTransaction.reason = CEL_OMS_Constants.cybersourceMerchantInitiatedTransactionReasonReAuth; // ReAuthorization Code
        merchantInitiatedTransaction.previousTransactionId = ''; // TO-DO
        initiator.merchantInitiatedTransaction = merchantInitiatedTransaction;
        authorizationOptions.initiator = initiator;
        processingInformation.authorizationOptions = authorizationOptions;
        reAuthRequestWR.processingInformation = processingInformation;

        // clientReferenceInformation
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_paymentInformation paymentInformation = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_paymentInformation();
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_customer customer = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_customer();
        if (paymentAutoriz.PaymentMethod.ImplementorType == CEL_OMS_Constants.paymentMethodType_card) {
            // CARD Payment Method
            CardPaymentMethod cardPaymentSum = CEL_DM004_CardPaymentMethod.getById(paymentAutoriz.PaymentMethodId);
            customer.id = cardPaymentSum.GatewayToken; // CARD-TOKEN
        } else if (paymentAutoriz.PaymentMethod.ImplementorType == CEL_OMS_Constants.paymentMethodType_digitalWallet) {
            // DIGITAL Wallet (Paypal,...) Payment Method
            DigitalWallet digitalPaymentSum = CEL_DM010_DigitalWallet.getById(paymentAutoriz.PaymentMethodId);
            customer.id = digitalPaymentSum.GatewayToken; // DIGITAL-TOKEN
        } else {
            // After MVP....
            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
                'ReAuthorization of Alternative Payment are not yet implemented',
                orderPaymentSummaryId,
                OrderSummaryId
            );
            insert processE;
            return null;
        }
        paymentInformation.customer = customer;
        reAuthRequestWR.paymentInformation = paymentInformation;

        // orderInformation
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_orderInformation orderInformation = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_orderInformation();
        CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_amountDetails amountDetails = new CEL_WRP004_CyberSourceReAuthRequest.CEL_cls_amountDetails();
        amountDetails.totalAmount = String.valueOf(paymentAutoriz.Amount); // Auth Amount
        amountDetails.cel_currency = paymentAutoriz.CurrencyIsoCode; // Currency Code
        orderInformation.amountDetails = amountDetails;
        reAuthRequestWR.orderInformation = orderInformation;

        return reAuthRequestWR;
    }
}