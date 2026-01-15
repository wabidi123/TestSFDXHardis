/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 07-11-2025
 * @last modified by  : Quentin Debaudringhien
 **/
public with sharing class CEL_EM001_Algo_Reservation {
    static Map<String, String> mapCountryCodes = CEL_OMS_Utils.getMapCountryCodesTransco3to2();
    static Map<String, String> mapChannelAllocation = CEL_OMS_Utils.getMapChannelAllocation();
    public static List<CEL_Reservation_Wrapper> reservationList = new List<CEL_Reservation_Wrapper>();

    /**
     * @author Ismail MALLEK
     * @date 29/09/2023
     * @description This Methode Allow to build the request body wraper of HD and C&C Algo allocation when there is Reservation
     * @param
     **/
    public static CEL_WRP001_AlgoAllocationRequest buildAlgoAllocationReservationRequest(
        OrderSummary orderSum,
        OrderDeliveryGroupSummary orderDeliveryGroupSummary
    ) {
        CEL_WRP001_AlgoAllocationRequest algoAllocRequestWR = new CEL_WRP001_AlgoAllocationRequest();

        // build caller
        CEL_WRP001_AlgoAllocationRequest.CEL_cls_caller caller = CEL_EM001_Algo_Helper.buildCaller(orderSum, mapChannelAllocation, mapCountryCodes);
        algoAllocRequestWR.caller = caller;

        // build address and delivery modes for Home Delivery
        if (orderDeliveryGroupSummary.OrderDeliveryMethod.cel_delivery_type__c == CEL_OMS_Constants.deliveryHD_small) {
            algoAllocRequestWR.address = CEL_EM001_Algo_Helper.buildAddress(orderDeliveryGroupSummary, mapCountryCodes);
            List<OrderDeliveryGroupSummary> odgsList = new List<OrderDeliveryGroupSummary>{ orderDeliveryGroupSummary };
            algoAllocRequestWR.deliveryModes = CEL_EM001_Algo_Helper.buildDeliveryModes(odgsList);
        }
        //ASSUMING THERE IS ONE ODGS at the moment
        algoAllocRequestWR.preorder = (orderDeliveryGroupSummary.cel_type__c == CEL_OMS_Constants.TYPE_PREORDER) ? true : false;

        // PRODUCTS
        List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products> products = CEL_EM001_Algo_Helper.buildProductsFromOrderItems(
            orderDeliveryGroupSummary.OrderItemSummaries
        );
        algoAllocRequestWR.products = products;
        algoAllocRequestWR.nbrAllocations = 1;

        if (orderDeliveryGroupSummary.OrderDeliveryMethod.cel_delivery_type__c == CEL_OMS_Constants.deliveryCC_small) {
            algoAllocRequestWR.collectPoint = CEL_EM001_Algo_Helper.getCollectPoint(orderDeliveryGroupSummary);
        }

        return algoAllocRequestWR;
    }

    public static void manageResponseCreateHDReservation(OrderSummary orderSum, HttpResponse httpResponse, OrderDeliveryGroupSummary odgs) {
        Map<String, CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations> productsMap = new Map<String, CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations>();

        // Order Summary Id
        String orderSummaryId = orderSum.Id;

        // Parse Response Body
        CEL_WRP001_AlgoAllocHDResponse responseWrp = CEL_WRP001_AlgoAllocHDResponse.parse(httpResponse.getBody());

        // Get All Locations
        List<String> lstShipingPointsHD = new List<String>();
        for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments algoShipment : responseWrp.root.get(0).shipments) {
            for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products algoProduct : algoShipment.products) {
                for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    lstShipingPointsHD.add(algoAlloc.allocationPoint.left(5));
                    productsMap.put(algoProduct.productId + '-' + algoAlloc.allocationPoint.left(5), algoAlloc);
                }
            }
        }
        Map<String, sObject> shipLocationMap = CEL_DM002_Location.getMapByExternalIds(new Set<String>(lstShipingPointsHD));

        //Create Reservations
        Map<String, String> reservLocationMap = new Map<String, String>();

        for (String location : shipLocationMap.keySet()) {
            Cel_Reservation_Wrapper reservationWrp = new Cel_Reservation_Wrapper();
            reservationWrp.setReservation(createReservation(orderSum, odgs, reservationList.size() + 1, shipLocationMap.get(location).Id, CEL_OMS_Constants.TYPE_FO));

            for (Integer i = 0; i < odgs.OrderItemSummaries.size(); i++) {
                OrderItemSummary ois = odgs.OrderItemSummaries[i];
                if (location == productsMap.get(ois.cel_sku_id__c + '-' + location)?.allocationPoint.left(5)) {
                    reservationWrp.addReservationLineItem(
                        createReservationLineItem(
                            ois,
                            reservationWrp.reservation.cel_reservation_number__c,
                            i + 1,
                            productsMap.get(ois.cel_sku_id__c + '-' + location).quantity
                        )
                    );
                }
            }
            reservationList.add(reservationWrp);
        }
    }

    public static void manageResponseCreateCCReservation(OrderSummary orderSum, HttpResponse httpResponse, OrderDeliveryGroupSummary odgs) {
        //list of new reservations
        Map<String, CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations> productsMap = new Map<String, CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations>();

        // Parse Response Body
        CEL_WRP001_AlgoAllocCCResponse responseWrp = CEL_WRP001_AlgoAllocCCResponse.parse(httpResponse.getBody());

        // Order Summary Id
        String orderSummaryId = orderSum.Id;

        Schema.Location locDeliveryPoint = CEL_DM002_Location.getById(odgs.cel_delivery_point__c);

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
        }

        // Get All Locations
        List<String> lstShipingPointsCC = new List<String>();
        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment algoShipment : ccShip.shipments) {
            for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products algoProduct : algoShipment.products) {
                for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    lstShipingPointsCC.add(algoAlloc.allocationPoint.left(5));
                    productsMap.put(algoProduct.productId + '-' + algoAlloc.allocationPoint.left(5), algoAlloc);
                }
            }
        }
        Map<String, sObject> shipLocationMap = CEL_DM002_Location.getMapByExternalIds(new Set<String>(lstShipingPointsCC));

        //Create Reservations

        for (String location : shipLocationMap.keySet()) {
            Cel_Reservation_Wrapper reservationWrp = new Cel_Reservation_Wrapper();
            reservationWrp.setReservation(createReservation(orderSum, odgs, reservationList.size() + 1, shipLocationMap.get(location).Id, CEL_OMS_Constants.TYPE_FO));

            for (Integer i = 0; i < odgs.OrderItemSummaries.size(); i++) {
                OrderItemSummary ois = odgs.OrderItemSummaries[i];
                if (location == productsMap.get(ois.cel_sku_id__c + '-' + location)?.allocationPoint.left(5)) {
                    reservationWrp.addReservationLineItem(
                        createReservationLineItem(
                            ois,
                            reservationWrp.reservation.cel_reservation_number__c,
                            i + 1,
                            productsMap.get(ois.cel_sku_id__c + '-' + location).quantity
                        )
                    );
                }
            }
            reservationList.add(reservationWrp);
        }
    }

    /************************************************************/
    /*******************  TAKE AWAY METHODS   ***************/
    /************************************************************/

    /**
     * @description
     * @author Ismail Mallek | 14-03-2024
     * @param OrderSummary orderSum
     * @param OrderDeliveryGroupSummary odgs
     **/
    public static void createTAReservation(OrderSummary orderSum, OrderDeliveryGroupSummary odgs) {
        Cel_Reservation_Wrapper reservationWrp = new Cel_Reservation_Wrapper();
        reservationWrp.setReservation(createReservation(orderSum, odgs, reservationList.size() + 1, odgs.cel_delivery_point__c, CEL_OMS_Constants.TYPE_TA));

        for (Integer i = 0; i < odgs.OrderItemSummaries.size(); i++) {
            OrderItemSummary ois = odgs.OrderItemSummaries[i];
            reservationWrp.addReservationLineItem(
                createReservationLineItem(ois, reservationWrp.reservation.cel_reservation_number__c, i + 1, Integer.valueOf(ois.quantity))
            );
        }

        reservationList.add(reservationWrp);
    }

    private static cel_reservation_line_item__c createReservationLineItem(
        OrderItemSummary ois,
        String reservationNumber,
        Integer reservationLineItemIndex,
        Integer quantity
    ) {
        //reservation Line Item Number
        String reservLineItemNumber = String.join(
            new List<String>{ reservationNumber, String.valueOf(reservationLineItemIndex).leftPad(2, '0') },
            '_'
        );

        cel_reservation_line_item__c reservLineItem = new cel_reservation_line_item__c(
            cel_reservation_line_number__c = reservLineItemNumber,
            cel_order_product_summary__c = ois.Id,
            cel_unit_price__c = ois.UnitPrice,
            cel_total_adjustment_amount__c = ois.TotalAdjustmentAmount,
            cel_gross_unit_price__c = ois.GrossUnitPrice,
            cel_total_adjustment_amount_with_tax__c = ois.TotalAdjustmentAmtWithTax,
            cel_total_tax_amount__c = ois.TotalTaxAmount,
            cel_total_amount__c = ois.TotalAmtWithTax,
            cel_quantity__c = quantity
        );

        return reservLineItem;
    }

    public static cel_reservation__c createReservation(
        OrderSummary orderSum,
        OrderDeliveryGroupSummary odgs,
        Integer reservationIndex,
        String location,
        String type
    ) {
        String reservationNumber = String.join(
            new List<String>{ 'RES', orderSum.OrderNumber, String.valueOf(reservationIndex).leftPad(2, '0') },
            '_'
        );

        cel_reservation__c reservation = new cel_reservation__c(
            Name = reservationNumber,
            cel_reservation_number__c = reservationNumber,
            cel_reservation_status__c = CEL_OMS_Constants.RESERVATION_CREATED,
            cel_order_summary__c = orderSum.Id,
            cel_reservation_date__c = Datetime.now(),
            cel_location__c = location,
            CurrencyIsoCode = orderSum.CurrencyIsoCode,
            cel_type__c = type
        );
        return reservation;
    }

    public static void closeAllocationReservationProcessException(OrderSummary orderSum) {
        List<ProcessException> listOfProcesses = CEL_DM009_ProcessExcept.getOpenPEByOrderSummaryIdAndTypes(
            orderSum.Id,
            CEL_OMS_Constants.PROCESS_EXCEPTION_ALLOCATION_TYPES
        );
        List<ProcessException> listToUpdate = new List<ProcessException>();
        //Resolve PEs
        for (ProcessException pe : listOfProcesses) {
            pe.Status = 'Resolved';
            listToUpdate.add(pe);
        }
        //Update PEs to resloved.
        update listToUpdate;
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
}