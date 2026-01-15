/**
 * @File Name          : CEL_WRP002_TalendRespErrorBis.apxc
 * @Description        : This Wrapper help to manage the Talend Exception Message
 * @Author             : Amine Kharmach
 * @Group              :
 * @Last Modified By   : Ahmed  Jouini
 * @Last Modified On   : 27-04-2023
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    17-04-2023     Amine Kharmach         Initial Version
 **/

/**
 * @deprecated This class is obsolete and will be removed in a future version.
 * Use NewClass instead.
 */
public with sharing class CEL_WRP002_TalendRespErrorBis {
    public Boolean depositCreated; //true
    public String numberDeposit; //37382
    public String stumpDeposit; //FRW01
    public String errorCode; //ERR-0000
    public String message; //400 - Bad Request
    public String informations; //Check request parameters
    public cls_cause cause;
    public class cls_cause {
        public String errorCode; //400
        public cls_message message;
    }
    public class cls_message {
        public String origin; //tESBConsumer_3
        public String message; //fulfillmentOrder_fulfillmentOrderLine_basePrice is invalid, must be decimal(17,2) | fulfillmentOrder_fulfillmentOrderLine_unitPrice is invalid, must be decimal(17,2)
    }

    public static CEL_WRP002_TalendRespErrorBis parse(String json) {
        return (CEL_WRP002_TalendRespErrorBis) System.JSON.deserialize(json, CEL_WRP002_TalendRespErrorBis.class);
    }
}