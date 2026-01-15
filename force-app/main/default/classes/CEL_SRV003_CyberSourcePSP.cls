/**
 * @File Name          : CEL_SRV003_CyberSourcePSP.cls
 * @Description        :
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 20-11-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    22/09/2022   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_SRV003_CyberSourcePSP {
    /**
     * @author Babacar
     * @date 22/09/2022
     * @description This Methode Allow to call CyberSoucre for Authorization Reversal
     * @param
     **/
    @future(callout=true)
    public static void reverseAuthoriz_Future(String OrderSummaryId, String orderPaymentSummaryId) {
        try {
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
            Nebula.Logger.setScenario('Cybersource auth reversal de ' + orderSum.OrderNumber);
            Nebula.Logger.info('Cybersource Auth reversal de ' + orderSum.OrderNumber, OrderSummaryId);
            reverseAuthorization(OrderSummaryId, orderPaymentSummaryId);
            Nebula.Logger.info('Finishing Auth reversal');
            Nebula.Logger.saveLog();
        } catch (Exception e) {
            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
            Nebula.Logger.info('Auth reversal error');
            Nebula.Logger.saveLog();
        }
    }

    /**
     * @author Babacar
     * @date 22/09/2022
     * @description This Methode Allow to call CyberSoucre for Authorization Reversal
     * @param
     **/
    private static void reverseAuthorization(String OrderSummaryId, String orderPaymentSummaryId) {
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
        OrderPaymentSummary orderPaymentSum = CEL_DM014_OrderPaymentSummary.getById(orderPaymentSummaryId);

        // Get Payment Authorization Id
        String autorizationNumber;
        PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSummaryId }).get(0);

        if (orderPaymentSum.PaymentMethod.ImplementorType == 'CardPaymentMethod') {
            // API Params
            Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
            CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.CYBERSOURCE_AUTHORIZATION_REVERSAL);

            // Payment configuration Param
            Map<String, cybs__Payment_Configuration__mdt> cybSourcePaymentConfMap = CEL_HTTP_Utils.getCybSourcePaymentConfMap();
            cybs__Payment_Configuration__mdt paymentConf = cybSourcePaymentConfMap.get(orderSum.SalesChannel.SalesChannelName);

            String keyId;
            String secretId;
            String merchantId;
            if (!Test.isRunningTest()) {
                // Payment Credentials
                keyId = paymentConf.cybs__REST_Key_ID__c;
                secretId = paymentConf.cybs__REST_Shared_Key__c;
                merchantId = paymentConf.cybs__Merchant_ID__c;
            } else {
                // Variable de test
                keyId = 'fd51913b-ffd0-4c5c-bc3f-b8ee34913a2e';
                secretId = 'y3N3PoBHvudHvmeCQtkYBiQRW6j5zoxsNY/kTtoulV4=';
                merchantId = 'celine_ecommerce_fr';
            }

            // other Param
            String requestDate = CEL_SRV003_CBS_OAuthUtils.getDate();
            String host = CEL_OMS_Utils.getCyberSourceHostWithoutHttps();
            String endpoint = String.format(param.CEL_Endpoint__c, new List<Object>{ paymentAutoriz.GatewayRefNumber });

            // Request Body
            CEL_WRP003_CyberSourceAuthReversalReq reverseOAuthRequestWR = CEL_EM003_CybAutorizReversal.buildCybSourceAutorizReversalRequest(
                paymentAutoriz
            );
            String jsonBody = JSON.serialize(reverseOAuthRequestWR, true).replaceAll('cel_', '');

            // header
            Map<String, String> headers = new Map<String, String>();
            headers.put('Content-Type', param.CEL_Content_Type__c);
            headers.put('v-c-merchant-id', merchantId);
            headers.put('date', requestDate);
            headers.put('Host', host);
            headers.put('Digest', CEL_SRV003_CBS_OAuthUtils.getDigest(jsonBody));
            headers.put(
                'Signature',
                CEL_SRV003_CBS_OAuthUtils.getSignatureHeader(
                    'POST',
                    host,
                    endpoint.substringAfterLast('callout:CEL_CyberSourcePSP'),
                    requestDate,
                    jsonBody,
                    merchantId,
                    keyId,
                    secretId
                )
            );

            // Call
            HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
                endpoint,
                headers,
                jsonBody,
                (Integer) param.CEL_TimeOut__c,
                param.CEL_is_Save_Log_Mode__c
            );

            if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_CREATED) {
                //Update payment autorization
                paymentAutoriz.Status = CEL_OMS_Constants.status_canceled;
                update paymentAutoriz;
            } else if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_BAD_REQUEST) {
                //Create Process Exception
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(httpResponse.getBody());
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
                    'Reversal Autorization (Already reversed) : ' + responseMap.get('Message'),
                    String.valueOf(responseMap),
                    orderPaymentSummaryId,
                    OrderSummaryId
                );
                insert processE;
            } else {
                //Create Process Exception
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
                    httpResponse.getBody(),
                    orderPaymentSummaryId,
                    OrderSummaryId
                );
                insert processE;
            }
        } else if (orderPaymentSum.PaymentMethod.ImplementorType == 'DigitalWallet') {
            // REVERSAL PAYPAL DIGITAL WALLET
            CEL_OMS_SOAP_REVERSAL.callCybersourceSoap(orderSum, paymentAutoriz);
        }
    }

    /**
     * @author Babacar
     * @date 22/09/2022
     * @description This Methode Allow to call CyberSoucre for re-Authorization
     * @param
     **/
    @future(callout=true)
    public static void reAuthorization_Future(String orderSummaryId, String fulfillmentOrderId, String orderPaymentSummaryId) {
        try {
            reAuthorization(OrderSummaryId, fulfillmentOrderId, orderPaymentSummaryId);
        } catch (Exception e) {
            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                orderPaymentSummaryId,
                OrderSummaryId
            );
            insert processE;
        }
    }

    /**
     * @author Babacar
     * @date 31/01/2023
     * @description This Methode Allow to call CyberSoucre for re-Authorization
     * @param
     **/
    private static void reAuthorization(String orderSummaryId, String fulfillmentOrderId, String orderPaymentSummaryId) {
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);

        // Get Payment Authorization Id
        PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSummaryId }).get(0);

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.CYBERSOURCE_RE_AUTHORIZATION);

        // Payment configuration Param
        Map<String, cybs__Payment_Configuration__mdt> cybSourcePaymentConfMap = CEL_HTTP_Utils.getCybSourcePaymentConfMap();
        cybs__Payment_Configuration__mdt paymentConf = cybSourcePaymentConfMap.get(orderSum.SalesChannel.SalesChannelName);

        String keyId;
        String secretId;
        String merchantId;
        if (!Test.isRunningTest()) {
            // Payment Credentials
            keyId = paymentConf.cybs__REST_Key_ID__c;
            secretId = paymentConf.cybs__REST_Shared_Key__c;
            merchantId = paymentConf.cybs__Merchant_ID__c;
        } else {
            // Variable de test
            keyId = 'fd51913b-ffd0-4c5c-bc3f-b8ee34913a2e';
            secretId = 'y3N3PoBHvudHvmeCQtkYBiQRW6j5zoxsNY/kTtoulV4=';
            merchantId = 'celine_ecommerce_fr';
        }

        // other Param
        String requestDate = CEL_SRV003_CBS_OAuthUtils.getDate();
        String host = CEL_OMS_Utils.getCyberSourceHostWithoutHttps();
        String endpoint = param.CEL_Endpoint__c;

        // Request Body
        CEL_WRP004_CyberSourceReAuthRequest reAuthRequestWR = CEL_EM003_CybSourceReAutoriz.buildCybSourceReAutorizRequest(
            orderSummaryId,
            orderPaymentSummaryId,
            paymentAutoriz
        );
        String jsonBody = JSON.serialize(reAuthRequestWR, true).replaceAll('cel_', '');

        // header
        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', param.CEL_Content_Type__c);
        headers.put('v-c-merchant-id', merchantId);
        headers.put('date', requestDate);
        headers.put('Host', host);
        headers.put('Digest', CEL_SRV003_CBS_OAuthUtils.getDigest(jsonBody));
        headers.put(
            'Signature',
            CEL_SRV003_CBS_OAuthUtils.getSignatureHeader(
                'POST',
                host,
                endpoint.substringAfterLast('callout:CEL_CyberSourcePSP'),
                requestDate,
                jsonBody,
                merchantId,
                keyId,
                secretId
            )
        );

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            endpoint,
            headers,
            jsonBody,
            (Integer) param.CEL_TimeOut__c,
            param.CEL_is_Save_Log_Mode__c
        );
        // Create PGL
        PaymentGatewayLog PGLog = new PaymentGatewayLog();

        if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_CREATED) {
            // Parse Response Body
            CEL_WRP004_CyberSourceReAuthResponse responseWrp = CEL_WRP004_CyberSourceReAuthResponse.parse(httpResponse.getBody());

            //Update old payment autorization status to Cancel
            paymentAutoriz.Status = CEL_OMS_Constants.status_canceled;
            update paymentAutoriz;

            // Create a new Payment Authorization
            PaymentAuthorization newPaymentAutoriz = new PaymentAuthorization();
            newPaymentAutoriz.AccountId = paymentAutoriz.AccountId;
            newPaymentAutoriz.Amount = paymentAutoriz.Amount;
            newPaymentAutoriz.CurrencyIsoCode = paymentAutoriz.CurrencyIsoCode;
            newPaymentAutoriz.Date = paymentAutoriz.Date;
            newPaymentAutoriz.GatewayAuthCode = paymentAutoriz.GatewayAuthCode;
            newPaymentAutoriz.ProcessingMode = paymentAutoriz.ProcessingMode;
            //reference and relationship
            newPaymentAutoriz.OrderPaymentSummaryId = paymentAutoriz.OrderPaymentSummaryId;
            newPaymentAutoriz.PaymentGatewayId = paymentAutoriz.PaymentGatewayId;
            newPaymentAutoriz.PaymentGroupId = paymentAutoriz.PaymentGroupId;
            newPaymentAutoriz.PaymentMethodId = paymentAutoriz.PaymentMethodId;
            newPaymentAutoriz.cel_previous_authorization__c = paymentAutoriz.Id;
            // Others
            newPaymentAutoriz.GatewayRefNumber = responseWrp.id; // GatewayRefNumber
            newPaymentAutoriz.Status = CEL_OMS_Constants.payment_status_processed;

            // insert new Authorization
            insert newPaymentAutoriz;

            //Payment gateway log for success
            PGLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
                paymentAutoriz.GatewayAuthCode,
                String.valueOf(paymentAutoriz.OrderPaymentSummaryId),
                String.valueOf(paymentAutoriz.PaymentGatewayId),
                CEL_OMS_Constants.interaction_type_authorization,
                CEL_OMS_Constants.interaction_status_success,
                responseWrp.id, // GatewayRefNumber
                'reAuth successful',
                jsonBody,
                httpResponse.getBody()
            );

            insert PGLog;
            // Update fulfillment payment status
            FulfillmentOrder fulfillmentOrder = new FulfillmentOrder(
                Id = fulfillmentOrderId,
                cel_capture_status__c = CEL_OMS_Constants.captureStatus_needReAuth
            );
            update fulfillmentOrder;
        } else {
            if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_BAD_REQUEST) {
                // Parse Response Body
                CEL_WRP004_CyberSourceReAuthResponse responseWrp = CEL_WRP004_CyberSourceReAuthResponse.parse(httpResponse.getBody());
                //Create Process Exception
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(httpResponse.getBody());
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE,
                    'ReAuthorization : ' + responseMap.get('Message'),
                    String.valueOf(responseMap),
                    orderPaymentSummaryId,
                    OrderSummaryId
                );
                insert processE;
                //Payment gateway log for error
                PGLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
                    paymentAutoriz.GatewayAuthCode,
                    String.valueOf(paymentAutoriz.OrderPaymentSummaryId),
                    String.valueOf(paymentAutoriz.PaymentGatewayId),
                    CEL_OMS_Constants.interaction_type_authorization,
                    CEL_OMS_Constants.interaction_status_failed,
                    responseWrp.id, // GatewayRefNumber
                    'reAuth failed',
                    jsonBody,
                    httpResponse.getBody()
                );

                insert PGLog;
            } else {
                // Parse Response Body
                CEL_WRP004_CyberSourceReAuthResponse responseWrp = CEL_WRP004_CyberSourceReAuthResponse.parse(httpResponse.getBody());
                //Create Process Exception
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE,
                    httpResponse.getBody(),
                    orderPaymentSummaryId,
                    OrderSummaryId
                );
                insert processE;
                // Payment gateway log for error
                PGLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
                    paymentAutoriz.GatewayAuthCode,
                    String.valueOf(paymentAutoriz.OrderPaymentSummaryId),
                    String.valueOf(paymentAutoriz.PaymentGatewayId),
                    CEL_OMS_Constants.interaction_type_authorization,
                    CEL_OMS_Constants.interaction_status_failed,
                    responseWrp.id, // GatewayRefNumber
                    'reAuth failed',
                    jsonBody,
                    httpResponse.getBody()
                );
                insert PGLog;
            }

            // Update fulfillment payment status
            FulfillmentOrder fulfillmentOrder = new FulfillmentOrder(
                Id = fulfillmentOrderId,
                cel_capture_status__c = CEL_OMS_Constants.captureStatus_captureFailed
            );
            update fulfillmentOrder;
        }
    }

    /**
     * @author Quentin
     * @date 22/09/2022
     * @description This Methode Allow to call CyberSource for Transaction details
     * @param
     **/
    @future(callout=true)
    public static void transactionDetails_future(String fulfillmentOrderId, String transactionId) {
        try {
            transactionDetails(fulfillmentOrderId, transactionId);
        } catch (Exception e) {
        }
    }
    /**
     * @author Quentin
     * @date 22/09/2022
     * @description This Methode Allow to call CyberSource for Transaction details
     * @param
     **/
    public static String transactionDetails(String fulfillmentOrderId, String transactionId) {
        //FO Datas
        FulfillmentOrder FOSum = CEL_DM003_FulfillmentOrder.getById(fulfillmentOrderId);
        Nebula.Logger.setScenario('Payment Capture recovery de ' + FOSum.FulfillmentOrderNumber);
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(FOSum.OrderSummaryId);

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.CYBERSOURCE_TRANSACTION_DETAILS);

        // Payment configuration Param
        Map<String, cybs__Payment_Configuration__mdt> cybSourcePaymentConfMap = CEL_HTTP_Utils.getCybSourcePaymentConfMap();
        cybs__Payment_Configuration__mdt paymentConf = cybSourcePaymentConfMap.get(orderSum.SalesChannel.SalesChannelName);

        String keyId;
        String secretId;
        String merchantId;
        if (!Test.isRunningTest()) {
            // Payment Credentials
            keyId = paymentConf.cybs__REST_Key_ID__c;
            secretId = paymentConf.cybs__REST_Shared_Key__c;
            merchantId = paymentConf.cybs__Merchant_ID__c;
        } else {
            // Variable de test
            keyId = 'fd51913b-ffd0-4c5c-bc3f-b8ee34913a2e';
            secretId = 'y3N3PoBHvudHvmeCQtkYBiQRW6j5zoxsNY/kTtoulV4=';
            merchantId = 'celine_ecommerce_fr';
        }
        // other Param
        String requestDate = CEL_SRV003_CBS_OAuthUtils.getDate();
        String host = CEL_OMS_Utils.getCyberSourceHostWithoutHttps();
        String endpoint = String.format(param.CEL_Endpoint__c, new List<Object>{ transactionId });

        // header
        Map<String, String> headers = new Map<String, String>();
        headers.put('v-c-merchant-id', merchantId);
        headers.put('date', requestDate);
        headers.put('Host', host);
        headers.put(
            'Signature',
            CEL_SRV003_CBS_OAuthUtils.getSignatureHeader(
                'GET',
                host,
                endpoint.substringAfterLast('callout:CEL_CyberSourcePSP'),
                requestDate,
                null,
                merchantId,
                keyId,
                secretId
            )
        );

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutGet(endpoint, headers, (Integer) param.CEL_TimeOut__c, param.CEL_is_Save_Log_Mode__c);

        //Payment gatewayLog
        PaymentGatewayLog PGLog = new PaymentGatewayLog();
        if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_CREATED || httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
            CEL_WRP006_CybersourceTransactionResp responseWrp = CEL_WRP006_CybersourceTransactionResp.parse(httpResponse.getBody());

            if (
                responseWrp.applicationInformation.applications[0] != null &&
                responseWrp.applicationInformation.applications.size() > 0 &&
                responseWrp.applicationInformation.applications[0].reasonCode == '100' &&
                responseWrp.applicationInformation.applications[0].name == 'ics_bill' &&
                (responseWrp.applicationInformation.applications[0].status == CEL_OMS_Constants.cybersource_pending ||
                responseWrp.applicationInformation.applications[0].status == CEL_OMS_Constants.cybersource_transmitted)
            ) {
                if (FOSum.GrandTotalAmount == decimal.valueOf(responseWrp.orderInformation.amountDetails.totalAmount)) {
                    //get old Payment authorization
                    PaymentAuthorization oldPaymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(
                            new Set<Id>{ orderSum.OrderPaymentSummaries.get(0).Id }
                        )
                        .get(0);

                    // Create a new Payment method based on cyb response
                    CardPaymentMethod newCardPaymentMethod = new CardPaymentMethod();
                    newCardPaymentMethod.CardType = responseWrp.processingInformation.paymentSolution;
                    newCardPaymentMethod.InputCardNumber = '###########' + responseWrp.paymentInformation.card.suffix.trim();
                    newCardPaymentMethod.CardHolderName =
                        responseWrp.orderInformation.billTo.firstName.toLowerCase().capitalize() +
                        ' ' +
                        responseWrp.orderInformation.billTo.lastName.toLowerCase().capitalize();
                    //Payment card expiry date
                    String expiryYear = responseWrp.paymentInformation.card.expirationYear.trim();
                    newCardPaymentMethod.ExpiryYear = (expiryYear.length() == 4) ? Integer.valueOf(expiryYear) : Integer.valueOf('20' + expiryYear);
                    newCardPaymentMethod.ExpiryMonth = Integer.valueOf(responseWrp.paymentInformation.card.expirationMonth.trim());
                    newCardPaymentMethod.CardCategory = 'CreditCard';
                    newCardPaymentMethod.Status = 'Active';
                    newCardPaymentMethod.AccountId = orderSum.AccountId;
                    newCardPaymentMethod.ProcessingMode = 'External';
                    newCardPaymentMethod.PaymentGatewayId = oldPaymentAutoriz.PaymentGatewayId;
                    insert newCardPaymentMethod;

                    // Create a new Payment Authorization
                    PaymentAuthorization newPaymentAutoriz = new PaymentAuthorization();
                    newPaymentAutoriz.AccountId = orderSum.AccountId;
                    newPaymentAutoriz.Amount = FOSum.GrandTotalAmount;
                    newPaymentAutoriz.CurrencyIsoCode = FOSum.CurrencyIsoCode;
                    newPaymentAutoriz.Date = System.now();
                    newPaymentAutoriz.ProcessingMode = oldPaymentAutoriz.ProcessingMode;
                    //reference and relationship
                    newPaymentAutoriz.PaymentGatewayId = oldPaymentAutoriz.PaymentGatewayId;
                    newPaymentAutoriz.PaymentGroupId = oldPaymentAutoriz.PaymentGroupId;
                    newPaymentAutoriz.PaymentMethodId = newCardPaymentMethod.Id;
                    newPaymentAutoriz.cel_previous_authorization__c = oldPaymentAutoriz.Id;
                    // Others
                    newPaymentAutoriz.GatewayRefNumber = responseWrp.rootId; // GatewayRefNumber
                    newPaymentAutoriz.Status = CEL_OMS_Constants.payment_status_processed;
                    insert newPaymentAutoriz;

                    // Create new payment
                    Payment newPayment = new Payment();
                    newPayment.AccountId = orderSum.AccountId;
                    newPayment.Status = CEL_OMS_Constants.payment_status_processed;
                    newPayment.Amount = decimal.valueOf(responseWrp.orderInformation.amountDetails.totalAmount);
                    newPayment.Type = CEL_OMS_Constants.interaction_type_capture;
                    newPayment.CurrencyIsoCode = FOSum.CurrencyIsoCode;
                    newPayment.PaymentAuthorizationId = newPaymentAutoriz.Id;
                    newPayment.PaymentMethodId = newCardPaymentMethod.Id;
                    newPayment.PaymentGroupId = oldPaymentAutoriz.PaymentGroupId;
                    newPayment.ProcessingMode = 'External';
                    newPayment.EffectiveDate = System.now();
                    insert newPayment;

                    //Update FO information
                    FOSum.cel_capture_status__c = CEL_OMS_Constants.captureStatus_captured;
                    FOSum.cel_capture_status_exported__c = false;
                    update FOSum;

                    // Create new Order payment summary
                    ConnectApi.CreateOrderPaymentSummaryInputRepresentation orderPaymentSummaryInput = new ConnectApi.CreateOrderPaymentSummaryInputRepresentation();
                    orderPaymentSummaryInput.orderSummaryId = orderSum.Id;
                    List<String> paymentList = new List<String>();
                    paymentList.add(newPayment.Id);
                    orderPaymentSummaryInput.paymentIds = paymentList;
                    orderPaymentSummaryInput.PaymentAuthorizationId = newPaymentAutoriz.Id;
                    ConnectApi.CreateOrderPaymentSummaryOutputRepresentation result = ConnectAPI.OrderPaymentSummary.createOrderPaymentSummary(
                        orderPaymentSummaryInput
                    );

                    //Update OPS fullname
                    update new OrderPaymentSummary(
                        Id = result.orderPaymentSummaryId,
                        FullName = responseWrp.orderInformation.billTo.firstName.toLowerCase().capitalize() +
                            ' ' +
                            responseWrp.orderInformation.billTo.lastName.toLowerCase().capitalize()
                    );
                    //GET PE associed with Capture failed and close it
                    ProcessException[] existingPE = CEL_DM009_ProcessExcept.getOpenPE_ByFulfillmentIdsAndType(
                        new List<String>{ FOSum.Id },
                        CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE
                    );
                    List<ProcessException> listPEToUpdate = new List<ProcessException>();
                    if (!existingPE.isEmpty()) {
                        for (ProcessException pe : existingPE) {
                            pe.Status = CEL_OMS_Constants.status_resolved;
                            listPEToUpdate.add(pe);
                        }
                    }

                    if (listPEToUpdate != null && listPEToUpdate.size() > 0) {
                        update listPEToUpdate;
                    }

                    // Create Payment gateway log
                    PGLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
                        oldPaymentAutoriz.GatewayAuthCode,
                        String.valueOf(result.orderPaymentSummaryId),
                        String.valueOf(oldPaymentAutoriz.PaymentGatewayId),
                        CEL_OMS_Constants.interaction_type_capture,
                        CEL_OMS_Constants.interaction_status_success,
                        responseWrp.rootId, // GatewayRefNumber
                        'Manual Capture Success',
                        '',
                        httpResponse.getBody()
                    );
                    insert PGLog;

                    return CEL_OMS_Constants.captureRecoveryStatus_OK;
                } else {
                    //IF FO TOTAL AMOUNT DOES NOT MATCH CAPTURE AMOUNT
                    return CEL_OMS_Constants.captureRecoveryStatus_KOAmountNotEqual;
                }
            }
        } else if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_NOT_FOUND) {
            //Update FO manual capture satus to not found
            return CEL_OMS_Constants.captureRecoveryStatus_KONotFound;
        } else {
            // OTHER ERROR
            return CEL_OMS_Constants.captureRecoveryStatus_KONotFound;
        }
        return CEL_OMS_Constants.captureRecoveryStatus_KONotFound;
    }
}