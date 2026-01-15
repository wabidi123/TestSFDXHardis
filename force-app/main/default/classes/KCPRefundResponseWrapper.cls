/*
    <?xml version="1.0" encoding="utf-8"?>
    <soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
        <soap:Header>
            <wsse:Security xmlns:wsse="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd">
                <wsu:Timestamp xmlns:wsu="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd" wsu:Id="Timestamp-861776817">
                    <wsu:Created>2024-11-07T11:14:31.909Z</wsu:Created>
                </wsu:Timestamp>
            </wsse:Security>
        </soap:Header>
        <soap:Body>
            <c:replyMessage xmlns:c="urn:schemas-cybersource-com:transaction-data-1.192">
                <c:merchantReferenceCode>FG003102</c:merchantReferenceCode>
                <c:requestID>7309780718046262704007</c:requestID>
                <c:decision>ACCEPT</c:decision>
                <c:reasonCode>100</c:reasonCode>
                <c:requestToken>AxjnrwSTjEOV8i9bTbeHAF8RGjsGDNiwZJ78YEUDezQuJiGxDJpJl6MW1C5KTjEOU/61jvGHJAAA7Bu9</c:requestToken>
                <c:purchaseTotals>
                    <c:currency>KRW</c:currency>
                </c:purchaseTotals>
                <c:apRefundReply>
                    <c:reasonCode>100</c:reasonCode>
                    <c:processorResponse>0000</c:processorResponse>
                    <c:amount>1100</c:amount>
                    <c:dateTime>2024-11-07T11:14:31Z</c:dateTime>
                    <c:processorTransactionID>20130530123456</c:processorTransactionID>
                </c:apRefundReply>
            </c:replyMessage>
        </soap:Body>
    </soap:Envelope>
**/
public with sharing class KCPRefundResponseWrapper {
    //Replay Message Infos
    public String merchantReferenceCode { get; set; }
    public String requestID { get; set; }
    public String decision { get; set; }
    public String reasonCode { get; set; }
    public String requestToken { get; set; }
    public KCPApRefundReplyWrapper apRefundReply { get; set; }

    //FAULT Infos
    public String faultcode { get; set; }
    public String faultstring { get; set; }

    public class KCPApRefundReplyWrapper {
        public String reasonCode { get; set; }
        public String processorResponse { get; set; }
        public String amount { get; set; }
        public String refundDateTime { get; set; }
        public String processorTransactionID { get; set; }
    }

    public static KCPRefundResponseWrapper parse(String body) {
        KCPRefundResponseWrapper result = new KCPRefundResponseWrapper();
        Dom.XMLNode rootNode = PaymentUtils.getRootNode(body);

        Dom.XMLNode replyMessageNode = PaymentUtils.getNode('replyMessage', rootNode);
        if (replyMessageNode != null) {
            result.merchantReferenceCode = PaymentUtils.getNodeValue('merchantReferenceCode', replyMessageNode);
            result.requestToken = PaymentUtils.getNodeValue('requestToken', replyMessageNode);
            result.requestID = PaymentUtils.getNodeValue('requestID', replyMessageNode);
            result.decision = PaymentUtils.getNodeValue('decision', replyMessageNode);
            result.reasonCode = PaymentUtils.getNodeValue('reasonCode', replyMessageNode);
        }

        Dom.XMLNode apRefundReplyNode = PaymentUtils.getNode('apRefundReply', rootNode);
        if (apRefundReplyNode != null) {
            KCPApRefundReplyWrapper apRefundReply = new KCPApRefundReplyWrapper();
            apRefundReply.reasonCode = PaymentUtils.getNodeValue('reasonCode', apRefundReplyNode);
            apRefundReply.processorResponse = PaymentUtils.getNodeValue('processorResponse', apRefundReplyNode);
            apRefundReply.amount = PaymentUtils.getNodeValue('amount', apRefundReplyNode);
            apRefundReply.refundDateTime = PaymentUtils.getNodeValue('dateTime', apRefundReplyNode);
            apRefundReply.processorTransactionID = PaymentUtils.getNodeValue('processorTransactionID', apRefundReplyNode);

            result.apRefundReply = apRefundReply;
        }

        Dom.XMLNode faultNode = PaymentUtils.getNode('Fault', rootNode);
        if (faultNode != null) {
            result.faultcode = PaymentUtils.getNodeValue('faultcode', faultNode);
            result.faultstring = PaymentUtils.getNodeValue('faultstring', faultNode);
        }
        return result;
    }
}