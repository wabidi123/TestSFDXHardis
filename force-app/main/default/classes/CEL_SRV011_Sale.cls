/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 09-06-2025
 * @last modified by  : Ahmed  Jouini
 * Ticket : Pull Request 14368: CELOMS-1973 [SEAMLESS][ALERT EMAIL] - PBL paid e-mail for stockist preparation
 **/
public with sharing class CEL_SRV011_Sale {
    public static List<ProcessException> listPEsToUpdate = new List<ProcessException>();
    public static List<OrderDeliveryGroupSummary> listOdgsToUpdate = new List<OrderDeliveryGroupSummary>();
    public static Set<OrderDeliveryGroupSummary> listOdgsEmailTracking = new Set<OrderDeliveryGroupSummary>();
    public static List<OrderSummary> listOSToUpdate = new List<OrderSummary>();
    public static List<Order> listOrderToUpdate = new List<Order>();
    public static List<cel_reservation__c> listReservationToUpdate = new List<cel_reservation__c>();
    public static List<ProcessException> listPEToInsert = new List<ProcessException>();
    public static Map<Id, List<OrderItemSummary>> mapOdgsOrderItem = new Map<Id, List<OrderItemSummary>>();
    public static Map<Id, List<cel_reservation__c>> mapOSReservation = new Map<Id, List<cel_reservation__c>>();
    public static Map<Id, OrderSummary> mapOS = new Map<Id, OrderSummary>();
    /**
     * @description
     * @author Ismail Mallek | 06-02-2024
     * @param String orderDeliveryGroupSummary
     **/
    @future(callout=true)
    public static void registerSale_future(String orderDeliveryGroupSummary) {
        OrderDeliveryGroupSummary odgs = (OrderDeliveryGroupSummary) JSON.deserialize(orderDeliveryGroupSummary, OrderDeliveryGroupSummary.class);
        Nebula.Logger.setScenario('Talend Sale Registration ' + odgs.OrderDeliveryGroupSummaryNumber);
        Nebula.Logger.info('Talend Sale Registration ' + odgs.OrderDeliveryGroupSummaryNumber, odgs.Id);
        try {
            registerSale(odgs);
        } catch (Exception e) {
            insert CEL_SRV011_Sale.logODGSExportError(e.getMessage(), e.getStackTraceString(), odgs, listOdgsToUpdate);
            Nebula.Logger.error('Error during Talend Sale Registration ' + odgs.OrderDeliveryGroupSummaryNumber, e);
        }
        Nebula.Logger.info('Finished Talend Sale Registration ' + odgs.OrderDeliveryGroupSummaryNumber);
        updateODGS(listOdgsToUpdate);
        Nebula.Logger.saveLog();
    }

    public static void registerSale(OrderDeliveryGroupSummary odgs) {
        registerSale(new List<OrderDeliveryGroupSummary>{ odgs });
    }
    /**
     * @description
     * @author Quentin Debaudringhien | 22-11-2024
     * @param String orderDeliveryGroupSummary
     **/
    public static void registerSale(List<OrderDeliveryGroupSummary> listOdgs) {
        Set<Id> orderDeliveryGroupSummaryIds = new Set<Id>();
        Set<Id> orderSummaryIds = new Set<Id>();
        for (OrderDeliveryGroupSummary odgs : listOdgs) {
            orderDeliveryGroupSummaryIds.add(odgs.Id);
            orderSummaryIds.add(odgs.OrderSummaryId);
        }

        // FULFILL ORDERSUMMARY MAP
        List<OrderSummary> orderSummaries = CEL_DM001_OrderSummary.getByIds(orderSummaryIds);
        mapOS = new Map<Id, OrderSummary>(orderSummaries);

        // FULFILL ODGS MAP
        List<OrderItemSummary> allOrderItemSummaries = CEL_DM012_OrderItemSummary.getByOrderDeliveryGroupSummaryIds(orderDeliveryGroupSummaryIds);
        for (OrderItemSummary item : allOrderItemSummaries) {
            if (!mapOdgsOrderItem.containsKey(item.OrderDeliveryGroupSummaryId)) {
                mapOdgsOrderItem.put(item.OrderDeliveryGroupSummaryId, new List<OrderItemSummary>());
            }
            mapOdgsOrderItem.get(item.OrderDeliveryGroupSummaryId).add(item);
        }

        // REMPLISSAGE MAP RESERVATION ORDER SUMMARY
        List<cel_reservation__c> allReservationList = CEL_DM016_Reservation.getTAReservationByOrderSummaryIds(orderSummaryIds);
        for (cel_reservation__c item : allReservationList) {
            if (!mapOSReservation.containsKey(item.cel_order_summary__c)) {
                mapOSReservation.put(item.cel_order_summary__c, new List<cel_reservation__c>());
            }
            mapOSReservation.get(item.cel_order_summary__c).add(item);
        }

        listPEsToUpdate = tabResolvePEs(orderSummaryIds, CEL_OMS_Constants.TALEND_REGISTER_SALE_PE_TYPE);

        for (OrderDeliveryGroupSummary odgs : listOdgs) {
            try {
                Nebula.Logger.info('Talend Sale Registration ' + odgs.OrderDeliveryGroupSummaryNumber, odgs.Id);
                HttpResponse httpResponse = talendRegisterSale(odgs);

                if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                    CEL_WRP013_TalendRegisterSaleResp responseWrp = CEL_WRP013_TalendRegisterSaleResp.parse(httpResponse.getBody());

                    // Update OrderDeliveryGroupSummary
                    OrderDeliveryGroupSummary odgsToUpdate = new OrderDeliveryGroupSummary(
                        Id = odgs.Id,
                        cel_y2_sales_stump__c = responseWrp.stump,
                        cel_y2_sales_number__c = responseWrp.cel_number,
                        cel_export_sale_registration__c = CEL_OMS_Constants.status_exported
                    );
                    listOdgsToUpdate.add(odgsToUpdate);

                    // call method to create Email tracking sales for TA
                    listOdgsEmailTracking.add(odgs);

                    if (odgs.OrderSummary.cel_global_delivery_type__c == CEL_OMS_Constants.DELIVERY_TA_SMALL) {
                        // Update OrderSummary
                        OrderSummary orderSummaryToUpdate = new OrderSummary(Id = odgs.OrderSummaryId, Status = CEL_OMS_Constants.STATUS_DELIVERED);
                        listOSToUpdate.add(orderSummaryToUpdate);

                        // Update Order
                        Order orderToUpdate = new Order(Id = odgs.OrderSummary.OriginalOrderId, Status = CEL_OMS_Constants.STATUS_DELIVERED);
                        listOrderToUpdate.add(orderToUpdate);
                    }

                    if (
                        odgs.OrderSummary.cel_global_delivery_type__c == CEL_OMS_Constants.DELIVERY_TA_SMALL ||
                        odgs.OrderSummary.cel_global_delivery_type__c == CEL_OMS_Constants.DELIVERY_MIX_BASKET
                    ) {
                        List<cel_reservation__c> reservationList = mapOSReservation.get(odgs.OrderSummaryId);
                        if (reservationList != null && reservationList.size() > 0) {
                            for (cel_reservation__c resa : reservationList) {
                                if (
                                    resa.cel_reservation_status_Y2__c == CEL_OMS_Constants.RESERVATION_INACTIVE &&
                                    resa.cel_reservation_status_algo__c == CEL_OMS_Constants.RESERVATION_INACTIVE
                                ) {
                                    resa.cel_reservation_status__c = CEL_OMS_Constants.RESERVATION_FAILED;
                                } else {
                                    resa.cel_reservation_status__c = CEL_OMS_Constants.RESERVATION_COMPLETED;
                                }
                                listReservationToUpdate.add(resa);
                            }
                        }
                    }
                    Nebula.Logger.info('Finishing export sale successfully ' + odgs.OrderDeliveryGroupSummaryNumber);
                } else {
                    CEL_WRP010_TalendExportReservationResp responseWrp = CEL_WRP010_TalendExportReservationResp.parse(httpResponse.getBody());
                    listPEToInsert.add(logODGSExportError(responseWrp.message, JSON.serializePretty(responseWrp), odgs, listOdgsToUpdate));
                }
            } catch (Exception e) {
                listPEToInsert.add(logODGSExportError(e.getMessage(), e.getStackTraceString(), odgs, listOdgsToUpdate));
            }
        }
        Nebula.Logger.saveLog();
        if (listPEsToUpdate.size() > 0) {
            update listPEsToUpdate;
        }
        if (listOSToUpdate.size() > 0) {
            update listOSToUpdate;
        }
        if (listOrderToUpdate.size() > 0) {
            update listOrderToUpdate;
        }

        updateODGS(listOdgsToUpdate);

        if (listReservationToUpdate.size() > 0) {
            // remove duplicates
            Map<Id, cel_reservation__c> resaMap = new Map<Id, cel_reservation__c>();
            for (cel_reservation__c resa : listReservationToUpdate) {
                resaMap.put(resa.Id, resa);
            }
            listReservationToUpdate = new List<cel_reservation__c>(resaMap.values());
            update listReservationToUpdate;
        }
        if (listPEToInsert.size() > 0) {
            insert listPEToInsert;
        }
        if (listOdgsEmailTracking.size() > 0) {
            for (OrderDeliveryGroupSummary odgs : listOdgsEmailTracking) {
                createEmailTracking(odgs, 'PBL_ORDER_SALE_CONFIRMATION');
            }
            CEL_SRV015_SendEmail_StockPreparation.send(listOdgsEmailTracking, CEL_OMS_Constants.OMS_MONITORING_EMAIL_STOCK_PREPARATION);
        }
    }
    /**
     * @description
     * @author Ismail Mallek | 06-02-2024
     * @param OrderDeliveryGroupSummary odgs
     * @return HttpResponse
     **/
    public static HttpResponse talendRegisterSale(OrderDeliveryGroupSummary odgs) {
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        Map<String, String> headers = new Map<String, String>();

        // ws params
        CEL_WS_Parameter__mdt hdParam = wsParameters.get(CEL_OMS_Constants.TALEND_REGISTER_SALE);
        // header
        headers.put('AppId', hdParam.CEL_Application_Id__c);
        headers.put('apiKey', hdParam.CEL_Application_Key__c);
        headers.put('Content-Type', hdParam.CEL_Content_Type__c);

        // Request Body
        List<OrderItemSummary> orderProductSummaries = mapOdgsOrderItem.get(odgs.Id);
        CEL_WRP013_TalendRegisterSaleReq registerSaleRequestWR = CEL_EM006_Sale.buildRegisterSaleRequest(odgs, orderProductSummaries);

        String jsonBody = CEL_WRP013_TalendRegisterSaleReq.parseSerialize(registerSaleRequestWR);

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            hdParam.CEL_Endpoint__c,
            headers,
            jsonBody,
            (Integer) hdParam.CEL_TimeOut__c,
            hdParam.CEL_is_Save_Log_Mode__c
        );
        return httpResponse;
    }
    /**
     * @description
     * @author Ismail Mallek | 26-03-2024
     * @param Id orderDeliveryGroupId
     **/
    @future(callout=true)
    public static void updateSale_future(Id orderDeliveryGroupId) {
        // Update macro transaction of a sale
        OrderDeliveryGroupSummary odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsByODGId(orderDeliveryGroupId);
        if (odgs != null && odgs.cel_y2_sales_stump__c != null && odgs.cel_y2_sales_number__c != null) {
            Nebula.Logger.setScenario('Talend update transaction of a Sale ' + odgs.OrderDeliveryGroupSummaryNumber);
            Nebula.Logger.info('Talend update macro transaction of a sale ' + odgs.OrderDeliveryGroupSummaryNumber, odgs.Id);

            HttpResponse httpResponse = talendUpdateSale(odgs);
            listPEsToUpdate = tabResolvePEs(new Set<Id>{ odgs.OrderSummaryId }, CEL_OMS_Constants.TALEND_UPDATE_SALE_PE_TYPE);
            if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                Nebula.Logger.info('Finishing update sale successfully ' + odgs.OrderDeliveryGroupSummaryNumber);
            } else {
                CEL_WRP010_TalendExportReservationResp responseWrp = CEL_WRP010_TalendExportReservationResp.parse(httpResponse.getBody());

                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.TALEND_UPDATE_SALE_PE_TYPE,
                    responseWrp.message,
                    httpResponse.getBody(),
                    odgs.OrderSummaryId,
                    odgs.OrderSummaryId
                );
                insert processE;

                Nebula.Logger.error('Sale update failed. OrderDeliveryGroupSummary number: ' + odgs.OrderDeliveryGroupSummaryNumber);
            }
            Nebula.Logger.saveLog();

            if (listPEsToUpdate.size() > 0) {
                update listPEsToUpdate;
            }
        }
    }
    /**
     * @description
     * @author Ismail Mallek | 26-03-2024
     * @param OrderDeliveryGroupSummary odgs
     * @return HttpResponse
     **/
    public static HttpResponse talendUpdateSale(OrderDeliveryGroupSummary odgs) {
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        Map<String, String> headers = new Map<String, String>();

        // ws params
        CEL_WS_Parameter__mdt hdParam = wsParameters.get(CEL_OMS_Constants.TALEND_UPDATE_SALE);
        // header
        headers.put('AppId', hdParam.CEL_Application_Id__c);
        headers.put('apiKey', hdParam.CEL_Application_Key__c);
        headers.put('Content-Type', hdParam.CEL_Content_Type__c);

        // Request Body
        CEL_WRP015_TalendUpdateSaleReq updateSaleRequestWR = CEL_EM006_Sale.buildUpdateSaleRequest(odgs);

        String jsonBody = CEL_WRP015_TalendUpdateSaleReq.parseSerialize(updateSaleRequestWR);

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPatch(
            hdParam.CEL_Endpoint__c,
            headers,
            jsonBody,
            (Integer) hdParam.CEL_TimeOut__c,
            hdParam.CEL_is_Save_Log_Mode__c
        );
        return httpResponse;
    }

    public static void createEmailTracking(OrderDeliveryGroupSummary odgs, String template) {
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(odgs.OrderSummaryId);
        if (
            orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_SEAMLESS &&
            orderSum.cel_payment_journey__c == CEL_OMS_Constants.PAYMENT_JOURNEY_PBL
        ) {
            // Create parameter to call flow create email
            Map<String, Object> Params = new Map<String, Object>();
            Params.put('emailTemplateCode', template);
            Params.put('orderSummaryRecord', orderSum);
            Params.put('orderDeliveryGroupSummaryRecord', odgs);

            // Create instance of Interview
            Flow.Interview.Celine_Subflow_Create_Email_Tracking createEmailTracking = new Flow.Interview.Celine_Subflow_Create_Email_Tracking(Params);

            // Invoke start method
            createEmailTracking.start();
        }
    }

    public static List<ProcessException> tabResolvePEs(Set<Id> SetOrderSum, String template) {
        List<ProcessException> PEs = CEL_DM009_ProcessExcept.getOpenPEByOrderSummaryIdsAndTypes(SetOrderSum, new List<String>{ template });
        listPEsToUpdate.addAll(CEL_OMS_Utils.resolveProcessExceptions(PEs, template));
        return listPEsToUpdate;
    }

    public static ProcessException logODGSExportError(
        String message,
        String description,
        OrderDeliveryGroupSummary odgs,
        List<OrderDeliveryGroupSummary> listOdgsToUpdate
    ) {
        ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
            CEL_OMS_Constants.TALEND_REGISTER_SALE_PE_TYPE,
            message,
            description,
            odgs.OrderSummaryId,
            odgs.OrderSummaryId
        );
        Double retryNumber = (odgs.cel_sale_retry_number__c == null) ? 1 : (odgs.cel_sale_retry_number__c + 1);
        OrderDeliveryGroupSummary odgsToUpdate = new OrderDeliveryGroupSummary(
            Id = odgs.Id,
            cel_export_sale_registration__c = CEL_OMS_Constants.STATUS_ERROR,
            cel_sale_retry_number__c = retryNumber
        );
        listOdgsToUpdate.add(odgsToUpdate);
        Nebula.Logger.error('Sale registration failed. OrderDeliveryGroupSummary number: ' + odgs.OrderDeliveryGroupSummaryNumber);
        Nebula.Logger.error('Register Sale Exception - Message : ' + message);
        Nebula.Logger.error('Register Sale Exception - Description : ' + description);
        return processE;
    }

    public static void updateODGS(List<OrderDeliveryGroupSummary> listOdgsToUpdate) {
        if (listOdgsToUpdate.size() > 0) {
            // remove duplicates
            Map<Id, OrderDeliveryGroupSummary> odgsMap = new Map<Id, OrderDeliveryGroupSummary>();
            for (OrderDeliveryGroupSummary odgs : listOdgsToUpdate) {
                odgsMap.put(odgs.Id, odgs);
            }
            listOdgsToUpdate = new List<OrderDeliveryGroupSummary>(odgsMap.values());
            update listOdgsToUpdate;
        }
    }
}