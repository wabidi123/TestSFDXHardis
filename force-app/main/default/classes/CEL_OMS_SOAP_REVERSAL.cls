public with sharing class CEL_OMS_SOAP_REVERSAL {
    public static Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
    public static Map<String, cybs__Payment_Configuration__mdt> cybSourcePaymentConfMap = CEL_HTTP_Utils.getCybSourcePaymentConfMap();
    /**
     * @author Quentin
     * @date 23/06/2022
     * @description This Methode call Cybersource auth reversal Soap and return the response
     * @param
     **/
    public static void callCybersourceSoap(OrderSummary orderSum, PaymentAuthorization paymentAutoriz) {
        CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.CYBERSOURCE_SOAP_AUTH_REVERSAL);
        String merchandId;
        String password;
        String endpoint = param.CEL_Endpoint__c;

        if (!Test.isRunningTest()) {
            String merchantId = cybSourcePaymentConfMap.get(orderSum.SalesChannel.SalesChannelName).cybs__Merchant_ID__c;
            cel_payment_configuration_soap__mdt soapMeta = CEL_OMS_Utils.getSoapPaymentMetadata(merchantId);
            merchandId = soapMeta.cel_merchant_id__c;
            password = soapMeta.cel_soap_shared_key__c;
        }

        String body =
            '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:urn="urn:schemas-cybersource-com:transaction-data-1.213">' +
            '<soapenv:Header>' +
            '<wsse:Security xmlns:wsse="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd" xmlns:wsu="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd">' +
            '<wsse:UsernameToken>' +
            '<wsse:Username>' +
            merchandId +
            '</wsse:Username>' +
            '<wsse:Password Type="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-username-token-profile-1.0#PasswordText">' +
            password +
            '</wsse:Password>' +
            '</wsse:UsernameToken>' +
            '</wsse:Security>' +
            '</soapenv:Header>' +
            '<soapenv:Body>' +
            '<urn:requestMessage>' +
            '<urn:merchantID>' +
            merchandId +
            '</urn:merchantID>' +
            '<urn:merchantReferenceCode>' +
            orderSum.OrderNumber +
            '</urn:merchantReferenceCode>' +
            '<urn:apPaymentType>PPL</urn:apPaymentType>' +
            '<urn:apAuthReversalService run="true">' +
            '<urn:authRequestID>' +
            paymentAutoriz.GatewayRefNumber +
            '</urn:authRequestID>' +
            '</urn:apAuthReversalService>' +
            '</urn:requestMessage>' +
            '</soapenv:Body>' +
            '</soapenv:Envelope>';

        // header
        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', param.CEL_Content_Type__c);

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            endpoint,
            headers,
            body,
            (Integer) param.CEL_TimeOut__c,
            param.CEL_is_Save_Log_Mode__c
        );

        if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK && !String.isBlank(httpResponse.getBody())) {
            Dom.Document doc = new Dom.Document();
            doc.load(httpResponse.getBody());
            Dom.XMLNode rootNode = doc.getRootElement();

            String decision = getNodeValue('decision', rootNode);
            String paymentStatus = getNodeValue('paymentStatus', rootNode);
            String reasonCode = getNodeValue('reasonCode', rootNode);

            if (
                decision == CEL_OMS_Constants.CYB_AUTH_REVERSAL_ACCEPT &&
                paymentStatus == CEL_OMS_Constants.CYB_AUTH_REVERSED &&
                reasonCode == '100'
            ) {
                //Update payment autorization
                paymentAutoriz.Status = CEL_OMS_Constants.status_canceled;
                update paymentAutoriz;
                return;
            } else if (paymentStatus == CEL_OMS_Constants.CYB_AUTH_REVERSAL_FAILED && decision == CEL_OMS_Constants.CYB_AUTH_REVERSAL_REJECT) {
                //Create Process Exception
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
                    'Reversal Autorization impossible, reason code : ' + reasonCode,
                    'status :' +
                    paymentStatus +
                    ' reason code :' +
                    reasonCode,
                    paymentAutoriz.Id,
                    orderSum.Id
                );
                insert processE;
                return;
            }
        }
        //Create Process Exception
        ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
            CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
            CEL_HTTP_Utils.removeNode(httpResponse.getBody(),'Security'),
            paymentAutoriz.Id,
            orderSum.Id
        );
        insert processE;
    }

    public static String getNodeValue(String nodeName, Dom.XMLNode rootNode) {
        //STOP CONDITION
        if (rootNode.getName() == nodeName) {
            return rootNode.getText();
        }
        //EXPLORE CHILDREN
        Dom.XMLNode[] children = rootNode.getChildElements();
        if (children != null) {
            for (Dom.XMLNode node : children) {
                String value = getNodeValue(nodeName, node);
                if (!String.isBlank(value)) {
                    return value;
                } else {
                    continue;
                }
            }
        }
        return null;
    }
}