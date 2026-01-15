/**
 * @description       : PSP Response
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 11-12-2024
 * @last modified by  : Foued ELGUENBRI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   11-12-2024   Foued ELGUENBRI   Initial Version
 **/
public with sharing class PSPResponse {
    public Integer status { get; set; } //HTTP Status Code
    public String pspReference { get; set; } //Recieved from PSP in case of successful response
    public String response { get; set; } //Received from PSP in case of un-successful request
    public String gatewayResultCodeDescription { get; set; } //GatewayResultCodeDescription
    public String errorCode { get; set; } //PSP error code
    public String message { get; set; } //PSP error message
    public String errorType { get; set; } //PSP error type
    public Boolean operationSuccessful { get; set; } //Custom Flag denoting if operation was successful or not
    public Double amount { get; set; } //Amont of the initial request

    public String getStatusString() {
        String statusCode = '';
        if (status != null) {
            statusCode = String.valueOf(this.status);
        }
        return statusCode;
    }
}