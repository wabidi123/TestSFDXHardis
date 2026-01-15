/**
 * @File Name          : CEL_WRP002_TalendRespError.apxc
 * @Description        :
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 21-10-2022
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-10-2022   Quentin Debaudringhien         Initial Version
 **/
public with sharing class CEL_WRP002_TalendRespError {
    public Boolean depositCreated; //true
    public String numberDeposit; //37382
    public String stumpDeposit; //FRW01
    public String errorCode; //ERR-0000
    public String message; //400 - Bad Request
    public String informations; //Check request parameters
    public cls_cause cause;
    public cls_composed_cause composed_cause;

    public class cls_cause {
        public String errorCode; //400
        public String message; //fulfillmentOrder_fulfillmentOrderLine_basePrice is invalid, must be decimal(17,2) | fulfillmentOrder_fulfillmentOrderLine_unitPrice is invalid, must be decimal(17,2)
    }

    public class cls_composed_cause {
        public String errorCode; //400
        public cls_message message;
    }
    public class cls_message {
        public String origin; //tESBConsumer_3
        public String message; //fulfillmentOrder_fulfillmentOrderLine_basePrice is invalid, must be decimal(17,2) | fulfillmentOrder_fulfillmentOrderLine_unitPrice is invalid, must be decimal(17,2)
    }

    public static CEL_WRP002_TalendRespError parse(String json) {
        CEL_WRP002_TalendRespError response = new CEL_WRP002_TalendRespError();
        Map<String, Object> mapResponseBody = (Map<String, Object>) System.JSON.deserializeUntyped(json);

        if (mapResponseBody.get('depositCreated') != null) {
            response.depositCreated = Boolean.valueOf(mapResponseBody.get('depositCreated'));
        }
        if (mapResponseBody.get('numberDeposit') != null) {
            response.numberDeposit = String.valueOf(mapResponseBody.get('numberDeposit'));
        }
        if (mapResponseBody.get('stumpDeposit') != null) {
            response.stumpDeposit = String.valueOf(mapResponseBody.get('stumpDeposit'));
        }
        if (mapResponseBody.get('errorCode') != null) {
            response.errorCode = String.valueOf(mapResponseBody.get('errorCode'));
        }
        if (mapResponseBody.get('message') != null) {
            response.message = String.valueOf(mapResponseBody.get('message'));
        }
        if (mapResponseBody.get('informations') != null) {
            response.informations = String.valueOf(mapResponseBody.get('informations'));
        }

        if (mapResponseBody.get('cause') != null) {
            String cause = System.JSON.serialize(mapResponseBody.get('cause'));
            if (cause.contains('origin')) {
                response.composed_cause = (CEL_WRP002_TalendRespError.cls_composed_cause) System.JSON.deserialize(
                    cause,
                    CEL_WRP002_TalendRespError.cls_composed_cause.class
                );
            } else {
                response.cause = (CEL_WRP002_TalendRespError.cls_cause) System.JSON.deserialize(cause, CEL_WRP002_TalendRespError.cls_cause.class);
            }
        }

        return response;
    }

    public String getMessage() {
        return String.join(new List<String>{ this.errorCode, this.message }, '-');
    }
    public String getDescription() {
        return System.JSON.serializePretty(this);
    }
}