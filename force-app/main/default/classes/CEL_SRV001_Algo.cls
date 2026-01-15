/**
 * @File Name          : CEL_SRV001_Algo.cls
 * @Description        :
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 07-15-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    23/06/2022   Pape Babacar DIOUF          Initial Version
 * 1.1    07/02/2023   Amine Kharmache             CELOMS-357 : rework manual realloc - close Allocation PE
 **/
public with sharing class CEL_SRV001_Algo implements Database.AllowsCallouts {
    private enum DeliveryMethod {
        HD,
        CC
    }

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to call Asyncroniously Algo for allocation and Create Fulfillment Order
     * @param
     **/
    @future(callout=true)
    public static void allocAndCreateFO_Future(String OrderSummaryId) {
        OrderSummary orderSum;
        try {
            orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
            Nebula.Logger.setScenario('Allocation de l\'OS ' + orderSum.OrderNumber);
            // biginning
            Nebula.Logger.info('Allocation Algo ', OrderSummaryId);

            allocAndCreateFO(OrderSummaryId);
        } catch (Exception e) {
            Nebula.Logger.error('Exception - Message : ' + e.getMessage());
            Nebula.Logger.error('Exception - StackTrace : ' + e.getStackTraceString());
            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_LOG_PE_TYPE,
                e.getMessage(),
                e.getStackTraceString(),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
            orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
             if (orderSum.Status == CEL_OMS_Constants.status_validated) {
                update new OrderSummary(
                    Id = orderSum.Id,
                    Status = CEL_OMS_Constants.status_allocationFailed
                );
            }
        }
        Nebula.Logger.info('Finishing allocation');
        Nebula.Logger.saveLog();
    }

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to call Asyncroniously Algo for allocation and Create Fulfillment Order
     * @param
     **/
    @future(callout=true)
    public static void reAllocAndCreateFO_Future(String OrderSummaryId, String FulfillmentOrderId) {
        try {
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
            Nebula.Logger.setScenario('reAllocation de l\'OS ' + orderSum.OrderNumber);
            // biginning
            Nebula.Logger.info('reAllocation Algo ', OrderSummaryId);
            allocAndCreateFOReAllocation(OrderSummaryId, FulfillmentOrderId);
        } catch (Exception e) {
            Nebula.Logger.error('Exception - Message : ' + e.getMessage());
            Nebula.Logger.error('Exception - StackTrace : ' + e.getStackTraceString());

            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_LOG_PE_TYPE,
                e.getMessage(),
                e.getStackTraceString(),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
        }
        Nebula.Logger.info('Finishing reAllocation');
        Nebula.Logger.saveLog();
    }

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to call Algo for allocation and Create Fulfillment Order
     * @param
     **/
    private static void allocAndCreateFO(String OrderSummaryId) {
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        Map<String, String> headers = new Map<String, String>();

        // Click & Collect Or Home-delivery Context variable
        // HomeDelivery OR Click&Clollect ws params
        String dt = orderSum.cel_global_delivery_type__c;

        if (dt == 'MU') {
            if (orderSum.OrderDeliveryGroupSummaries.size() == 1) {
                dt = orderSum.OrderDeliveryGroupSummaries.get(0).OrderDeliveryMethod.cel_delivery_type__c;
            } else {
                // After MVP....
                CEL_OMS_Utils.createProcessException_MM(
                    'HORS-Scope-MVP',
                    'category',
                    'Multi-Delivery Methods',
                    orderSum.Id,
                    orderSum.Id,
                    CEL_OMS_Constants.logger_processException
                );
                return;
            }
        }

        CEL_WS_Parameter__mdt param = dt == DeliveryMethod.HD.name()
            ? wsParameters.get(CEL_OMS_Constants.ALGO_ALLOCATION_HD)
            : (dt == DeliveryMethod.CC.name() ? wsParameters.get(CEL_OMS_Constants.ALGO_ALLOCATION_CC) : null);

        if (param != null && DeliveryMethod.values().contains(DeliveryMethod.valueOf(dt))) {
            // header
            headers.put('AppId', param.CEL_Application_Id__c);
            headers.put('apiKey', param.CEL_Application_Key__c);
            headers.put('Content-Type', param.CEL_Content_Type__c);
            // Request Body
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo.buildAlgoAllocationRequest(orderSum, dt);
            String jsonBody = JSON.serialize(algoAllocRequestWR, true);

            // Call
            HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
                param.CEL_Endpoint__c,
                headers,
                jsonBody,
                (Integer) param.CEL_TimeOut__c,
                param.CEL_is_Save_Log_Mode__c
            );
            if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                if (dt == DeliveryMethod.HD.name()) {
                    CEL_EM001_Algo.manageResponseCreateHDFO(orderSum, httpResponse);
                } else if (dt == DeliveryMethod.CC.name()) {
                    CEL_EM001_Algo.manageResponseCreateCCFO(orderSum, httpResponse);
                }

                //Closing Allocation ProcessExceptions.
                CEL_EM001_Algo.closeAllocationProcessException(orderSum);

                //update order summary
                Integer nbExistingPe = CEL_DM009_ProcessExcept.countByOrderSummaryIdAndTypes(
                    orderSum.Id,
                    CEL_OMS_Constants.PROCESS_EXCEPTION_ALLOCATION_TYPES
                );
                OrderSummary orderSumToUpdate = new OrderSummary(Id = OrderSummaryId, cel_allocation_done__c = true);
                if (orderSum.status == CEL_OMS_Constants.status_allocationFailed && nbExistingPe == 0)
                    orderSumToUpdate.status = CEL_OMS_Constants.status_validated;
                update orderSumToUpdate;

                //Add payment Allocations
                if (orderSum.cel_is_multi_payment__c == true) {
                    CEL_PaymentAllocationService.createPaymentAllocation(orderSum.Id);
                }
            } else {
                CEL_EM001_Algo_Helper.manageAlgoErrorMessages(OrderSummaryId, httpResponse.getBody(), 'fulfillmentOrder');
                Nebula.Logger.error('CALLOUT : Allocation Business Exception - Message : ' + httpResponse.getBody(), OrderSummaryId);
            }
        }
    }

    private static void allocAndCreateFOReAllocation(String OrderSummaryId, String FulfillmentOrderId) {
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);

        // FulfillmentOrder Datas - ReAllocation request
        FulfillmentOrder FulfillmentSum = CEL_DM003_FulfillmentOrder.getById(FulfillmentOrderId);
        //Manual Reallocation Context
        Boolean isManualReallocContext = (FulfillmentSum != null) ? FulfillmentSum.cel_elligible_for_realloc__c : false;
        if (!isManualReallocContext) {
            if (FulfillmentSum.cel_retry_counter_allocation__c >= FulfillmentSum.cel_retry_limit_allocation__c) {
                update new OrderSummary(Id = OrderSummaryId, Status = CEL_OMS_Constants.status_allocationFailed);
                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.ALLOCATION_SHORTAGE_PE_TYPE,
                    OrderSummaryId,
                    OrderSummaryId
                );
                insert processE;
                return;
            }
        }

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        Map<String, String> headers = new Map<String, String>();

        // Click & Collect Or Home-delivery Context variable
        // HomeDelivery OR Click&Clollect ws params
        String dt = orderSum.cel_global_delivery_type__c;

        if (dt == 'MU') {
            if (orderSum.OrderDeliveryGroupSummaries.size() == 1) {
                dt = orderSum.OrderDeliveryGroupSummaries.get(0).OrderDeliveryMethod.cel_delivery_type__c;
            } else {
                // After MVP....
                CEL_OMS_Utils.createProcessException_MM(
                    'HORS-Scope-MVP',
                    'category',
                    'Multi-Delivery Methods',
                    orderSum.Id,
                    orderSum.Id,
                    CEL_OMS_Constants.logger_processException
                );
                return;
            }
        }

        CEL_WS_Parameter__mdt param = dt == DeliveryMethod.HD.name()
            ? wsParameters.get(CEL_OMS_Constants.ALGO_ALLOCATION_HD)
            : (dt == DeliveryMethod.CC.name() ? wsParameters.get(CEL_OMS_Constants.ALGO_ALLOCATION_CC) : null);

        if (param != null && DeliveryMethod.values().contains(DeliveryMethod.valueOf(dt))) {
            // header
            headers.put('AppId', param.CEL_Application_Id__c);
            headers.put('apiKey', param.CEL_Application_Key__c);
            headers.put('Content-Type', param.CEL_Content_Type__c);
            // Request Body
            CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo_ReAllocation.buildAlgoAllocationRequest(orderSum, FulfillmentSum, dt);
            String jsonBody = JSON.serialize(algoAllocRequestWR, true);

            // Call
            HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
                param.CEL_Endpoint__c,
                headers,
                jsonBody,
                (Integer) param.CEL_TimeOut__c,
                param.CEL_is_Save_Log_Mode__c
            );
            if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                //check if split
                CEL_WRP001_AlgoAllocHDResponse responseWrp = CEL_WRP001_AlgoAllocHDResponse.parse(httpResponse.getBody());
                if (
                    responseWrp != null &&
                    responseWrp.root.get(0).shipments.size() > 1 &&
                    orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_SEAMLESS
                ) {
                    update new OrderSummary(Id = orderSum.Id, Status = CEL_OMS_Constants.status_allocationFailed);
                    ProcessException pException = CEL_OMS_Utils.createProcessExceptionFromType(
                        CEL_OMS_Constants.ALLOCATION_SHORTAGE_PE_TYPE,
                        orderSum.Id,
                        orderSum.Id
                    );
                    pException.cel_additional_description__c = 'Re-split after reallocation unauthorized for Seamless Saleschannel';
                    insert pException;
                    return;
                }

                if (dt == DeliveryMethod.HD.name()) {
                    CEL_EM001_Algo_ReAllocation.manageResponseCreateHDFO(orderSum, FulfillmentSum, httpResponse);
                } else if (dt == DeliveryMethod.CC.name()) {
                    CEL_EM001_Algo_ReAllocation.manageResponseCreateCCFO(orderSum, FulfillmentSum, httpResponse);
                }

                //Closing Allocation ProcessExceptions.
                CEL_EM001_Algo_ReAllocation.closeAllocationProcessException(orderSum, FulfillmentSum);

                //update order summary
                Integer nbExistingPe = CEL_DM009_ProcessExcept.countByOrderSummaryIdAndTypes(
                    orderSum.Id,
                    CEL_OMS_Constants.PROCESS_EXCEPTION_ALLOCATION_TYPES
                );
                OrderSummary orderSumToUpdate = new OrderSummary(Id = OrderSummaryId, cel_allocation_done__c = true);
                if (orderSum.status == CEL_OMS_Constants.status_allocationFailed && nbExistingPe == 0)
                    orderSumToUpdate.status = CEL_OMS_Constants.status_validated;
                update orderSumToUpdate;

                //Add payment Allocations
                if (orderSum.cel_is_multi_payment__c == true) {
                    CEL_PaymentAllocationService.createPaymentAllocation(orderSum.Id);
                }
            } else {
                CEL_EM001_Algo_Helper.manageAlgoErrorMessages(OrderSummaryId, httpResponse.getBody(), 'fulfillmentOrder');
                Nebula.Logger.error(
                    'CALLOUT : Allocation Business Exception - Message : ' + httpResponse.getBody(),
                    FulfillmentOrderId == null ? OrderSummaryId : FulfillmentOrderId
                );
            }
        }
    }

    /**
     * @author Ismail MALLEK
     * @date 28/09/2023
     * @description This Methode Allow to call Asyncroniously Algo for allocation and Create Reservation
     * @param
     **/
    @future(callout=true)
    public static void allocAndCreateReservation_Future(String OrderSummaryId) {
        try {
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
            Nebula.Logger.setScenario('Allocation de l\'OS (pour la réservation ) ' + orderSum.OrderNumber);
            // biginning
            Nebula.Logger.info('Allocation Algo ', OrderSummaryId);
            allocAndCreateReservation(OrderSummaryId);
            
        } catch (Exception e) {
            //Create Process Exception
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_LOG_PE_TYPE,
                e.getMessage(),
                e.getStackTraceString(),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
            Nebula.Logger.error('Create reservation Exception - Message' + e.getMessage());
            Nebula.Logger.error('Create reservation Exception - StackTrace : ' + e.getStackTraceString());
        }
        Nebula.Logger.info('Finishing allocation');
        Nebula.Logger.saveLog();
    }

    /**
     * @author Ismail MALLEK
     * @date 28/09/2023
     * @description This Methode Allow to call Asyncroniously Algo for allocation and Create Reservation
     * @param
     **/
    private static void allocAndCreateReservation(String OrderSummaryId) {
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(OrderSummaryId);
        // OrderDeliveryGropuSummary Datas
        List<OrderDeliveryGroupSummary> orderDeliveryGroupSummaries = CEL_DM005_OrderDeliveryGroupSummary.getDeliveryGroupSummariesByOS(orderSum.Id);

        // API Params
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        Map<String, String> headers = new Map<String, String>();

        Set<String> deliveryMethodSet = new Set<String>();
        for (DeliveryMethod method : DeliveryMethod.values()) {
            deliveryMethodSet.add(method.name());
        }

        for (OrderDeliveryGroupSummary odgs : orderDeliveryGroupSummaries) {
            // Click & Collect Or Home-delivery Or TakeAway Context variable
            String dt = odgs.OrderDeliveryMethod.cel_delivery_type__c;
            if (deliveryMethodSet.contains(dt)) {
                // HomeDelivery OR Click&Clollect ws params
                CEL_WS_Parameter__mdt param = dt == DeliveryMethod.HD.name()
                    ? wsParameters.get(CEL_OMS_Constants.ALGO_ALLOCATION_HD)
                    : (dt == DeliveryMethod.CC.name() ? wsParameters.get(CEL_OMS_Constants.ALGO_ALLOCATION_CC) : null);

                // header
                headers.put('AppId', param.CEL_Application_Id__c);
                headers.put('apiKey', param.CEL_Application_Key__c);
                headers.put('Content-Type', param.CEL_Content_Type__c);
                // Request Body
                CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = CEL_EM001_Algo_Reservation.buildAlgoAllocationReservationRequest(orderSum, odgs);
                String jsonBody = JSON.serialize(algoAllocRequestWR, true);

                // Call
                HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
                    param.CEL_Endpoint__c,
                    headers,
                    jsonBody,
                    (Integer) param.CEL_TimeOut__c,
                    param.CEL_is_Save_Log_Mode__c
                );
                if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                    if (dt == DeliveryMethod.HD.name()) {
                        CEL_EM001_Algo_Reservation.manageResponseCreateHDReservation(orderSum, httpResponse, odgs);
                    } else if (dt == DeliveryMethod.CC.name()) {
                        CEL_EM001_Algo_Reservation.manageResponseCreateCCReservation(orderSum, httpResponse, odgs);
                    }
                    if (orderSum.status == CEL_OMS_Constants.status_ReservationFailed) {
                        OrderSummary orderSumToUpdate = new OrderSummary(Id = OrderSummaryId, Status = CEL_OMS_Constants.status_paymentPending);
                        update orderSumToUpdate;
                    }
                    if (orderSum.Status == CEL_OMS_Constants.status_ReservationFailed) {
                        if (orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_ECOMMERCE) {
                            OrderSummary orderSumToUpdate = new OrderSummary(
                                Id = OrderSummaryId,
                                Status = CEL_OMS_Constants.STATUS_FRAUD_CHECK_PENDING
                            );
                            update orderSumToUpdate;
                        } else if (orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_SEAMLESS || orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_CSC) {
                            OrderSummary orderSumToUpdate = new OrderSummary(
                                Id = OrderSummaryId,
                                Status = CEL_OMS_Constants.status_paymentPending
                            );
                            update orderSumToUpdate;
                        }
                    }

                    //Closing Allocation ProcessExceptions.
                    CEL_EM001_Algo_Reservation.closeAllocationReservationProcessException(orderSum);
                } else {
                    CEL_EM001_Algo_Helper.manageAlgoErrorMessages(OrderSummaryId, httpResponse.getBody(), 'reservation');
                    Nebula.Logger.error(
                        'CALLOUT : Allocation Business Exception (RESERVATION) - Message : ' + httpResponse.getBody(),
                        OrderSummaryId
                    );
                    Nebula.Logger.savelog();

                    //CLOSE PBL if needed
                    if (httpResponse.getBody().contains(CEL_OMS_Constants.ALGO_SHORTAGE_ERROR_CODE)) {
                        if (Limits.getLimitQueueableJobs() > Limits.getQueueableJobs()) {
                            ID jobID = System.enqueueJob(new CEL_SRV010_ForcePBLExpiration(OrderSummaryId));
                        } else {
                            Nebula.Logger.error('Apex exception: the limit of Queueable Jobs is reached');
                            Nebula.Logger.info('Finishing');
                            Nebula.Logger.saveLog();
                        }
                    }
                }
            } else {
                // create Reservation without allocation (TakeAway case)
                if (dt == CEL_OMS_Constants.DELIVERY_TA_SMALL) {
                    CEL_EM001_Algo_Reservation.createTAReservation(orderSum, odgs);
                }
            }
        }

        //Create & Export reservations
        if (CEL_EM001_Algo_Reservation.reservationList.size() > 0) {
            List<cel_reservation__c> reservationsListToInsert = new List<cel_reservation__c>();
            for (CEL_Reservation_Wrapper reservationWrapper : CEL_EM001_Algo_Reservation.reservationList) {
                reservationsListToInsert.add(reservationWrapper.reservation);
            }
            if (reservationsListToInsert.size() > 0) {
                insert reservationsListToInsert;

                List<cel_reservation_line_item__c> reservationLinesListToInsert = new List<cel_reservation_line_item__c>();
                for (CEL_Reservation_Wrapper reservationWrapper : CEL_EM001_Algo_Reservation.reservationList) {
                    reservationWrapper.updateReservationAfterInsert();
                    reservationLinesListToInsert.addAll(reservationWrapper.reservationLineItems);
                }
                if (reservationLinesListToInsert.size() > 0) {
                    insert reservationLinesListToInsert;

                    // Export reservations to Talend
                    exportReservations(orderSum.Id);
                }
            }
        }
    }

    public static void exportReservations(String orderSummaryId) {
        Nebula.Logger.info('Export Reservations Talend>Cegid - OS:' + orderSummaryId);
        try {
            if (Limits.getLimitQueueableJobs() > Limits.getQueueableJobs()) {
                ID jobID = System.enqueueJob(new CEL_SRV008_Reservation(orderSummaryId));
            } else {
                Nebula.Logger.error('Apex exception: the limit of Queueable Jobs is reached');
            }
            Nebula.Logger.info('Finishing');
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE,
                e.getMessage(),
                e.getStackTraceString(),
                orderSummaryId,
                orderSummaryId
            );
            insert processE;
            Nebula.Logger.error('Export reservation Exception - Message:  ' + e.getMessage());
        }
        Nebula.Logger.saveLog();
    }
}