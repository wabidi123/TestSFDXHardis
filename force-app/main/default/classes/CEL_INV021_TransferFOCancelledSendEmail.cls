/**
 * @description       : this Class Allow to send Email for cancelled TransferFulfillmentOrder
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 07-23-2025
 * @last modified by  : Quentin Debaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   31-05-2024   Ismail Mallek   Initial Version
 * 1.1 CELOMS-1834 : [ALERT EMAILS] Incoming Transfer KO Emails Sent To The Stores (rejected FO by the WHS)
 **/
public with sharing class CEL_INV021_TransferFOCancelledSendEmail {

    private static final Map<String, String> REASON_EMAIL_TEMPLATE = new Map<String, String>{
            'CLR' => CEL_OMS_Constants.OMS_MONITORING_EMAIL_TFO_CANCELLATION_CLR,
            'ITK' => CEL_OMS_Constants.OMS_MONITORING_EMAIL_INCOMING_TRANSFER_KO,
            'GXB' => CEL_OMS_Constants.OMS_MONITORING_EMAIL_INCOMING_TRANSFER_BLOCK,
            'STB' => CEL_OMS_Constants.OMS_MONITORING_EMAIL_INCOMING_TRANSFER_BLOCK,
            'DHB' => CEL_OMS_Constants.OMS_MONITORING_EMAIL_INCOMING_TRANSFER_BLOCK
        };
    @InvocableMethod(label='TFO Cancelled Send Email' description='Send Email when TFO is cancelled')
    public static void sendTFOCancelledEmail(List<CEL_FlowCancelledFulfillmentOrderInput> fulfillmentOrderParams) {
        Nebula.Logger.setScenario('TFO Cancelled Send Email ' + fulfillmentOrderParams[0].fulfillmentOrderId);
        Nebula.Logger.info('TFO Cancelled Send Email FO ' + fulfillmentOrderParams[0].fulfillmentOrderId);

        if (fulfillmentOrderParams.isEmpty()) {
            Nebula.Logger.error('ERROR TFO Cancelled Send Email');
            Nebula.Logger.saveLog();
            return;
        }
        
        String blockingReasonCode = fulfillmentOrderParams[0].blockingReasonCode;
        String fulfillmentOrderId = fulfillmentOrderParams[0].fulfillmentOrderId;
        
        if (REASON_EMAIL_TEMPLATE.containsKey(blockingReasonCode)) {
            List<cel_transfer_fulfillment_order__c> tfoList = CEL_DM007_TransferFulfillmentOrder.getByFulfillmentOrderIdAndStatus(
                fulfillmentOrderId,
                new List<String>{ 'Validated', 'Delivered' }
            );
            String storePreferredComunicationLanguage='EN'; 
            if (!tfoList.isEmpty()) {
                storePreferredComunicationLanguage = CEL_OMS_Utils.getStorePreferredComunicationLanguage(
                    tfoList[0].cel_order_summary__r.cel_purchase_store__c
                );
            }
            CEL_SRV013_SendEmail_TransferFoCancelled.send(tfoList, REASON_EMAIL_TEMPLATE.get(blockingReasonCode), storePreferredComunicationLanguage);
            Nebula.Logger.info('TFO Cancelled Send Email');
            Nebula.Logger.saveLog();
        }
    }
    
    // Input details that come to Apex from flow
    public class CEL_FlowCancelledFulfillmentOrderInput {
        @InvocableVariable
        public String fulfillmentOrderId;

        @InvocableVariable
        public String blockingReasonCode;
    }
}