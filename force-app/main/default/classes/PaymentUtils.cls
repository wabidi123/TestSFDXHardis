public with sharing class PaymentUtils {
    public final static Integer HTTP_SUCCESS_CODE = 200;
    public final static String HTTP_SERVER_ERROR_CODE = '500';
    public final static String GATEWAY_ERROR_RESPONSE_CODE = '400';

    public static Dom.XMLNode getNode(String nodeName, Dom.XMLNode rootNode) {
        //STOP CONDITION
        if (rootNode.getName() == nodeName) {
            return rootNode;
        }
        //EXPLORE CHILDREN
        Dom.XMLNode[] children = rootNode.getChildElements();
        if (children != null) {
            for (Dom.XMLNode node : children) {
                Dom.XMLNode value = getNode(nodeName, node);
                if (value != null) {
                    return value;
                } else {
                    continue;
                }
            }
        }
        return null;
    }

    public static Dom.XMLNode getRootNode(String documentBody) {
        Dom.Document doc = new Dom.Document();
        doc.load(documentBody);
        return doc.getRootElement();
    }

    public static String getNodeValue(String nodeName, Dom.XMLNode rootNode) {
        Dom.XMLNode node = getNode(nodeName, rootNode);
        return node != null ? node.getText() : null;
    }

    public static commercepayments.GatewayResponse buildRefundResponse(PSPResponse pspResponse) {
        commercepayments.ReferencedRefundResponse refundResponse = new commercepayments.ReferencedRefundResponse();
        refundResponse.setGatewayReferenceNumber(pspResponse.pspReference);
        refundResponse.setAmount(pspResponse.amount);
        refundResponse.setGatewayDate(System.now());
        refundResponse.setGatewayMessage(pspResponse.message);
        refundResponse.setGatewayResultCodeDescription(pspResponse.gatewayResultCodeDescription);
        refundResponse.setGatewayResultCode(pspResponse.getStatusString());

        if (pspResponse != null && pspResponse.status != integer.valueOf(HTTP_SERVER_ERROR_CODE)) {
            // HTTP connection with PSP was successful
            if (pspResponse.operationSuccessful) {
                //PSP accepted refund request
                refundResponse.setSalesforceResultCodeInfo(PaymentTransactionService.SUCCESS_SALESFORCE_RESULT_CODE_INFO);
                return refundResponse;
            } else {
                //PSP did not accept refund request
                refundResponse.setSalesforceResultCodeInfo(PaymentTransactionService.DECLINE_SALESFORCE_RESULT_CODE_INFO);
                return refundResponse;
            }
        } else {
            //HTTP connection issue
            refundResponse.setSalesforceResultCodeInfo(PaymentTransactionService.SYSTEMERROR_SALESFORCE_RESULT_CODE_INFO);
            return refundResponse;
        }
    }

    public static PSPResponse buildException(PSPResponse pspResponse, String errorMessage) {
        pspResponse.status = integer.valueOf(HTTP_SERVER_ERROR_CODE);
        pspResponse.operationSuccessful = false;
        pspResponse.message = errorMessage;
        return pspResponse;
    }

    /**
     * @description
     * @author Ahmed JOUINI | 16-02-2025
     * @param PSPResponse pspResponse
     * @param string ordersummaryId
     * @return cel_Payment_Result__e
     **/
    public static cel_Payment_Result__e buildRefundKoEvent(PSPResponse pspResponse, string ordersummaryId) {
        cel_Payment_Result__e result = new cel_Payment_Result__e();
        result.cel_message__c = pspResponse.message;
        result.cel_orderSummaryId__c = ordersummaryId;
        result.cel_type__c = CEL_OMS_Constants.PAYMENT_EVENT_REFUND_TYPE;
        result.cel_processExceptionType__c = CEL_OMS_Constants.PAYMENT_REFUND_FAILED;
        return result;
    }

    /**
     * @description get Field From Payment ClientContext
     * @author Foued ELGUENBRI | 12-20-2023
     * @param payment
     * @param fieldName
     * @return String
     **/
    public static String getFieldFromClientContext(Payment payment, String fieldName) {
        return getFieldFromClientContext(payment.ClientContext, fieldName);
    }

    /**
     * @description get Field From Payment ClientContext String attribute
     * @author Foued ELGUENBRI | 07-10-2025
     * @param String paymentContext
     * @param String fieldName
     * @return String
     **/
    public static String getFieldFromClientContext(String paymentContext, String fieldName) {
        try {
            if (!String.isBlank(paymentContext)) {
                //deserialize clientContext to extract invoiceId
                Map<String, Object> clientContext = (Map<String, Object>) System.JSON.deserializeUntyped(paymentContext);
                Nebula.Logger.info('clientContext:' + System.JSON.serializePretty(clientContext));
                return (String) clientContext.get(fieldName);
            } else {
                Nebula.Logger.error('Missing ClientContext on payment !!');
            }
        } catch (Exception e) {
            Nebula.Logger.error('Error Message : ', e);
            Nebula.Logger.error('Error StackTrace : ' + e.getStackTraceString());
        }
        return null;
    }
}