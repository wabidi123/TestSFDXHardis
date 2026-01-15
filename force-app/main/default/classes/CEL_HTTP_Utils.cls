/**
 * @File Name          : CEL_HTTP_Utils.cls
 * @Description        :
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 24-04-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    23/06/2022        Babacar                Initial Version
 * ticket : CELOMS-1985 : [PREORDER] [SOM->ALGO] Order multi fulfillment-Campaign consumption is made with just one SKU in ALGO akamai header
 **/
public with sharing class CEL_HTTP_Utils {
    private static String transactionId = null;

    public static final String AUTHORIZATION = 'Authorization';
    public final static String CLIENT_ID = 'client_id';
    public final static String CLIENT_SECRET = 'client_secret';

    public static final String PATCH = 'PATCH';
    public static final String POST = 'POST';
    public static final String GET = 'GET';
    public static final String PUT = 'PUT';
    public static final String DEL = 'DELETE';

    public final static String GRANT_TYPE = 'grant_type';
    public final static String SCOPE = 'scope';
    public final static String LOGIN = 'login';
    public final static String PASSWORD = 'password';
    public final static String BASIC = 'Basic';

    // HTTP status code @see https://www.ietf.org/assignments/http-status-codes/http-status-codes.xml
    // Salesforce limitations @see https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_methods_system_restresponse.htm#apex_methods_system_restresponse
    public static final Integer StatusCode_OK = 200;
    public static final Integer StatusCode_CREATED = 201;
    public static final Integer StatusCode_NO_CONTENT = 204; // No Content
    public static final Integer StatusCode_PARTIAL_CONTENT = 206; //	Partial Content
    public static final Integer StatusCode_MISCELLANEOUS_PERSISTENT_WARNING = 299; // @see https://tools.ietf.org/html/rfc7234#section-5.5.7
    public static final Integer StatusCode_BAD_REQUEST = 400; //	Bad Request
    public static final Integer StatusCode_UNAUTHTORIZED = 401; //	Unauthorized
    public static final Integer StatusCode_FORBIDDEN = 403; //	Forbidden
    public static final Integer StatusCode_NOT_FOUND = 404; //	Not Found
    public static final Integer StatusCode_METHOD_NOT_ALLOWED = 405; //	Method Not Allowed
    public static final Integer StatusCode_NOT_ACCEPTABLE = 406; //	Not Acceptable
    public static final Integer StatusCode_CONFLICT = 409; //	Conflict
    public static final Integer StatusCode_GONE = 410; //	Gone
    public static final Integer StatusCode_PRECONDITION_FAILED = 412; //Precondition Failed
    public static final Integer StatusCode_TOO_MANY_REQUESTS = 429; //	Too Many Requests
    public static final Integer StatusCode_SERVER_ERROR = 500; //	Internal Server Error
    public static final Integer StatusCode_NOT_IMPLEMENTED = 501;
    public static final Integer StatusCode_SERVICE_UNAVAILABLE = 503; //	Service Unavailable

    public static String getTransactionId() {
        if (transactionId == null) {
            transactionId = 'ID-T-' + DateTime.Now().getTime() + Integer.valueof(Math.random() * 9999);
        }
        return transactionId;
    }

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Alow to make Get Callout API
     * @param
     **/
    public static HttpResponse calloutGet(final String endpoint, Map<String, String> headers, Integer timeOut, Boolean isSaveMode) {
        return callout(GET, endpoint, headers, null, timeOut, isSaveMode);
    }

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to make POST Callout API
     * @param
     **/
    public static HttpResponse calloutPost(final String endpoint, Map<String, String> headers, String body, Integer timeOut, Boolean isSaveMode) {
        return callout(POST, endpoint, headers, CEL_OMS_Utils.parseReservedWords(body), timeOut, isSaveMode);
    }

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to make PUT Callout API
     * @param
     **/
    public static HttpResponse calloutPut(final String endpoint, Map<String, String> headers, String body, Integer timeOut, Boolean isSaveMode) {
        return callout(PUT, endpoint, headers, body, timeOut, isSaveMode);
    }

    /**
     * @author Babacar
     * @date 19/01/2023
     * @description This Methode Allow to make PATCH Callout API
     * @param
     **/
    public static HttpResponse calloutPatch(final String endpoint, Map<String, String> headers, String body, Integer timeOut, Boolean isSaveMode) {
        return callout(PATCH, endpoint, headers, body, timeOut, isSaveMode);
    }

    /**
    * @description 
    * @author Quentin Debauaudringhien | 13-02-2025 
    * @param String 
    * @param headers 
    * @param body 
    * @param timeOut 
    * @param isSaveMode 
    * @return HttpResponse 
    **/
    public static HttpResponse calloutDelete(final String endpoint, Map<String, String> headers, String body, Integer timeOut, Boolean isSaveMode) {
        return callout(DEL, endpoint, headers, body, timeOut, isSaveMode);
    }

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to make any http Callout API
     * @param
     **/
    public static HttpResponse callout(
        final String httpMethod,
        final String endpoint,
        Map<String, String> headers,
        final String body,
        Integer timeout,
        Boolean isSaveLogMode
    ) {
        //REMOVE ID & PASSWORD FROM SOAP CALL CYBERSOURCE XML
        String bodyNebula = body;
        if (String.isNotEmpty(body) && body.contains('apAuthReversalService')) {
            bodyNebula = removeNode(body, 'Security');
        }
        // Log Management
        Nebula.Logger.info('CALLOUT : httpMethod : ' + httpMethod);
        Nebula.Logger.info('CALLOUT : endpoint : ' + endpoint);
        Nebula.Logger.info('CALLOUT : RequestBody : ' + bodyNebula);
        Nebula.Logger.info('CALLOUT : timeout : ' + timeout);

        HttpRequest request = buildHttpRequest(httpMethod, endpoint, headers, body, timeout);

        // Callout
        System.Http http = new System.Http();
        datetime startCall = datetime.now();
        HttpResponse response = null;
        try {
            //request.setClientCertificateName('EL_Celine_Algo');
            response = http.send(request);
            // Log Management
            Nebula.Logger.info('CALLOUT : Response - StatusCode : ' + response.getStatusCode());
            Nebula.Logger.info('CALLOUT : Response - Status : ' + response.getStatus());
            Nebula.Logger.info('CALLOUT : Response - Body : ' + response.getBody());
        } catch (Exception e) {
            //saveLogResponse(req, response, (datetime.now().getTime() - startCall.getTime()));
            //throw new TimeoutException(req);
            // Log Management
            Nebula.Logger.error('CALLOUT : Exception - Message : ' + e.getMessage());
            Nebula.Logger.error('CALLOUT : Exception - StackTrace : ' + e.getStackTraceString());
            throw e;
        }
        datetime endCall = datetime.now();
        if (isSaveLogMode) {
            // Exception Management and Save log will be developed in next sprints...
        }
        return response;
    }

    /**
     * @author Babacar
     * @date 23/03/2022
     * @description Method Allow to load the endpoint config
     **/
    public static Map<String, CEL_WS_Parameter__mdt> getWSParametersMap() {
        Map<String, CEL_WS_Parameter__mdt> wsParameters = new Map<String, CEL_WS_Parameter__mdt>();
        List<CEL_WS_Parameter__mdt> endpointConfigList = [
            SELECT
                DeveloperName,
                CEL_Application_Id__c,
                CEL_Application_Key__c,
                CEL_Content_Type__c,
                CEL_Endpoint__c,
                CEL_is_Save_Log_Mode__c,
                CEL_TimeOut__c
            FROM CEL_WS_Parameter__mdt
        ];

        for (CEL_WS_Parameter__mdt param : endpointConfigList) {
            wsParameters.put(param.DeveloperName, param);
        }
        return wsParameters;
    }

    /**
     * @author Babacar
     * @date 23/03/2022
     * @description Method Allow to load the endpoint config
     **/
    public static Map<String, cybs__Payment_Configuration__mdt> getCybSourcePaymentConfMap() {
        Map<String, cybs__Payment_Configuration__mdt> cybSourcePaymentConfMap = new Map<String, cybs__Payment_Configuration__mdt>();
        List<cybs__Payment_Configuration__mdt> endpointConfigList = [
            SELECT DeveloperName, cybs__Merchant_ID__c, cybs__REST_Key_ID__c, cybs__REST_Shared_Key__c
            FROM cybs__Payment_Configuration__mdt
        ];

        for (cybs__Payment_Configuration__mdt paymentConf : endpointConfigList) {
            cybSourcePaymentConfMap.put(paymentConf.DeveloperName, paymentConf);
        }
        return cybSourcePaymentConfMap;
    }

    /**
     * @description Method to remove node in xml body
     * @author Quentin Debaudringhien | 04-06-2024
     * @param body
     * @param nodeName
     * @return String
     **/
    public static String removeNode(String body, String nodeName) {
        Dom.Document doc = new Dom.Document();
        doc.load(body);
        Dom.XMLNode rootNode = doc.getRootElement();
        Dom.XMLNode childNode = getNode(nodeName, rootNode);
        if (childNode != null) {
            childNode.getParent().removeChild(childNode);
        }
        return doc.toXmlString();
    }

    /**
     * @description Method to retrieve a node wanted
     * @author Quentin Debaudringhien | 04-06-2024
     * @param nodeName
     * @param rootNode
     * @return Dom.XMLNode
     **/
    public static Dom.XMLNode getNode(String nodeName, Dom.XMLNode rootNode) {
        //STOP CONDITION
        if (rootNode.getName() == nodeName) {
            return rootNode;
        }
        //EXPLORE CHILDREN
        Dom.XMLNode[] children = rootNode.getChildElements();
        if (children != null) {
            for (Dom.XMLNode node : children) {
                Dom.XMLNode childNode = getNode(nodeName, node);
                if (childNode != null) {
                    return childNode;
                } else {
                    continue;
                }
            }
        }
        return null;
    }

    /**
    * @description 
    * @author Ahmed JOUINI | 24-04-2025 
    * @param String httpMethod 
    * @param String endpoint 
    * @param Map<String String> headers 
    * @param String body 
    * @param Integer timeout 
    * @return HttpRequest 
    **/
    public static HttpRequest buildHttpRequest(String httpMethod, String endpoint, Map<String, String> headers, String body, Integer timeout) {
        HttpRequest request = new HttpRequest();

        request.setMethod(httpMethod);
        request.setEndpoint(endpoint);

        // Initialisation des headers if null
        if (headers == null) {
            headers = new Map<String, String>();
        }

        if (!headers.containsKey('x-authorization')) {
            headers.put('x-authorization', CEL_OMS_CustomSettings__c.getInstance().cel_akamai_authorization__c);
        }

        for (String key : headers.keySet()) {
            String value = headers.get(key);
            if (!String.isEmpty(value)) {
                request.setHeader(key, value);
            }
        }

        // Body
        if (String.isNotEmpty(body)) {
            request.setBody(body);
        }

        // Timeout
        if (timeout != null) {
            request.setTimeout(timeout);
        }

        return request;
    }
}