/**
 * @File Name          : CEL_SRV007_AdyenPSP.cls
 * @Description        :
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 20-11-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    05/06/2023   Quentin Debaudringhien          Initial Version
 **/
public with sharing class CEL_SRV007_AdyenPSP {
    /**
     * @author Quentin
     * @date 22/09/2022
     * @description This Methode Allow to call Adyen for Authorization Reversal
     * @param
     **/
    @future(callout=true)
    public static void reverseAuthoriz_Future(String OrderSummaryId, String orderPaymentSummaryId) {
        try {
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
            Nebula.Logger.setScenario('reverse auth de l\'OS ' + orderSum.OrderNumber);
            Nebula.Logger.info('Auth reversal Adyen', OrderSummaryId);
            reverseAuthorization(OrderSummaryId, orderPaymentSummaryId);
            Nebula.Logger.info('Finishing Auth reversal Adyen');
            Nebula.Logger.saveLog();
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
            Nebula.Logger.info('Finishing Auth reversal Adyen with error');
            Nebula.Logger.saveLog();
        }
    }

    /**
     * @author Quentin
     * @date 22/09/2022
     * @description This Methode Allow to call Adyen for Authorization Reversal
     * @param
     **/
    private static void reverseAuthorization(String OrderSummaryId, String orderPaymentSummaryId) {
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);

        // Get Payment Authorization Id
        String autorizationNumber;
        PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSummaryId }).get(0);

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.ADYEN_AUTHORIZATION_REVERSAL);

        String endpoint = param.CEL_Endpoint__c;

        // Request Body
        CEL_WRP005_AdyenAuthReversalReq reverseOAuthRequestWR = CEL_EM004_AdyenAuthorizReversal.buildAdyenAuthorizReversalRequest(paymentAutoriz);
        String jsonBody = JSON.serialize(reverseOAuthRequestWR, true).replaceAll('cel_', '');

        // header
        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', param.CEL_Content_Type__c);

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            endpoint,
            headers,
            jsonBody,
            (Integer) param.CEL_TimeOut__c,
            param.CEL_is_Save_Log_Mode__c
        );

        if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_CREATED || httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
            //Update payment autorization
            // paymentAutoriz.Status = CEL_OMS_Constants.status_canceled;
            paymentAutoriz.cel_auth_reversal_triggered__c = true;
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
    }

    /**
     * @author Ismail MALLEK
     * @date 24/10/2023
     * @description This Methode Allow to call Adyen for re-Authorization
     * @param
     **/
    @future(callout=true)
    public static void reAuthorization_Future(String OrderSummaryId, String orderPaymentSummaryId) {
        Nebula.Logger.info('Adyen re-Authorization Start', OrderSummaryId);
        try {
            reAuthorization(OrderSummaryId, orderPaymentSummaryId);
            Nebula.Logger.info('Finishing re-Authorization Adyen');
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                orderPaymentSummaryId,
                OrderSummaryId
            );
            insert processE;
            Nebula.Logger.error('Finishing re-Authorization Adyen with error' + e);
        }
        Nebula.Logger.saveLog();
    }

    /**
     * @author Ismail MALLEK
     * @date 24/10/2023
     * @description This Methode Allow to call Adyen for re-Authorization
     * @param
     **/
    private static void reAuthorization(String OrderSummaryId, String orderPaymentSummaryId) {
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);

        Nebula.Logger.setScenario('Adyen re-Authorization ' + orderSum.OrderNumber);

        // Get Payment Authorization Id
        String autorizationNumber;
        PaymentAuthorization paymentAutoriz = CEL_DM008_PaymentAuthorization.getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSummaryId }).get(0);

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.ADYEN_RE_AUTHORIZATION);

        String endpoint = param.CEL_Endpoint__c;

        // Request Body
        CEL_WRP008_AdyenReAuthRequest reAuthRequestWR = CEL_EM005_AdyenReAuthorization.buildAdyenReAuthorizationRequest(paymentAutoriz, orderSum);
        String jsonBody = JSON.serialize(reAuthRequestWR, true).replaceAll('cel_', '');

        // header
        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', param.CEL_Content_Type__c);

        if (!Test.isRunningTest()) {
            headers.put('x-API-key', param.CEL_Application_Key__c);
        } else {
            headers.put('x-API-key', 'AQEohmfxLo/PbBJLw0m/n3Q5qf3Va45B-4tJyOvA3/NU7d6n');
        }

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            endpoint,
            headers,
            jsonBody,
            (Integer) param.CEL_TimeOut__c,
            param.CEL_is_Save_Log_Mode__c
        );

        if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
            // Parse Response Body
            CEL_WRP008_AdyenReAuthResponse responseWrp = CEL_WRP008_AdyenReAuthResponse.parse(httpResponse.getBody());

            if (responseWrp.resultCode == 'Authorised') {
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
                newPaymentAutoriz.GatewayRefNumber = responseWrp.pspReference; // GatewayRefNumber
                newPaymentAutoriz.Status = CEL_OMS_Constants.PAYMENT_AUTH_STATUS_DRAFT;
                newPaymentAutoriz.EffectiveDate = System.today();
                newPaymentAutoriz.GatewayRefDetails = paymentAutoriz.GatewayRefDetails;
                // insert new Authorization
                insert newPaymentAutoriz;

                //Payment gateway log for success
                createAdyenReAuthPGL(newPaymentAutoriz, jsonBody, httpResponse, 'Re-Auth received');

                // Update re-auth status
                OrderPaymentSummary ops = [SELECT Id, cel_reauth_status__c FROM OrderPaymentSummary WHERE Id = :orderPaymentSummaryId LIMIT 1];
                ops.cel_reauth_status__c = CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_PENDING;
                update ops;
            }
        } else {
            OrderPaymentSummary ops = [SELECT Id, cel_reauth_status__c FROM OrderPaymentSummary WHERE OrderSummaryId = :OrderSummaryId LIMIT 1];
            ops.cel_reauth_status__c = CEL_OMS_Constants.ADYEN_RE_AUTH_STATUS_FAILED;
            update ops;

            //Create PaymentGatewayLog for failed
            createAdyenReAuthPGL(paymentAutoriz, jsonBody, httpResponse, 'Re-Auth failed');

            // Update fulfillment payment status
            CEL_OMS_Utils.updateFulfillmentPaymentStatus(paymentAutoriz.GatewayRefNumber, CEL_OMS_Constants.captureStatus_captureFailed);

            if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_BAD_REQUEST) {
                //Create Process Exception
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(httpResponse.getBody());
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE,
                    String.valueOf(responseMap.get('Message')),
                    String.valueOf(responseMap),
                    orderPaymentSummaryId,
                    OrderSummaryId
                );
                insert processE;
                Nebula.Logger.error('Finishing re-Authorization Adyen with error' + responseMap.get('Message'));
            } else {
                //Create Process Exception
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE,
                    httpResponse.getBody(),
                    orderPaymentSummaryId,
                    OrderSummaryId
                );
                insert processE;
                Nebula.Logger.error('Finishing re-Authorization Adyen with error: Adyen Integration Exception');
            }
        }
    }

    private static void createAdyenReAuthPGL(PaymentAuthorization paymentAutoriz, String jsonBody, HttpResponse httpResponse, String reauthStatus) {
        //Payment gateway log
        PaymentGatewayLog pgLog = CEL_OMS_Utils.createPaymentGatewayLogWithReturn(
            paymentAutoriz.GatewayAuthCode,
            String.valueOf(paymentAutoriz.OrderPaymentSummaryId),
            String.valueOf(paymentAutoriz.PaymentGatewayId),
            CEL_OMS_Constants.interaction_type_authorization,
            CEL_OMS_Constants.interaction_status_failed,
            paymentAutoriz.GatewayRefNumber,
            reauthStatus,
            jsonBody,
            httpResponse.getBody()
        );
        pglog.ReferencedEntityId = paymentAutoriz.Id;

        insert pgLog;
    }

    /**
     * @description
     * @author Quentin Debauaudringhien | 26-01-2024
     * @param OrderSummaryId
     **/
    public static void forcePBLExpiration(String OrderSummaryId) {
        List<cel_payment_link__c> listPBLToUpdate = new List<cel_payment_link__c>();
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
        // Get Payment link
        cel_payment_link__c paymentLink = CEL_DM019_PaymentLink.getByOrderSummary(OrderSummaryId);
        if (paymentLink != null) {
            Nebula.Logger.setScenario('Adyen force PBL expiration on OS : ' + orderSum.OrderNumber);
            Nebula.Logger.info('Begining force PBLExpiration');

            // API Params
            Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
            CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.ADYEN_PBL);

            String endpoint = String.format(param.CEL_Endpoint__c, new List<Object>{ paymentLink.cel_psp_pbl_id__c });

            // Request Body
            String jsonBody = JSON.serialize(new Map<String, Object>{ 'status' => 'expired' });

            // header
            Map<String, String> headers = new Map<String, String>();
            headers.put('Content-Type', param.CEL_Content_Type__c);

            if (!Test.isRunningTest()) {
                headers.put('x-API-key', param.CEL_Application_Key__c);
            } else {
                headers.put('x-API-key', 'AQEohmfxLo/PbBJLw0m/n3Q5qf3Va45B-4tJyOvA3/NU7d6n');
            }

            // Call
            HttpResponse httpResponse = CEL_HTTP_Utils.calloutPatch(
                endpoint,
                headers,
                jsonBody,
                (Integer) param.CEL_TimeOut__c,
                param.CEL_is_Save_Log_Mode__c
            );

            if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                // Parse Response Body
                CEL_WRP012_AdyenPBLExpirationResp responseWrp = CEL_WRP012_AdyenPBLExpirationResp.parse(httpResponse.getBody());

                if (responseWrp.status == 'expired') {
                    //Update paymentLink status to Cancelled
                    paymentLink.cel_status__c = CEL_OMS_Constants.status_cancelled;
                    update paymentLink;
                }
            } else {
                //Create Process Exception
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.TALEND_ADYEN_PBL_EXPIRATION,
                    httpResponse.getBody(),
                    paymentLink.Id,
                    OrderSummaryId
                );
                insert processE;
                Nebula.Logger.error('Finishing force PBL expiration with error');
            }
            Nebula.Logger.saveLog();
        } else {
            Nebula.Logger.error('No PBL found for this order');
            Nebula.Logger.saveLog();
        }
    }
}