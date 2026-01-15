/**
 <soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
	<soap:Header>
		<wsse:Security xmlns:wsse="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd"
			xmlns:wsu="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd" soap:mustUnderstand="1">
			<wsse:UsernameToken wsu:Id="UsernameToken-b6f8e01b-cfb2-45f1-99a0-1c40947af387">
				<wsse:Username>celine_ecommerce_kr</wsse:Username>
				<wsse:Password Type="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-username-token-profile-1.0#PasswordText"></wsse:Password>
			</wsse:UsernameToken>
		</wsse:Security>
	</soap:Header>
	<soap:Body>
		<requestMessage xmlns="urn:schemas-cybersource-com:transaction-data-1.192">
			<merchantID>celine_ecommerce_kr</merchantID>
			<merchantReferenceCode>00003104</merchantReferenceCode>
			<purchaseTotals>
				<currency>KRW</currency>
				<grandTotalAmount>9000000.0</grandTotalAmount>
			</purchaseTotals>
			<apPaymentType>ACC</apPaymentType>
			<apRefundService run="true">
				<apInitiateRequestID>7314251862286852604009</apInitiateRequestID>
			</apRefundService>
		</requestMessage>
	</soap:Body>
</soap:Envelope>
 */
public with sharing class KCPRefundRequestWrapper {
    public String password { get; set; }
    public String merchantID { get; set; }
    public String merchantReferenceCode { get; set; }
    public String apInitiateRequestID { get; set; }
    public String apPaymentType { get; set; }
    public String grandTotalAmount { get; set; }
    public String celCurrency { get; set; }

    public override String toString() {
        return '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">' +
            '    <soap:Header/>' + // <--headre Empty 
            '	<soap:Body>' +
            '		<requestMessage xmlns="urn:schemas-cybersource-com:transaction-data-1.192">' +
            '			<merchantID>' +
            this.merchantID +
            '</merchantID>' +
            '			<merchantReferenceCode>' +
            this.merchantReferenceCode +
            '</merchantReferenceCode>' +
            '			<purchaseTotals>' +
            '				<currency>' +
            this.celCurrency +
            '</currency>' +
            '				<grandTotalAmount>' +
            this.grandTotalAmount +
            '</grandTotalAmount>' +
            '			</purchaseTotals>' +
            '			<apPaymentType>' +
            this.apPaymentType +
            '</apPaymentType>' +
            '			<apRefundService run="true">' +
            '				<apInitiateRequestID>' +
            this.apInitiateRequestID +
            '</apInitiateRequestID>' +
            '			</apRefundService>' +
            '		</requestMessage>' +
            '	</soap:Body>' +
            '</soap:Envelope>';
    }
}