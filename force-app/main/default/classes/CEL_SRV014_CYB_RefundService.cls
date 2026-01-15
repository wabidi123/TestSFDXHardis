public with sharing class CEL_SRV014_CYB_RefundService {
    public static void checkStatus(String paymentId) {
        Payment payment = [
            SELECT
                Id,
                GatewayRefNumber,
                OrderPaymentSummary.OrderSummary.Id,
                OrderPaymentSummary.OrderSummary.OrderNumber,
                PaymentMethod.ImplementorType,
                CurrencyIsoCode
            FROM Payment
            WHERE Id = :paymentId
            WITH SYSTEM_MODE
        ];

        CEL_WRP016_CyberSourceCheckReq requestWrapper = new CEL_WRP016_CyberSourceCheckReq();
        requestWrapper.ics_applications = 'ics_ap_check_status';
        requestWrapper.ap_initiate_request_id = '7429815378176303804605';
        requestWrapper.ap_payment_type = KCPHelper.getPaymentType(payment);
        requestWrapper.merchant_id = 'celine_ecommerce_kr';
        requestWrapper.merchant_ref_number = payment.OrderPaymentSummary.OrderSummary.OrderNumber;

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        CEL_WS_Parameter__mdt param = wsParameters.get('CYBERSOURCE_CHECK_STATUS');

        // Payment configuration Param
        Map<String, cybs__Payment_Configuration__mdt> cybSourcePaymentConfMap = CEL_HTTP_Utils.getCybSourcePaymentConfMap();
        cybs__Payment_Configuration__mdt paymentConf = cybSourcePaymentConfMap.get('CELINE_KR');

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
        System.debug(param.CEL_Endpoint__c);
        // other Param
        String requestDate = CEL_SRV003_CBS_OAuthUtils.getDate();
        String host = CEL_OMS_Utils.getCyberSourceHostWithoutHttps();
        String endpoint = String.format(param.CEL_Endpoint__c, new List<Object>{ '7429815378176303804605' });
        String jsonBody = JSON.serialize(requestWrapper, true);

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

        System.debug(httpResponse.getBody());
    }
}