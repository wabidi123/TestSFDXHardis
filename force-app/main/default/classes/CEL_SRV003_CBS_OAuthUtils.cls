/*
Based on the sample code found here:
https://github.com/CyberSource/cybersource-rest-samples-java/blob/master/src/main/java/samples/authentication/AuthSampleCode/StandaloneHttpSignature.java
 */
public with sharing class CEL_SRV003_CBS_OAuthUtils {
    private final static String headerTemplate = 'keyid="{0}", algorithm="HmacSHA256", headers="{1}", signature="{2}"';

    public static String getDigest(String messageBody) {
        Blob messageBodyBlob = Blob.valueOf(messageBody);
        Blob messageBodySHA = Crypto.generateDigest('SHA-256', messageBodyBlob);
        String messageBodyEncodedBase64 = EncodingUtil.base64Encode(messageBodySHA);
        return 'SHA-256=' + messageBodyEncodedBase64;
    }

    public static String getSignatureHeader(
        String httpMethod,
        String host,
        String endpoint,
        String requestDate,
        String messageBody,
        String merchantId,
        String clientKey,
        String secretKey
    ) {
        String requestHeaders = getRequestHeaders(httpMethod);
        String signature = getSignature(httpMethod, host, endpoint, messageBody, requestDate, merchantId, secretKey);

        return String.format(headerTemplate, new List<Object>{ clientKey, requestHeaders, signature });
    }

    public static String getDate() {
        return Datetime.now().formatGmt('EEE, dd MMM yyyy HH:mm:ss z');
    }

    public static String getSignature(
        String httpMethod,
        String host,
        String endpoint,
        String messageBody,
        String requestDate,
        String merchantId,
        String secretKey
    ) {
        String signatureString = buildSignatureContents(httpMethod, host, endpoint, requestDate, merchantId, messageBody);
        return signContents(signatureString, secretKey);
    }

    private static String getRequestHeaders(String httpMethod) {
        List<String> headerValues = new List<String>();
        headerValues.add('host');
        headerValues.add('date');
        headerValues.add('request-target');
        if (httpMethod == 'POST') {
            headerValues.add('digest');
        }
        headerValues.add('v-c-merchant-id');

        return String.join(headerValues, ' ');
    }

    private static String buildSignatureContents(
        String httpMethod,
        String host,
        String endpoint,
        String requestDate,
        String merchantId,
        String messageBody
    ) {
        List<String> signatureValues = new List<String>();
        signatureValues.add(buildHeaderLine('host', host));
        signatureValues.add(buildHeaderLine('date', requestDate));

        String requestTarget = null;

        if (httpMethod == 'GET') {
            requestTarget = 'get ' + endpoint;
        } else if (httpMethod == 'POST') {
            requestTarget = 'post ' + endpoint;
        }

        if (String.isNotBlank(requestTarget)) {
            signatureValues.add(buildHeaderLine('request-target', requestTarget));
        }

        if (httpMethod == 'POST') {
            signatureValues.add(buildHeaderLine('digest', getDigest(messageBody)));
        }

        signatureValues.add(buildHeaderLine('v-c-merchant-id', merchantId));

        return String.join(signatureValues, '\n');
    }

    private static String signContents(String signatureString, String secretKey) {
        Blob privateKeyBlob = EncodingUtil.base64Decode(secretKey);
        Blob signatureBlob = Crypto.generateMac('HmacSHA256', Blob.valueOf(signatureString), privateKeyBlob);
        return EncodingUtil.base64Encode(signatureBlob);
    }

    private static String buildHeaderLine(String key, String value) {
        return key + ': ' + value;
    }
}