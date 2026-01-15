/**
 * @File Name          : CEL_SRV004_PaymentStatusCegidNotif.apxc
 * @Description        : This Service Class Allow integration bitween SOM and Y2, To Update FO Payment Status into Y2
 * @Author             : Pape Babacar
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 21-02-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    10-01-2022   Quentin Debaudringhien         Initial Version
 **/
public with sharing class CEL_SRV004_PaymentStatusCegidNotif implements Queueable, Database.AllowsCallouts {
    // Attributes
    private List<String> listOrderSummaryids = new List<String>();
    private List<String> listFulfillmentOrderids = new List<String>();
    private List<FulfillmentOrder> listFOToUpdate = new List<FulfillmentOrder>();
    private List<FulfillmentOrder> listFOResponseToUpdate = new List<FulfillmentOrder>();
    private List<cel_transfer_fulfillment_order__c> listTFOToUpdate = new List<cel_transfer_fulfillment_order__c>();
    private List<ProcessException> listProcessExceptionToInsert = new List<ProcessException>();
    private List<ProcessException> listProcessExceptionToUpdate = new List<ProcessException>();
    public CEL_SRV004_PaymentStatusCegidNotif nextJob { get; set; }

    // Constructors
    public CEL_SRV004_PaymentStatusCegidNotif(List<String> OrderSummaryIds) {
        listOrderSummaryids = OrderSummaryIds;
    }
    public CEL_SRV004_PaymentStatusCegidNotif(List<String> OrderSummaryIds, List<String> FulfillmentOrderids) {
        listOrderSummaryids = OrderSummaryIds;
        listFulfillmentOrderids = FulfillmentOrderids;
    }

    // Execute Method Queable
    public void execute(QueueableContext context) {
        execute();
    }

    // Execute Method ReUsable
    public void execute() {
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(listOrderSummaryids.get(0));
        for (FulfillmentOrder FulfillmentOrderLine : orderSum.FulfillmentOrders) {
            // Fulfillment Summary
            if (
                listFulfillmentOrderids.isEmpty() || (!listFulfillmentOrderids.isEmpty() && listFulfillmentOrderids.contains(FulfillmentOrderLine.Id))
            ) {
                FulfillmentOrder FulfillmentSum = CEL_DM003_FulfillmentOrder.getById(FulfillmentOrderLine.Id);
                //Close old PE from this type
                listProcessExceptionToUpdate.addAll(
                    CEL_OMS_Utils.resolveProcessExceptions(
                        FulfillmentSum.ProcessExceptions,
                        new List<String>{ CEL_OMS_Constants.TALEND_EXPORT_PAYMENT_PE_TYPE }
                    )
                );
                // Transfert Summary
                Map<Id, cel_transfer_fulfillment_order__c> mapTransferSummaryById = new Map<Id, cel_transfer_fulfillment_order__c>();

                Set<Id> listTransferFulfillmentIds = new Set<Id>();
                for (cel_transfer_fulfillment_order__c myTransfer : FulfillmentSum.Transfers_Fulfillment_Orders__r) {
                    listTransferFulfillmentIds.add(myTransfer.Id);
                }
                if (listTransferFulfillmentIds != null && listTransferFulfillmentIds.size() > 0) {
                    List<cel_transfer_fulfillment_order__c> tList = CEL_DM007_TransferFulfillmentOrder.getByIds(listTransferFulfillmentIds);
                    for (cel_transfer_fulfillment_order__c myTransfer : tList) {
                        mapTransferSummaryById.put(myTransfer.Id, myTransfer);
                    }
                }

                try {
                    Nebula.Logger.setScenario('Export PaymentStatus ('+FulfillmentSum.cel_capture_status__c+') of FO Cegid de ' + FulfillmentSum.FulfillmentOrderNumber);
                    Nebula.Logger.info('Export PaymentStatus of FO Cegid de ' + FulfillmentSum.FulfillmentOrderNumber, FulfillmentSum.Id);
                    Nebula.Logger.info('PaymentStatus is ' + FulfillmentSum.cel_capture_status__c);
                    UpdatePaymentStatusFulfillmentOrderIntoCegid(
                        orderSum,
                        FulfillmentSum,
                        mapTransferSummaryById,
                        listFOToUpdate,
                        listTFOToUpdate,
                        listProcessExceptionToInsert,
                        listProcessExceptionToUpdate,
                        listFOResponseToUpdate
                    );
                    Nebula.Logger.info('Finishing export ' + FulfillmentSum.FulfillmentOrderNumber);
                } catch (Exception e) {
                    String PEmessage = 'Apex Exception : ' + e.getMessage();

                    ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                        CEL_OMS_Constants.TALEND_EXPORT_PAYMENT_PE_TYPE,
                        PEmessage,
                        e.getStackTraceString(),
                        FulfillmentOrderLine.Id,
                        listOrderSummaryids.get(0)
                    );
                    listProcessExceptionToInsert.add(processE);

                    // End
                    Nebula.logger.error('error: ' + PEmessage);
                    Nebula.Logger.info('Finishing export ' + FulfillmentSum.FulfillmentOrderNumber);
                }
                Nebula.Logger.saveLog();
            }
        }
        if (listFOToUpdate != null && listFOToUpdate.size() > 0) {
            update listFOToUpdate;
        }
        if (listFOResponseToUpdate != null && listFOResponseToUpdate.size() > 0) {
            update listFOResponseToUpdate;
        }
        if (listProcessExceptionToInsert != null && listProcessExceptionToInsert.size() > 0) {
            insert listProcessExceptionToInsert;
        }
        if (listProcessExceptionToUpdate != null && listProcessExceptionToUpdate.size() > 0) {
            update listProcessExceptionToUpdate;
        }
        if(nextJob != null) {
            System.enqueueJob(nextJob);
        }
    }

    /**
     * @author Babacar
     * @date 10/01/2022
     * @description This Methode Allow to call Talend To send Fulfillment Order and its related transfers
     * @param
     **/
    private static void UpdatePaymentStatusFulfillmentOrderIntoCegid(
        OrderSummary orderSum,
        FulfillmentOrder FulfillmentSum,
        Map<Id, cel_transfer_fulfillment_order__c> mapTransferSummaryById,
        List<FulfillmentOrder> listFOToUpdate,
        List<cel_transfer_fulfillment_order__c> listTFOToUpdate,
        List<ProcessException> listProcessExceptionToInsert,
        List<ProcessException> listProcessExceptionToUpdate,
        List<FulfillmentOrder> listFOResponseToUpdate
    ) {
        //has Transfer Context
        boolean hasTransfer = !FulfillmentSum.Transfers_Fulfillment_Orders__r.isEmpty();

        List<cel_transfer_fulfillment_order__c> transferSumList;
        if (hasTransfer) {
            transferSumList = FulfillmentSum.Transfers_Fulfillment_Orders__r;
        }

        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        Map<String, String> headers = new Map<String, String>();

        // HomeDelivery ws params
        CEL_WS_Parameter__mdt hdParam = wsParameters.get(CEL_OMS_Constants.TALEND_EXPORT_FO_Y2_CAPTURE_STATUS);
        // header
        headers.put('AppId', hdParam.CEL_Application_Id__c);
        headers.put('apiKey', hdParam.CEL_Application_Key__c);
        headers.put('Content-Type', hdParam.CEL_Content_Type__c);
        // Request Body
        CEL_WRP002_TalendExportFO_Request talendFORequestWR = CEL_EM002_TALEND.buildTalendFORequestForUpdateStatus(
            orderSum,
            FulfillmentSum,
            transferSumList,
            mapTransferSummaryById
        );
        String jsonBody = JSON.serialize(talendFORequestWR, false);
        jsonBody = jsonBody.replace('"cel_currency":', '"currency":');
        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPatch(
            hdParam.CEL_Endpoint__c,
            headers,
            jsonBody,
            (Integer) hdParam.CEL_TimeOut__c,
            hdParam.CEL_is_Save_Log_Mode__c
        );

        if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
            //update Fulfillment Order
            listFOToUpdate.add(new FulfillmentOrder(Id = FulfillmentSum.Id, cel_capture_status_exported__c = true));
        } else {
            CEL_EM002_TALEND.manageTalendErrorMessages(
                FulfillmentSum.OrderSummaryId,
                FulfillmentSum,
                httpResponse.getBody(),
                CEL_OMS_Constants.TALEND_EXPORT_PAYMENT_PE_TYPE,
                listProcessExceptionToInsert,
                listProcessExceptionToUpdate
            );
        }
    }
}