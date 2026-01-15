/**
 * @File Name          : CEL_SRV002_TALEND.apxc
 * @Description        :
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 12-11-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-07-2022   Quentin Debaudringhien         Initial Version
 **/
public with sharing class CEL_SRV002_TALEND implements Queueable, Database.AllowsCallouts {
    // Attributes
    private List<String> listOrderSummaryids = new List<String>();
    private List<String> listFulfillmentOrderids = new List<String>();
    private List<FulfillmentOrder> listFOToUpdate = new List<FulfillmentOrder>();
    private List<FulfillmentOrder> listFOResponseToUpdate = new List<FulfillmentOrder>();
    private List<cel_transfer_fulfillment_order__c> listTFOToUpdate = new List<cel_transfer_fulfillment_order__c>();
    private List<ProcessException> listProcessExceptionToInsert = new List<ProcessException>();
    private List<ProcessException> listProcessExceptionToUpdate = new List<ProcessException>();

    // Constructors
    public CEL_SRV002_TALEND(List<String> OrderSummaryIds) {
        listOrderSummaryids = OrderSummaryIds;
    }
    public CEL_SRV002_TALEND(List<String> OrderSummaryIds, List<String> FulfillmentOrderids) {
        listOrderSummaryids = OrderSummaryIds;
        listFulfillmentOrderids = FulfillmentOrderids;
    }

    // Execute Method Queable
    public void execute(QueueableContext context) {
        execute();
    }

    // Execute Method ReUsable
    public void execute() {
        if (!listOrderSummaryids.isEmpty()) {
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(listOrderSummaryids.get(0));
            List<FulfillmentOrder> FulfillmentList = CEL_DM003_FulfillmentOrder.getByOrderSumId(orderSum.Id);
            for (FulfillmentOrder FulfillmentSum : FulfillmentList) {
                // Fulfillment Summary
                if (
                    FulfillmentSum.cel_exported__c == false &&
                    (listFulfillmentOrderids.isEmpty() || (!listFulfillmentOrderids.isEmpty() && listFulfillmentOrderids.contains(FulfillmentSum.Id)))
                ) {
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
                        Nebula.Logger.setScenario('Export Cegid de ' + FulfillmentSum.FulfillmentOrderNumber);
                        Nebula.Logger.info('Export Cegid de ' + FulfillmentSum.FulfillmentOrderNumber, FulfillmentSum.Id);
                        CreateFO(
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
                        Nebula.Logger.saveLog();
                    } catch (Exception e) {
                        //DO NOT CREATE PE IF ALREADY EXIST
                        String PEmessage = 'Apex Exception : ' + e.getMessage();
                        ProcessException[] existingPE = CEL_DM009_ProcessExcept.getOpenPE_ByFulfillmentIdsAndType(
                            new List<String>{ FulfillmentSum.Id },
                            CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE
                        );
                        if (existingPE.isEmpty()) {
                            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                                CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE,
                                PEmessage,
                                e.getStackTraceString(),
                                FulfillmentSum.Id,
                                orderSum.Id
                            );
                            listProcessExceptionToInsert.add(processE);
                        }

                        // End
                        Nebula.Logger.info('Finishing export ' + FulfillmentSum.FulfillmentOrderNumber);
                        Nebula.Logger.saveLog();
                    }
                }
            }
        } else {
            Nebula.logger.error('listOrderSummaryids is empty');
            Nebula.Logger.saveLog();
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

        if (listTFOToUpdate != null && listTFOToUpdate.size() > 0) {
            update listTFOToUpdate;
            List<FulfillmentOrder> listClassicOnHold = new List<FulfillmentOrder>();
            for (cel_transfer_fulfillment_order__c myTransf : listTFOToUpdate) {
                FulfillmentOrder fulfillmentOnHold = new FulfillmentOrder(
                    Id = myTransf.cel_parent_fulfillment__c,
                    Status = CEL_OMS_Constants.status_onHold,
                    cel_exported__c = true
                );
                if (!listClassicOnHold.contains(fulfillmentOnHold)) {
                    listClassicOnHold.add(fulfillmentOnHold);
                }
            }
            if (listClassicOnHold != null && listClassicOnHold.size() > 0) {
                update listClassicOnHold;
            }
        }
    }

    /**
     * @author Quentin
     * @date 23/06/2022
     * @description This Methode Allow to call Talend To send Fulfillment Order and its related transfers
     * @param
     **/
    private static void CreateFO(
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
        CEL_WS_Parameter__mdt hdParam = wsParameters.get(CEL_OMS_Constants.TALEND_EXPORT_FO);
        // header
        headers.put('AppId', hdParam.CEL_Application_Id__c);
        headers.put('apiKey', hdParam.CEL_Application_Key__c);
        headers.put('Content-Type', hdParam.CEL_Content_Type__c);
        // Request Body
        CEL_WRP002_TalendExportFO_Request talendFORequestWR = CEL_EM002_TALEND.buildTalendFORequest(
            orderSum,
            FulfillmentSum,
            transferSumList,
            mapTransferSummaryById
        );
        String jsonBody = JSON.serialize(talendFORequestWR, false);
        jsonBody = jsonBody.replace('"cel_currency":', '"currency":');
        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            hdParam.CEL_Endpoint__c,
            headers,
            jsonBody,
            (Integer) hdParam.CEL_TimeOut__c,
            hdParam.CEL_is_Save_Log_Mode__c
        );

        if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
            listFOResponseToUpdate.add(CEL_EM002_TALEND.manageResponseExportFO(orderSum, fulfillmentSum, transferSumList, httpResponse));
            //update Fulfillment Order

            listFOToUpdate.add(new FulfillmentOrder(Id = FulfillmentSum.Id, Status = CEL_OMS_Constants.status_exported, cel_exported__c = true));
            if (hasTransfer) {
                for (cel_transfer_fulfillment_order__c t : transferSumList) {
                    listTFOToUpdate.add(
                        new cel_transfer_fulfillment_order__c(
                            Id = t.id,
                            cel_status__c = CEL_OMS_Constants.status_exported,
                            cel_parent_fulfillment__c = t.cel_parent_fulfillment__c
                        )
                    );
                }
            }
        } else {
            FulfillmentOrder foToUpdate = CEL_EM002_TALEND.manageTalendErrorMessages(
                FulfillmentSum.OrderSummaryId,
                FulfillmentSum,
                httpResponse.getBody(),
                CEL_OMS_Constants.TALEND_EXPORT_FULFILLMENT_PE_TYPE,
                listProcessExceptionToInsert,
                listProcessExceptionToUpdate
            );

            if (foToUpdate != null) {
                listFOToUpdate.add(foToUpdate);
            }
        }
    }
}