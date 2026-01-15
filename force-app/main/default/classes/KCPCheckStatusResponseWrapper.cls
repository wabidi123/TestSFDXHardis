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
                <c:apCheckStatusReply>
                    <c:reasonCode>100</c:reasonCode>
                    <c:reconciliationID>FG003102</c:reconciliationID>
                    <c:paymentStatus>COMPLETED</c:paymentStatus>
                    <c:processorTransactionID>20135263412456</c:processorTransactionID>
                </c:apCheckStatusReply>
            </c:replyMessage>
        </soap:Body>
    </soap:Envelope>
**/
public with sharing class KCPCheckStatusResponseWrapper {
    //Replay Message Infos
    public String merchantReferenceCode { get; set; }
    public String requestID { get; set; }
    public String decision { get; set; }
    public String reasonCode { get; set; }
    public String requestToken { get; set; }
    public KCPApCheckStatusReplyWrapper apCheckStatusReply { get; set; }

    //FAULT Infos
    public String faultcode { get; set; }
    public String faultstring { get; set; }

    public class KCPApCheckStatusReplyWrapper {
        public String reasonCode { get; set; }
        public String reconciliationID { get; set; }
        public String paymentStatus { get; set; }
        public String processorTransactionID { get; set; }
    }

    public static KCPCheckStatusResponseWrapper parse(String body) {
        KCPCheckStatusResponseWrapper result = new KCPCheckStatusResponseWrapper();
        Dom.XMLNode rootNode = PaymentUtils.getRootNode(body);

        Dom.XMLNode replyMessageNode = PaymentUtils.getNode('replyMessage', rootNode);
        if (replyMessageNode != null) {
            result.merchantReferenceCode = PaymentUtils.getNodeValue('merchantReferenceCode', replyMessageNode);
            result.requestToken = PaymentUtils.getNodeValue('requestToken', replyMessageNode);
            result.requestID = PaymentUtils.getNodeValue('requestID', replyMessageNode);
            result.decision = PaymentUtils.getNodeValue('decision', replyMessageNode);
            result.reasonCode = PaymentUtils.getNodeValue('reasonCode', replyMessageNode);
        }

        Dom.XMLNode apCheckStatusReplyNode = PaymentUtils.getNode('apCheckStatusReply', rootNode);
        if (apCheckStatusReplyNode != null) {
            KCPApCheckStatusReplyWrapper apCheckStatusReply = new KCPApCheckStatusReplyWrapper();
            apCheckStatusReply.reasonCode = PaymentUtils.getNodeValue('reasonCode', apCheckStatusReplyNode);
            apCheckStatusReply.reconciliationID = PaymentUtils.getNodeValue('reconciliationID', apCheckStatusReplyNode);
            apCheckStatusReply.paymentStatus = PaymentUtils.getNodeValue('paymentStatus', apCheckStatusReplyNode);
            apCheckStatusReply.processorTransactionID = PaymentUtils.getNodeValue('processorTransactionID', apCheckStatusReplyNode);

            result.apCheckStatusReply = apCheckStatusReply;
        }

        Dom.XMLNode faultNode = PaymentUtils.getNode('Fault', rootNode);
        if (faultNode != null) {
            result.faultcode = PaymentUtils.getNodeValue('faultcode', faultNode);
            result.faultstring = PaymentUtils.getNodeValue('faultstring', faultNode);
        }
        return result;
    }
}