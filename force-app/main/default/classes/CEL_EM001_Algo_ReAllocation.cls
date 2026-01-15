/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 08-07-2025
 * @last modified by  : Quentin Debaudringhien
 **/
public with sharing class CEL_EM001_Algo_ReAllocation {
    static Map<String, String> mapCountryCodes = CEL_OMS_Utils.getMapCountryCodesTransco3to2();
    static Map<String, String> mapChannelAllocation = CEL_OMS_Utils.getMapChannelAllocation();
    static Map<String, String> mapCountryCarrierName = CEL_OMS_Utils.getMapCountryCarrierName();

    // ReAllocation Context
    public static CEL_WRP001_AlgoAllocationRequest buildAlgoAllocationRequest(
        OrderSummary orderSum,
        FulfillmentOrder FulfillmentSum,
        String deliveryType
    ) {
        List<OrderItemSummary> orderItemSum = CEL_EM001_Algo_Helper.getOrderItemSummariesByODGS(orderSum.OrderDeliveryGroupSummaries);

        CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = new CEL_WRP001_AlgoAllocationRequest();

        // Build caller
        CEL_WRP001_AlgoAllocationRequest.CEL_cls_caller caller = CEL_EM001_Algo_Helper.buildCaller(orderSum, mapChannelAllocation, mapCountryCodes);
        algoAllocRequestWR.caller = caller;

        // build address and delivery modes for Home Delivery
        if (deliveryType == CEL_OMS_Constants.deliveryHD_small) {
            algoAllocRequestWR.address = CEL_EM001_Algo_Helper.buildAddress(orderSum.OrderDeliveryGroupSummaries.get(0), mapCountryCodes);
            algoAllocRequestWR.deliveryModes = CEL_EM001_Algo_Helper.buildDeliveryModes(orderSum.OrderDeliveryGroupSummaries);
        }
        //ASSUMING THERE IS ONE ODGS at the moment
        algoAllocRequestWR.preorder = (orderSum.OrderDeliveryGroupSummaries.get(0).cel_type__c == CEL_OMS_Constants.TYPE_PREORDER) ? true : false;

        // Reservations
        List<cel_reservation__c> reservationsList = CEL_EM001_Algo_Helper.getExportedReservationsByOrderSummary(orderSum.Id);
        if (reservationsList.size() > 0) {
            algoAllocRequestWR.algoReservationIds = CEL_EM001_Algo_Helper.buildAlgoReservationIds(reservationsList);
        }

        // build PRODUCTS
        List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products> products = CEL_EM001_Algo_Helper.buildProductsFromFOLI(
            FulfillmentSum.FulfillmentOrderLineItems
        );
        algoAllocRequestWR.products = products;
        algoAllocRequestWR.nbrAllocations = 1;

        Boolean isManualReallocContext = (FulfillmentSum != null) ? FulfillmentSum.cel_elligible_for_realloc__c : false;
        algoAllocRequestWR.excludedStockLocations = new List<String>();
        List<cel_transfer_fulfillment_order__c> TFO = FulfillmentSum.Transfers_Fulfillment_Orders__r;
        String LocExternalref = (TFO != null && !TFO.isEmpty())
            ? TFO.get(0).cel_fulfilled_from_location__r.ExternalReference.left(5)
            : FulfillmentSum.FulfilledFromLocation.ExternalReference.left(5);

        if (String.isNotEmpty(FulfillmentSum.cel_excluded_stock_location_list__c)) {
            for (String locationPoint : FulfillmentSum.cel_excluded_stock_location_list__c.split('-')) {
                algoAllocRequestWR.excludedStockLocations.add(locationPoint.left(5));
            }
            if (!isManualReallocContext)
                algoAllocRequestWR.excludedStockLocations.add(LocExternalref);
        } else {
            if (!isManualReallocContext) {
                algoAllocRequestWR.excludedStockLocations.add(LocExternalref);
            }
            if (orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_SEAMLESS) {
                algoAllocRequestWR.excludedStockLocations.add(orderSum.cel_purchase_store__c);
            }
        }

        if (deliveryType == CEL_OMS_Constants.deliveryCC_small) {
            if (orderSum.OrderDeliveryGroupSummaries.size() == 1) {
                algoAllocRequestWR.collectPoint = CEL_EM001_Algo_Helper.getCollectPoint(orderSum.OrderDeliveryGroupSummaries.get(0));
            }
        }
        return algoAllocRequestWR;
    }

    public static void manageResponseCreateHDFO(OrderSummary orderSum, FulfillmentOrder FulfillmentSum, HttpResponse httpResponse) {
        // Parse Response Body
        CEL_WRP001_AlgoAllocHDResponse responseWrp = CEL_WRP001_AlgoAllocHDResponse.parse(httpResponse.getBody());

        // Get All Locations
        List<String> lstShipingPointsHD = new List<String>();
        for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments algoShipment : responseWrp.root.get(0).shipments) {
            lstShipingPointsHD.add(algoShipment.shippingPoint);
            for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products algoProduct : algoShipment.products) {
                for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    lstShipingPointsHD.add(algoAlloc.allocationPoint.left(5));
                }
            }
        }
        Map<String, sObject> shipLocationMap = CEL_DM002_Location.getMapByExternalIds(new Set<String>(lstShipingPointsHD));

        // Data Structure - index of shipment - Allocation point - List Transfer
        Map<Integer, Map<String, cel_transfer_fulfillment_order__c>> transferDataStruct = new Map<Integer, Map<String, cel_transfer_fulfillment_order__c>>();
        // Create Classic FulfillmentOrder
        List<String> fulfillmentOrderIds = createClassicFO_HD(orderSum, responseWrp, shipLocationMap);
        //Reallocation Process

        if (orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_ECOMMERCE) {
            createSplitShipmentProcessException(orderSum, fulfillmentOrderIds);
        }
        manageReAllocation(fulfillmentOrderIds, FulfillmentSum);

        // Transfer Management
        Boolean hasTransfer = CEL_EM001_Algo_Helper.hasTransfer(responseWrp);
        if (hasTransfer) {
            // createTransferFO_HD
            List<cel_transfer_fulfillment_order__c> lstTransfers = CEL_EM001_Algo_Helper.createTransferFO_HD(
                fulfillmentOrderIds,
                orderSum,
                responseWrp,
                shipLocationMap,
                transferDataStruct
            );
            // createTransferFO_LineItems_HD
            List<cel_transfer_fulfillment_order_line_item__c> lstTransferLineItems = CEL_EM001_Algo_Helper.createTransferFO_LineItems_HD(
                fulfillmentOrderIds,
                orderSum,
                responseWrp,
                shipLocationMap,
                transferDataStruct
            );
        }
    }

    public static List<String> createClassicFO_HD(
        OrderSummary orderSum,
        CEL_WRP001_AlgoAllocHDResponse responseWrp,
        Map<String, sObject> shipLocationMap
    ) {
        String orderSummaryId = orderSum.Id;
        String fulfillmentType = CEL_OMS_Constants.fulfillmentType_classic;
        Set<Id> odgsIds = new Set<Id>();
        Set<Id> listPreOrder = new Set<Id>();

        ConnectApi.FulfillmentOrderInputRepresentation fulfillmentOrderInput = new ConnectApi.FulfillmentOrderInputRepresentation();
        fulfillmentOrderInput.orderSummaryId = orderSummaryId;

        for (OrderDeliveryGroupSummary orderDeliveryGroupSummary : orderSum.OrderDeliveryGroupSummaries) {
            odgsIds.add(orderDeliveryGroupSummary.Id);
        }
        List<OrderItemSummary> orderItemSum = CEL_DM012_OrderItemSummary.getByOrderDeliveryGroupSummaryIds(odgsIds);

        for (OrderDeliveryGroupSummary orderDeliveryGroupSummary : orderSum.OrderDeliveryGroupSummaries) {
            fulfillmentOrderInput.orderDeliveryGroupSummaryId = orderDeliveryGroupSummary.Id;

            //Map OrderItemSummaryBySku
            Map<String, OrderItemSummary> OrderItemSummaryBySku = new Map<String, OrderItemSummary>();
            for (OrderItemSummary orderItemSummary : orderItemSum) {
                if (
                    orderItemSummary.Product2.Family != CEL_OMS_Constants.productFamily_delivery &&
                    orderItemSummary.OrderDeliveryGroupSummaryId == orderDeliveryGroupSummary.Id
                ) {
                    OrderItemSummaryBySku.put(orderItemSummary.Product2.cel_id_sku__c, orderItemSummary);
                    listPreOrder.add(orderItemSummary.cel_pre_order_campaign__c);
                }
            }

            //NOMINAL USE CASE
            String orderType = (orderDeliveryGroupSummary.cel_type__c == CEL_OMS_Constants.TYPE_PREORDER) ? 'preorder' : 'classic';
            fulfillmentOrderInput.fulfillmentGroups = CEL_EM001_Algo_Helper.buildFulfillmentGroups(
                fulfillmentType, // "classic"
                responseWrp.root.get(0).shipments,
                OrderItemSummaryBySku,
                shipLocationMap,
                CEL_OMS_Constants.deliveryHD_small,
                orderType
            );
        } // Fin order delivery methode

        //GET PreOrder information
        Map<Id, cel_pre_order_campaign__c> mapPreOrder = new Map<Id, cel_pre_order_campaign__c>(
            [SELECT Id, cel_sales_channel__c, cel_product__c, cel_delivery_date__c FROM cel_pre_order_campaign__c WHERE Id IN :listPreOrder]
        );
        // CREATE FO FLOW CORE
        List<String> fulfillmentOrderIds = CreateFoMethod(fulfillmentOrderInput);

        //GET FULL FO
        List<FulfillmentOrder> listFOCreated = new List<FulfillmentOrder>();
        Set<Id> setFO = new Set<Id>();
        for (String idStr : fulfillmentOrderIds) {
            setFO.add(Id.valueOf(idStr));
        }
        listFOCreated = CEL_DM003_FulfillmentOrder.getByIds(setFO);

        map<Id, FulfillmentOrder> mapFoToUpdate = new Map<Id, FulfillmentOrder>();
        List<FulfillmentOrder> listFoToUpdate = new List<FulfillmentOrder>();
        //UPDATE FulfillmentOrder date fields
        if (fulfillmentOrderIds.size() == responseWrp.root.get(0).shipments.size()) {
            for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments algoShipment : responseWrp.root.get(0).shipments) {
                FulfillmentOrder fo = new FulfillmentOrder();
                fo.Id = fulfillmentOrderIds.get(responseWrp.root.get(0).shipments.indexOf(algoShipment));
                fo.cel_carrier_name__c = algoShipment.transporterCode;
                fo.cel_expected_delivery_date__c = Date.valueOf(algoShipment.expectedDeliveryDate);
                fo.cel_expected_preparation_date__c = Date.valueOf(algoShipment.expectedPreparationDate);
                fo.cel_stock_pool_stock_snapshot__c = responseWrp.root.get(0).stockPoolStockSnapshot;
                mapFoToUpdate.put(fo.Id, fo);
            }
        }
        for (FulfillmentOrder foLoop : listFOCreated) {
            if (foLoop.FulfillmentOrderLineItems.get(0)?.OrderItemSummary?.cel_pre_order_campaign__c != null) {
                FulfillmentOrder fo = new FulfillmentOrder();
                fo.Id = foLoop.Id;
                //ONLY 1 TRANSPORTER PER REGION
                fo.cel_carrier_name__c = responseWrp.root.get(0).shipments.get(0).transporterCode;
                //always 1 product in case of pre order
                fo.cel_pre_order_expected_release_date__c = (mapPreOrder.get(
                            foLoop.FulfillmentOrderLineItems.get(0)?.OrderItemSummary.cel_pre_order_campaign__c
                        )
                        ?.cel_delivery_date__c != null)
                    ? mapPreOrder.get(foLoop.FulfillmentOrderLineItems.get(0).OrderItemSummary.cel_pre_order_campaign__c).cel_delivery_date__c
                    : null;
                fo.cel_pre_order_fulfillment__c = true;
                fo.cel_expected_delivery_date__c = null;
                fo.cel_expected_preparation_date__c = null;
                fo.cel_stock_pool_stock_snapshot__c = responseWrp.root.get(0).stockPoolStockSnapshot;
                mapFoToUpdate.put(foLoop.Id, fo);
            }
        }

        listFoToUpdate = mapFoToUpdate.values();

        update listFoToUpdate;
        return fulfillmentOrderIds;
    }

    /**************************************************************/
    /*******************  Click & Collect METHODS   ***************/
    /**************************************************************/

    /**
     * @author Babacar
     * @date 23/06/2022
     * @description This Methode Allow to parse the response of C&C Algo allocation and Create Fulfillment Order
     * @param
     **/
    public static void manageResponseCreateCCFO(OrderSummary orderSum, FulfillmentOrder FulfillmentSum, HttpResponse httpResponse) {
        // Parse Response Body
        CEL_WRP001_AlgoAllocCCResponse responseWrp = CEL_WRP001_AlgoAllocCCResponse.parse(httpResponse.getBody());

        // Order Summary Id
        String orderSummaryId = orderSum.Id;
        OrderDeliveryGroupSummary ODGS = CEL_DM005_OrderDeliveryGroupSummary.getDeliveryGroupSummaryByOS(orderSummaryId);
        Schema.Location locDeliveryPoint = CEL_DM002_Location.getById(ODGS.cel_delivery_point__c);

        // Get Shipment By CollectPoint (DeliveryPoint)
        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 ccShip = getByCollectPoint(responseWrp, locDeliveryPoint.cel_store_external_reference__c);
        if (ccShip == null) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.ALLOCATION_COLLECT_POINT_NOT_FOUND_PE_TYPE,
                String.valueOf(responseWrp),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
            return;
        }

        // Get All Locations
        List<String> lstShipingPointsCC = new List<String>();
        lstShipingPointsCC.add(ccShip.collectPoint);
        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment algoShipment : ccShip.shipments) {
            for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products algoProduct : algoShipment.products) {
                for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    lstShipingPointsCC.add(algoAlloc.allocationPoint.left(5));
                }
            }
        }
        Map<String, sObject> shipLocationMap = CEL_DM002_Location.getMapByExternalIds(new Set<String>(lstShipingPointsCC));
        // Data Structure - index of shipment - Allocation point - List Transfer
        Map<Integer, Map<String, cel_transfer_fulfillment_order__c>> transferDataStruct = new Map<Integer, Map<String, cel_transfer_fulfillment_order__c>>();

        // Create Classic FulfillmentOrder
        List<String> fulfillmentOrderIds = createClassicFO_CC(orderSum, responseWrp, ccShip, shipLocationMap);

        //CELOMS-447 : Raise a PE for all Click and Collect orders that have multi fulfillments
        Integer nbExistingPe = CEL_DM009_ProcessExcept.countByOrderSummaryIdAndTypes(
            orderSum.Id,
            new List<String>{ CEL_OMS_Constants.MULTI_SHIPMENT_CC_PE_TYPE }
        );
        if (fulfillmentOrderIds.size() > 1 && nbExistingPe == 0) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.MULTI_SHIPMENT_CC_PE_TYPE,
                orderSum.Id,
                orderSum.Id
            );
            insert processE;
        }
        //Reallocation Process

        if (orderSum.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_ECOMMERCE) {
            createSplitShipmentProcessException(orderSum, fulfillmentOrderIds);
        }
        manageReAllocation(fulfillmentOrderIds, FulfillmentSum);

        // Transfer Management
        Boolean hasTransfer = CEL_EM001_Algo_Helper.hasTransfer(responseWrp, ccShip);
        if (hasTransfer) {
            // createTransferFO_CC
            List<cel_transfer_fulfillment_order__c> lstTransfers = CEL_EM001_Algo_Helper.createTransferFO_CC(
                fulfillmentOrderIds,
                orderSum,
                responseWrp,
                ccShip,
                shipLocationMap,
                transferDataStruct
            );
            // createTransferFO_LineItems_CC
            List<cel_transfer_fulfillment_order_line_item__c> lstTransferLineItems = CEL_EM001_Algo_Helper.createTransferFO_LineItems_CC(
                fulfillmentOrderIds,
                orderSum,
                responseWrp,
                ccShip,
                shipLocationMap,
                transferDataStruct
            );
        }
    }

    public static List<String> createClassicFO_CC(
        OrderSummary orderSum,
        CEL_WRP001_AlgoAllocCCResponse responseWrp,
        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 ccShip,
        Map<String, sObject> shipLocationMap
    ) {
        String orderSummaryId = orderSum.Id;
        String fulfillmentType = CEL_OMS_Constants.fulfillmentType_classic;
        Set<Id> odgsIds = new Set<Id>();
        Set<Id> listPreOrder = new Set<Id>();

        ConnectApi.FulfillmentOrderInputRepresentation fulfillmentOrderInput = new ConnectApi.FulfillmentOrderInputRepresentation();
        fulfillmentOrderInput.orderSummaryId = orderSummaryId;

        for (OrderDeliveryGroupSummary orderDeliveryGroupSummary : orderSum.OrderDeliveryGroupSummaries) {
            odgsIds.add(orderDeliveryGroupSummary.Id);
        }
        List<OrderItemSummary> orderItemSum = CEL_DM012_OrderItemSummary.getByOrderDeliveryGroupSummaryIds(odgsIds);

        for (OrderDeliveryGroupSummary orderDeliveryGroupSummary : orderSum.OrderDeliveryGroupSummaries) {
            fulfillmentOrderInput.orderDeliveryGroupSummaryId = orderDeliveryGroupSummary.Id;

            //Fulfillment Groups
            // List<ConnectApi.FulfillmentGroupInputRepresentation> fulfillmentGroups = new List<ConnectApi.FulfillmentGroupInputRepresentation>();

            //Map OrderItemSummaryBySku
            Map<String, OrderItemSummary> OrderItemSummaryBySku = new Map<String, OrderItemSummary>();
            for (OrderItemSummary orderItemSummary : orderItemSum) {
                if (
                    orderItemSummary.Product2.Family != CEL_OMS_Constants.productFamily_delivery &&
                    orderItemSummary.OrderDeliveryGroupSummaryId == orderDeliveryGroupSummary.Id
                ) {
                    OrderItemSummaryBySku.put(orderItemSummary.Product2.cel_id_sku__c, orderItemSummary);
                    listPreOrder.add(orderItemSummary.cel_pre_order_campaign__c);
                }
            }

            // Location Point
            String shipmentFromLocationId;
            try {
                shipmentFromLocationId = shipLocationMap.get(ccShip.collectPoint).Id;
            } catch (Exception e) {
                if (shipmentFromLocationId == null)
                    throw new CEL_CustomException('No Location found with the following shipping point ' + ccShip.collectPoint);
            }

            //NOMINAL USE CASE
            String orderType = (orderDeliveryGroupSummary.cel_type__c == CEL_OMS_Constants.TYPE_PREORDER) ? 'preorder' : 'classic';
            fulfillmentOrderInput.fulfillmentGroups = CEL_EM001_Algo_Helper.buildFulfillmentGroups(
                fulfillmentType, // "classic"
                ccShip.shipments,
                OrderItemSummaryBySku,
                shipLocationMap,
                CEL_OMS_Constants.deliveryCC_small,
                orderType
            );
        } // Fin order delivery methode

        //GET PreOrder information
        Map<Id, cel_pre_order_campaign__c> mapPreOrder = new Map<Id, cel_pre_order_campaign__c>(
            [SELECT Id, cel_sales_channel__c, cel_product__c, cel_delivery_date__c FROM cel_pre_order_campaign__c WHERE Id IN :listPreOrder]
        );
        // CREATE FO FLOW CORE
        List<String> fulfillmentOrderIds = CreateFoMethod(fulfillmentOrderInput);

        //GET FULL FO
        List<FulfillmentOrder> listFOCreated = new List<FulfillmentOrder>();
        Set<Id> setFO = new Set<Id>();
        for (String idStr : fulfillmentOrderIds) {
            setFO.add(Id.valueOf(idStr));
        }
        listFOCreated = CEL_DM003_FulfillmentOrder.getByIds(setFO);

        map<Id, FulfillmentOrder> mapFoToUpdate = new Map<Id, FulfillmentOrder>();
        List<FulfillmentOrder> listFoToUpdate = new List<FulfillmentOrder>();
        //UPDATE FulfillmentOrder date fields
        if (fulfillmentOrderIds.size() == ccShip.shipments.size()) {
            for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment algoShipment : ccShip.shipments) {
                FulfillmentOrder fo = new FulfillmentOrder();
                fo.Id = fulfillmentOrderIds.get(ccShip.shipments.indexOf(algoShipment));
                fo.cel_expected_delivery_date__c = Date.valueOf(algoShipment.expectedDeliveryDate);
                fo.cel_expected_preparation_date__c = Date.valueOf(algoShipment.expectedPreparationDate);
                fo.cel_stock_pool_stock_snapshot__c = responseWrp.root.get(0).stockPoolStockSnapshot;
                fo.cel_carrier_name__c = mapCountryCarrierName.get(orderSum.cel_country_code__c);
                mapFoToUpdate.put(fo.Id, fo);
            }
        }
        for (FulfillmentOrder foLoop : listFOCreated) {
            if (foLoop.FulfillmentOrderLineItems.get(0)?.OrderItemSummary?.cel_pre_order_campaign__c != null) {
                FulfillmentOrder fo = new FulfillmentOrder();
                fo.Id = foLoop.Id;
                //always 1 product in case of pre order
                fo.cel_pre_order_expected_release_date__c = (mapPreOrder.get(
                            foLoop.FulfillmentOrderLineItems.get(0)?.OrderItemSummary.cel_pre_order_campaign__c
                        )
                        ?.cel_delivery_date__c != null)
                    ? mapPreOrder.get(foLoop.FulfillmentOrderLineItems.get(0).OrderItemSummary.cel_pre_order_campaign__c).cel_delivery_date__c
                    : null;
                fo.cel_pre_order_fulfillment__c = true;
                fo.cel_expected_delivery_date__c = null;
                fo.cel_expected_preparation_date__c = null;
                fo.cel_stock_pool_stock_snapshot__c = null;
                mapFoToUpdate.put(foLoop.Id, fo);
            }
        }

        listFoToUpdate = mapFoToUpdate.values();

        update listFoToUpdate;
        return fulfillmentOrderIds;
    }

    public static void manageReAllocation(List<String> fulfillmentOrderIds, FulfillmentOrder FulfillmentSum) {
        // Sequence Management
        AggregateResult seqList = CEL_DM003_FulfillmentOrder.getSequence(FulfillmentSum.OrderSummaryId);
        // does the last FO was with transfer?
        List<cel_transfer_fulfillment_order__c> TFO = FulfillmentSum.Transfers_Fulfillment_Orders__r;

        Integer maxSequence = Integer.valueOf(seqList.get('max'));
        if (maxSequence == null) maxSequence = 1;

        List<FulfillmentOrder> listFO_ToUpdate = new List<FulfillmentOrder>();
        for (Integer i = 0; i < fulfillmentOrderIds.size(); i++) {
            String newFOId = fulfillmentOrderIds[i];
            FulfillmentOrder fo = new FulfillmentOrder();
            fo.Id = newFOId;
            fo.cel_previous_fulfillment__c = FulfillmentSum.Id;
            fo.cel_retry_counter_allocation__c = FulfillmentSum.cel_retry_counter_allocation__c == null
                ? (1)
                : (FulfillmentSum.cel_retry_counter_allocation__c + 1);
            fo.cel_retry_limit_allocation__c = FulfillmentSum.cel_retry_limit_allocation__c == null
                ? (CEL_OMS_Utils.getMaxRetryAllocation())
                : (FulfillmentSum.cel_retry_limit_allocation__c);

            List<String> locationToExclude = new List<String>();
            if (!String.isEmpty(FulfillmentSum.cel_excluded_stock_location_list__c)) {
                locationToExclude.add(FulfillmentSum.cel_excluded_stock_location_list__c);
            } else if (FulfillmentSum.OrderSummary.cel_sales_channel__c == CEL_OMS_Constants.SALES_CHANNEL_SEAMLESS) {
                locationToExclude.add(FulfillmentSum.OrderSummary.cel_purchase_store__c);
            }
            if (TFO.isEmpty()) {
                locationToExclude.add(FulfillmentSum.FulfilledFromLocation.ExternalReference);
            } else {
                locationToExclude.add(TFO.get(0).cel_fulfilled_from_location__r.ExternalReference);
            }
            fo.cel_excluded_stock_location_list__c = String.join(locationToExclude, '-');

            // CEL0MS-124 : Manage reAllocation fulfillment Ids
            if (i == 0) {
                fo.cel_fulfillment_sequence__c = FulfillmentSum.cel_fulfillment_sequence__c;
                fo.cel_fulfillment_order_external_id__c = FulfillmentSum.cel_fulfillment_order_external_id__c.substringBefore('_');
                fo.cel_fo_original_ref__c = FulfillmentSum.cel_fo_original_ref__c;
            } else {
                maxSequence++;
                fo.cel_fulfillment_sequence__c = maxSequence;
                fo.cel_fulfillment_order_external_id__c =
                    FulfillmentSum.cel_fulfillment_order_external_id__c.substringBefore('_').split('-').get(0) +
                    '-' +
                    String.valueOf(maxSequence).leftPad(2, '0');
                fo.cel_fo_original_ref__c = FulfillmentSum.cel_fo_original_ref__c;
            }
            listFO_ToUpdate.add(fo);
        }
        if (listFO_ToUpdate != null && listFO_ToUpdate.size() > 0) {
            update listFO_ToUpdate;
        }
    }

    public static void createSplitShipmentProcessException(OrderSummary orderSum, List<String> fulfillmentOrderIds) {
        Integer nbExistingPes = CEL_DM009_ProcessExcept.countByOrderSummaryIdAndTypes(
            orderSum.Id,
            new List<String>{ CEL_OMS_Constants.SPLIT_SHIPMENT_REALLOCATION_PE_TYPE }
        );
        if (fulfillmentOrderIds.size() > 1 && nbExistingPes == 0) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.SPLIT_SHIPMENT_REALLOCATION_PE_TYPE,
                orderSum.Id,
                orderSum.Id
            );
            insert processE;
        }
    }

    private static CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 getByCollectPoint(
        CEL_WRP001_AlgoAllocCCResponse responseWrp,
        String collectPoint
    ) {
        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 ccShip : responseWrp.root) {
            if (ccShip.collectPoint == collectPoint) {
                return ccShip;
            }
        }
        return null;
    }

    private static List<String> CreateFoMethod(ConnectApi.FulfillmentOrderInputRepresentation fulfillmentOrderInput) {
        List<String> fulfillmentOrderIds = new List<String>();
        if (!Test.isRunningTest()) {
            ConnectApi.FulfillmentOrderOutputRepresentation result = ConnectAPI.FulfillmentOrder.createFulfillmentOrders(fulfillmentOrderInput);
            fulfillmentOrderIds = result.fulfillmentOrderIds;
        } else {
            List<FulfillmentOrder> foTemp = [SELECT Id FROM FulfillmentOrder LIMIT 2];
            List<String> foIdTab = new List<String>();
            for (FulfillmentOrder foBoucle : foTemp) {
                foIdTab.add(foBoucle.Id);
            }
            fulfillmentOrderIds = foIdTab;
        }
        return fulfillmentOrderIds;
    }

    public static void closeAllocationProcessException(OrderSummary orderSum, FulfillmentOrder fulfillmentSum) {
        List<ProcessException> listOfProcesses = CEL_DM009_ProcessExcept.getByFulfillmentIdAndOrderSummaryId(orderSum, fulfillmentSum);
        List<ProcessException> listToUpdate = new List<ProcessException>();
        //Resolve PEs
        for (ProcessException pe : listOfProcesses) {
            pe.Status = 'Resolved';
            listToUpdate.add(pe);
        }
        //Update PEs to resloved.
        update listToUpdate;
    }
}