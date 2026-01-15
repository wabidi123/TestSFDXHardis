/**
 * @description       :
 * @author            : Quentin Debaudringhien
 * @group             :
 * @last modified on  : 24-03-2025
 * @last modified by  : Ahmed Jouini
 * @ticket CELOMS-1850 [PRE ORDER][LOT 1] : create PE for PRE ORDER process
 **/
global with sharing class CEL_OMS_BAT013_Initialize_PreOrder implements Database.Batchable<sObject>, Database.Stateful, Schedulable, Database.AllowsCallouts {
    List<cel_pre_order_campaign__c> listCampaignToUpdate = new List<cel_pre_order_campaign__c>();
    Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
    // API Params
    CEL_WS_Parameter__mdt paramInit = wsParameters.get(CEL_OMS_Constants.ALGO_INIT_STOCK);
    CEL_WS_Parameter__mdt paramQuota = wsParameters.get(CEL_OMS_Constants.ALGO_QUOTA_INIT);

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    OwnerId,
                    Name,
                    cel_stock_zone__c,
                    cel_algo_quota_id__c,
                    cel_external_reference_anaplan__c,
                    cel_default_stock_location__r.cel_store_external_reference__c,
                    cel_product__r.cel_id_sku__c,
                    cel_pre_order_quantity__c,
                    cel_quantity_consumption__c,
                    cel_collection__c,
                    cel_start_date__c,
                    cel_algo_initialization_status__c,
                    (
                        SELECT
                            Id,
                            OwnerId,
                            AttachedToId,
                            CaseId,
                            Message,
                            Category,
                            ExternalReference,
                            OrderSummaryId,
                            Priority,
                            Severity,
                            Status,
                            cel_type__c
                        FROM ProcessExceptions
                    )
                FROM cel_pre_order_campaign__c
                WHERE
                    cel_start_date__c <= NEXT_N_DAYS:2
                    AND cel_status__c != :CEL_OMS_Constants.CLOSED
                    AND cel_end_date__c >= TODAY
                    AND (cel_algo_initialization_status__c = :CEL_OMS_Constants.EXPORT_NEW
                    OR cel_algo_initialization_status__c = :CEL_OMS_Constants.EXPORT_ERROR)
            ]
        );
    }
    public void execute(Database.BatchableContext bc, List<cel_pre_order_campaign__c> preOrders) {
        List<ProcessException> listPEsToInsert = new List<ProcessException>();
        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        List<cel_pre_order_campaign__c> listCampaignToUpdate = new List<cel_pre_order_campaign__c>();
        Nebula.Logger.setScenario('Batch Initialization fictive stock preOrder campaign');
        for (cel_pre_order_campaign__c preOrderSum : preOrders) {
            CEL_OMS_Utils.addDelayWithSafety();
            if (preOrderSum.ProcessExceptions != null) {
                listPEsToUpdate.addAll(
                    CEL_OMS_Utils.resolveProcessExceptions(preOrderSum.ProcessExceptions, CEL_OMS_Constants.ALGO_INITIALIZATION_PREORDER_PE_TYPE)
                );
            }
            Nebula.Logger.info('Initialization fictive stock preOrder campaign:  ' + preOrderSum.cel_external_reference_anaplan__c, preOrderSum.Id);
            try {
                Nebula.Logger.info('Initialization fictive stock');

                Nebula.Logger.info(
                    'Stock location : ' +
                        preOrderSum.cel_default_stock_location__r.cel_store_external_reference__c +
                        ' ,Sku : ' +
                        preOrderSum.cel_product__r.cel_id_sku__c +
                        ' ,Quantity : ' +
                        preOrderSum.cel_pre_order_quantity__c
                );
                String endpoint = String.format(
                    paramInit.CEL_Endpoint__c,
                    new List<Object>{
                        preOrderSum.cel_default_stock_location__r.cel_store_external_reference__c,
                        preOrderSum.cel_product__r.cel_id_sku__c,
                        preOrderSum.cel_pre_order_quantity__c
                    }
                );
                String jsonBody = '';
                Map<String, String> headers = new Map<String, String>();
                headers.put('Content-Length', '0');

                // Call
                HttpResponse httpResponse = CEL_HTTP_Utils.calloutPut(
                    endpoint,
                    headers,
                    jsonBody,
                    (Integer) paramInit.CEL_TimeOut__c,
                    paramInit.CEL_is_Save_Log_Mode__c
                );

                if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                    //IF INIT STOCK OK TRY QUOTA
                    Nebula.Logger.info('Initialization QUOTA');
                    Map<String, String> headerQuota = new Map<String, String>();

                    CEL_WRP001_AlgoQuotaRequest algoQuotaRequestWR = CEL_EM001_Algo.buildAlgoQuotaRequest(preOrderSum);
                    jsonBody = JSON.serialize(algoQuotaRequestWR, true);
                    HttpResponse httpResponseQuota = CEL_HTTP_Utils.calloutPost(
                        paramQuota.CEL_Endpoint__c,
                        headerQuota,
                        jsonBody,
                        (Integer) paramQuota.CEL_TimeOut__c,
                        paramQuota.CEL_is_Save_Log_Mode__c
                    );

                    if (httpResponseQuota.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                        List<CEL_WRP001_AlgoQuotaResp> responseWrp = CEL_WRP001_AlgoQuotaResp.parseList(httpResponseQuota.getBody());

                        cel_pre_order_campaign__c campaign = new cel_pre_order_campaign__c(
                            id = preOrderSum.Id,
                            cel_algo_initialization_status__c = CEL_OMS_Constants.EXPORT_EXPORTED,
                            cel_algo_quota_id__c = Integer.valueOf(responseWrp.get(0).id)
                        );
                        listCampaignToUpdate.add(campaign);
                    } else {
                        listCampaignToUpdate.add(
                            handlePreOrderError(
                                CEL_OMS_Constants.ALGO_INITIALIZATION_PREORDER_PE_TYPE,
                                listPEsToInsert,
                                preOrderSum.Id,
                                httpResponseQuota,
                                httpResponseQuota.getBody()
                            )
                        );
                    }
                } else {
                    listCampaignToUpdate.add(
                        handlePreOrderError(
                            CEL_OMS_Constants.ALGO_INITIALIZATION_PREORDER_PE_TYPE,
                            listPEsToInsert,
                            preOrderSum.Id,
                            httpResponse,
                            httpResponse.getBody()
                        )
                    );
                }
            } catch (Exception e) {
                listCampaignToUpdate.add(
                    handlePreOrderError(CEL_OMS_Constants.ALGO_INITIALIZATION_PREORDER_PE_TYPE, listPEsToInsert, preOrderSum.Id, null, e.getMessage())
                );

                Nebula.Logger.error('PreOrder initialization error - Message : ' + e.getMessage());
                Nebula.Logger.error('PreOrder initialization error - StackTrace : ' + e.getStackTraceString());
            }
            Nebula.Logger.info('Finishing preOrder init');
            Nebula.Logger.saveLog();
        }

        if (!listCampaignToUpdate.isEmpty()) {
            update listCampaignToUpdate;
        }
        // Insert process exceptions if needed
        if (!listPEsToInsert.isEmpty()) {
            insert listPEsToInsert;
        }

        if (!listPEsToUpdate.isEmpty()) {
            update listPEsToUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
    }

    public void execute(SchedulableContext sc) {
        CEL_OMS_BAT013_Initialize_PreOrder b = new CEL_OMS_BAT013_Initialize_PreOrder();
        Database.executeBatch(b, 50);
    }

    global static void schedule() {
        CEL_OMS_BAT013_Initialize_PreOrder batchSch = new CEL_OMS_BAT013_Initialize_PreOrder();
        String cronExp = '0 0 9 * * ?';
        System.schedule('Batch OMS Initialize preOrder Compaign', cronExp, batchSch);
    }
    /**
     * @description
     * @author Ahmed JOUINI | 26-03-2025
     * @param List<ProcessException> listPEsToInsert
     * @param String preOrderId
     * @param HttpResponse httpResponse
     * @param String errorMessage
     **/
    public static cel_pre_order_campaign__c handlePreOrderError(
        String type,
        List<ProcessException> listPEsToInsert,
        String preOrderId,
        HttpResponse httpResponse,
        String errorMessage
    ) {
        listPEsToInsert.add(
            CEL_OMS_Utils.createProcessExceptionFromType(type, errorMessage, httpResponse != null ? httpResponse.getBody() : '', preOrderId, null)
        );
        if (type == CEL_OMS_Constants.ALGO_INITIALIZATION_PREORDER_PE_TYPE) {
            return new cel_pre_order_campaign__c(Id = preOrderId, cel_algo_initialization_status__c = CEL_OMS_Constants.EXPORT_ERROR);
        } else {
            return new cel_pre_order_campaign__c(
                Id = preOrderId,
                cel_status__c = CEL_OMS_Constants.CLOSED,
                cel_algo_initialization_status__c = CEL_OMS_Constants.EXPORT_ERROR
            );
        }
    }
}