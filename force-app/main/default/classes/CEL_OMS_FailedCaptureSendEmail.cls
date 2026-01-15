/**
 * @description       : this class is used to send a monitoring email when capture is failed (called from 'Celine OMS Subflow Prepared  Y2 status' flow)
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 01-31-2024
 * @last modified by  : Ismail Mallek
 **/
public with sharing class CEL_OMS_FailedCaptureSendEmail {
    @InvocableMethod(label='Capture Failed Send Email' description='Send Email when capture is failed')
    public static void sendCaptureFailedEmail(List<String> fulfillmentOrderIds) {
        CEL_SRV016_SendEmail_CaptureFailed.send(fulfillmentOrderIds.get(0));
    }
}