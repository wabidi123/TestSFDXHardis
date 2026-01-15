/**
 * @description       :
 * @author            : Quentin Debaudringhien
 * @group             :
 * @last modified on  : 18-02-2025
 * @last modified by  : Quentin Debauaudringhien
 **/
global with sharing class CEL_OMS_BAT014_Close_PreOrder implements Database.Batchable<sObject>, Schedulable, Database.AllowsCallouts {   
    Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
    // API Params
    CEL_WS_Parameter__mdt paramUpdateFictive = wsParameters.get(CEL_OMS_Constants.ALGO_INIT_STOCK);
    CEL_WS_Parameter__mdt paramQuota = wsParameters.get(CEL_OMS_Constants.ALGO_QUOTA_DELETE);
    Date endDate = System.Now().date();
    // constructor
    public CEL_OMS_BAT014_Close_PreOrder() {
    }

    public CEL_OMS_BAT014_Close_PreOrder(Date inputEndDate) {
        this.endDate = inputEndDate;       
    }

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
                    cel_end_date__c,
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
                    cel_end_date__c < :endDate
                    AND cel_algo_initialization_status__c != :CEL_OMS_Constants.COMPLETED
                    AND cel_algo_quota_id__c != NULL
            ]
        );
    }
    public void execute(Database.BatchableContext bc, List<cel_pre_order_campaign__c> preOrders) {
        List<ProcessException> listPEsToInsert = new List<ProcessException>();
        List<cel_pre_order_campaign__c> listCampaignToUpdate = new List<cel_pre_order_campaign__c>();
        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        Nebula.Logger.setScenario('Batch Close preOrder campaign');
        for (cel_pre_order_campaign__c preOrderSum : preOrders) {
            CEL_OMS_Utils.addDelayWithSafety();
            if (preOrderSum.ProcessExceptions != null) {
                listPEsToUpdate.addAll(
                    CEL_OMS_Utils.resolveProcessExceptions(preOrderSum.ProcessExceptions, CEL_OMS_Constants.ALGO_CLOSING_PREORDER_PE_TYPE)
                );
            }
            Nebula.Logger.info('Close preOrder campaign : ' + preOrderSum.cel_external_reference_anaplan__c, preOrderSum.Id);

            try {
                Nebula.Logger.info('Update fictive stock to 0');

                Nebula.Logger.info(
                    'Stock location : ' +
                    preOrderSum.cel_default_stock_location__r.cel_store_external_reference__c +
                    ' ,Sku : ' +
                    preOrderSum.cel_product__r.cel_id_sku__c +
                    ' , original Quantity : ' +
                    preOrderSum.cel_pre_order_quantity__c
                );

                String endpoint = String.format(
                    paramUpdateFictive.CEL_Endpoint__c,
                    new List<Object>{
                        preOrderSum.cel_default_stock_location__r.cel_store_external_reference__c,
                        preOrderSum.cel_product__r.cel_id_sku__c,
                        0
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
                    (Integer) paramUpdateFictive.CEL_TimeOut__c,
                    paramUpdateFictive.CEL_is_Save_Log_Mode__c
                );

                if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                    //IF Update STOCK OK TRY QUOTA
                    Nebula.Logger.info('DELETE QUOTA');
                    Map<String, String> headerQuota = new Map<String, String>();
                    headers.put('Content-Length', '0');

                    endpoint = String.format(paramQuota.CEL_Endpoint__c, new List<Object>{ preOrderSum.cel_algo_quota_id__c });
                    jsonBody = '';
                    HttpResponse httpResponseQuota = CEL_HTTP_Utils.calloutDelete(
                        endpoint,
                        headerQuota,
                        jsonBody,
                        (Integer) paramQuota.CEL_TimeOut__c,
                        paramQuota.CEL_is_Save_Log_Mode__c
                    );

                    if (httpResponseQuota.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                        cel_pre_order_campaign__c campaign = new cel_pre_order_campaign__c(
                            id = preOrderSum.Id,
                            cel_status__c = CEL_OMS_Constants.CLOSED,
                            cel_algo_initialization_status__c = CEL_OMS_Constants.COMPLETED
                        );
                        listCampaignToUpdate.add(campaign);
                    } else {
                        listCampaignToUpdate.add(
                            CEL_OMS_BAT013_Initialize_PreOrder.handlePreOrderError(
                                CEL_OMS_Constants.ALGO_CLOSING_PREORDER_PE_TYPE,
                                listPEsToInsert,
                                preOrderSum.Id,
                                httpResponseQuota,
                                httpResponseQuota.getBody()
                            )
                        );
                    }
                } else {
                    listCampaignToUpdate.add(
                        CEL_OMS_BAT013_Initialize_PreOrder.handlePreOrderError(
                            CEL_OMS_Constants.ALGO_CLOSING_PREORDER_PE_TYPE,
                            listPEsToInsert,
                            preOrderSum.Id,
                            httpResponse,
                            httpResponse.getBody()
                        )
                    );
                }
            } catch (Exception e) {
                listCampaignToUpdate.add(
                    CEL_OMS_BAT013_Initialize_PreOrder.handlePreOrderError(
                        CEL_OMS_Constants.ALGO_CLOSING_PREORDER_PE_TYPE,
                        listPEsToInsert,
                        preOrderSum.Id,
                        null,
                        e.getMessage()
                    )
                );

                Nebula.Logger.error('Close PreOrder error - Message : ' + e.getMessage());
                Nebula.Logger.error('Close PreOrder error - StackTrace : ' + e.getStackTraceString());
            }
            Nebula.Logger.info('Finishing Close preOrder');
            Nebula.Logger.saveLog();
        }

        // Update campaigns if needed
        if (!listCampaignToUpdate.isEmpty()) {
            System.debug('listCampaignToUpdate' + listCampaignToUpdate);

            update listCampaignToUpdate;
        }

        // Insert process exceptions if needed
        if (!listPEsToInsert.isEmpty()) {
            insert listPEsToInsert;
        }

        if (!listPEsToUpdate.isEmpty()) {
            update listPEsToUpdate;
        }

        Nebula.Logger.info('Finishing Close preOrder');
        Nebula.Logger.saveLog();
    }

    public void finish(Database.BatchableContext bc) {
    }

    public void execute(SchedulableContext sc) {
        CEL_OMS_BAT014_Close_PreOrder b = new CEL_OMS_BAT014_Close_PreOrder();
        Database.executeBatch(b, 50);
    }

    global static void schedule() {
        CEL_OMS_BAT014_Close_PreOrder batchSch = new CEL_OMS_BAT014_Close_PreOrder();
        String cronExp = '0 0 8 * * ?';
        System.schedule('Batch OMS Close preOrder Campaign', cronExp, batchSch);
    }
}