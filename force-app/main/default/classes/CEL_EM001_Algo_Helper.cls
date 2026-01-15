/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 07-11-2025
 * @last modified by  : Quentin Debaudringhien
 **/
public class CEL_EM001_Algo_Helper {
    /* Method create transfer for HD */

    public static List<cel_transfer_fulfillment_order__c> createTransferFO_HD(
        List<String> fulfillmentOrderIds,
        OrderSummary orderSum,
        CEL_WRP001_AlgoAllocHDResponse responseWrp,
        Map<String, sObject> shipLocationMap,
        Map<Integer, Map<String, cel_transfer_fulfillment_order__c>> transferDataStruct
    ) {
        // FulfillmentOrder Map
        Map<Id, FulfillmentOrder> mapFO = new Map<Id, FulfillmentOrder>();
        Set<Id> setIds = new Set<Id>();
        for (String idFO : fulfillmentOrderIds) {
            setIds.add(idFO);
        }
        for (FulfillmentOrder fo : CEL_DM003_FulfillmentOrder.getByIds(setIds)) {
            mapFO.put(fo.Id, fo);
        }

        // Get Order DeliveryGroup Summarry
        OrderDeliveryGroupSummary orderDeliveryGroupSummary;
        for (OrderDeliveryGroupSummary odgs : orderSum.OrderDeliveryGroupSummaries) {
            orderDeliveryGroupSummary = odgs;
        }

        // Lop on response body
        for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments algoShipment : responseWrp.root.get(0).shipments) {
            Integer indexOfShipment = responseWrp.root.get(0).shipments.indexOf(algoShipment);
            for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products algoProduct : algoShipment.products) {
                Integer indexOfProduct = algoShipment.products.indexOf(algoProduct);
                for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    Integer indexOfAlloc = algoProduct.allocations.indexOf(algoAlloc);
                    if (algoAlloc.transfer == true && algoAlloc.rank == 1) {
                        // TRANSFER Fulfillments Locations
                        String transferShipmentFromLocationId;
                        String transferShipmentToLocationId;
                        try {
                            transferShipmentFromLocationId = shipLocationMap.get(algoAlloc.allocationPoint.left(5)).Id;
                            transferShipmentToLocationId = shipLocationMap.get(algoShipment.shippingPoint).Id;
                        } catch (Exception e) {
                            if (transferShipmentFromLocationId == null)
                                throw new CEL_CustomException(
                                    'No Location found with the following shipping point : ' + algoAlloc.allocationPoint.left(5)
                                );
                            if (transferShipmentToLocationId == null)
                                throw new CEL_CustomException('No Location found with the following shipping point : ' + algoShipment.shippingPoint);
                        }

                        // TFO
                        cel_transfer_fulfillment_order__c transferFO;
                        transferFO = new cel_transfer_fulfillment_order__c();
                        transferFO.cel_fulfilled_from_location__c = transferShipmentFromLocationId;
                        transferFO.cel_fulfilled_to_location__c = transferShipmentToLocationId;
                        //TO-DO : transferFO.cel_client_promise__c   = ;
                        transferFO.cel_delivery_method__c = orderDeliveryGroupSummary.OrderDeliveryMethodId;
                        //TO-DO : transferFO.cel_expected_delivery_date__c   = ;
                        //TO-DO : transferFO.cel_expected_preparation_date__c   = ;
                        transferFO.cel_order_summary__c = orderSum.Id;
                        transferFO.cel_original_order__c = orderSum.OriginalOrderId;
                        transferFO.cel_parent_fulfillment__c = (orderDeliveryGroupSummary.cel_type__c == CEL_OMS_Constants.TYPE_PREORDER)
                            ? fulfillmentOrderIds.get(indexOfProduct)
                            : fulfillmentOrderIds.get(indexOfShipment);
                        //TO-DO : transferFO.cel_reason_code__c  = ;
                        transferFO.cel_status__c = CEL_OMS_Constants.status_created;
                        transferFO.CurrencyIsoCode = orderSum.CurrencyIsoCode;

                        // Add Element to list
                        if (orderDeliveryGroupSummary.cel_type__c == CEL_OMS_Constants.TYPE_PREORDER) {
                            if (transferDataStruct.containsKey(indexOfProduct)) {
                                if (transferDataStruct.get(indexOfProduct).containsKey(algoAlloc.allocationPoint)) {
                                    // Transfer already Added in List
                                } else {
                                    transferDataStruct.get(indexOfProduct).put(algoAlloc.allocationPoint, transferFO);
                                }
                            } else {
                                transferDataStruct.put(
                                    indexOfProduct,
                                    new Map<String, cel_transfer_fulfillment_order__c>{ algoAlloc.allocationPoint => transferFO }
                                );
                            }
                        } else {
                            if (transferDataStruct.containsKey(indexOfShipment)) {
                                if (transferDataStruct.get(indexOfShipment).containsKey(algoAlloc.allocationPoint)) {
                                    // Transfer already Added in List
                                } else {
                                    transferDataStruct.get(indexOfShipment).put(algoAlloc.allocationPoint, transferFO);
                                }
                            } else {
                                transferDataStruct.put(
                                    indexOfShipment,
                                    new Map<String, cel_transfer_fulfillment_order__c>{ algoAlloc.allocationPoint => transferFO }
                                );
                            }
                        }
                    } // fin if transfer true
                } // fin allocation
            } // Fin produit
        } // fin shipment

        // List of Transfer to create
        List<cel_transfer_fulfillment_order__c> lstTransfers = new List<cel_transfer_fulfillment_order__c>();
        for (Map<String, cel_transfer_fulfillment_order__c> mapSub : transferDataStruct.values()) {
            if (mapSub.values() != null && mapSub.values().size() > 0) {
                lstTransfers.addAll(mapSub.values());
            }
        }

        // Sequence Management
        Integer sequence = 1;
        for (cel_transfer_fulfillment_order__c t : lstTransfers) {
            t.cel_transfer_sequence__c = sequence;
            t.cel_transfer_fulfillment_external_id__c =
                mapFO.get(t.cel_parent_fulfillment__c).cel_fulfillment_order_external_id__c +
                '_' +
                String.valueOf(sequence);
            t.cel_tfo_original_ref__c = t.cel_transfer_fulfillment_external_id__c;
        }

        // Insert
        insert lstTransfers;
        return lstTransfers;
    }

    public static List<cel_transfer_fulfillment_order_line_item__c> createTransferFO_LineItems_HD(
        List<String> fulfillmentOrderIds,
        OrderSummary orderSum,
        CEL_WRP001_AlgoAllocHDResponse responseWrp,
        Map<String, sObject> shipLocationMap,
        Map<Integer, Map<String, cel_transfer_fulfillment_order__c>> transferDataStruct
    ) {
        // Get Order DeliveryGroup Summarry
        OrderDeliveryGroupSummary orderDeliveryGroupSummary;
        for (OrderDeliveryGroupSummary odgs : orderSum.OrderDeliveryGroupSummaries) {
            orderDeliveryGroupSummary = odgs;
        }

        //Map OrderItemSummaryBySku
        Map<String, OrderItemSummary> OrderItemSummaryBySku = new Map<String, OrderItemSummary>();
        for (OrderItemSummary orderItemSummary : orderSum.OrderItemSummaries) {
            if (
                orderItemSummary.Product2.Family != CEL_OMS_Constants.productFamily_delivery &&
                orderItemSummary.OrderDeliveryGroupSummaryId == orderDeliveryGroupSummary.Id
            ) {
                OrderItemSummaryBySku.put(orderItemSummary.Product2.cel_id_sku__c, orderItemSummary);
            }
        }

        // List of Transfer Line Item to create
        List<cel_transfer_fulfillment_order_line_item__c> lstTransferLineItems = new List<cel_transfer_fulfillment_order_line_item__c>();

        // Lop on response body
        for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments algoShipment : responseWrp.root.get(0).shipments) {
            Integer indexOfShipment = responseWrp.root.get(0).shipments.indexOf(algoShipment);
            for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products algoProduct : algoShipment.products) {
                Integer indexOfProduct = algoShipment.products.indexOf(algoProduct);
                for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    Integer indexOfAlloc = algoProduct.allocations.indexOf(algoAlloc);
                    if (algoAlloc.transfer == true && algoAlloc.rank == 1) {
                        cel_transfer_fulfillment_order_line_item__c transferFO_LineItem = new cel_transfer_fulfillment_order_line_item__c();
                        transferFO_LineItem.cel_original_quantity__c = OrderItemSummaryBySku.get(algoProduct.productId).quantity;
                        transferFO_LineItem.cel_quantity__c = algoAlloc.quantity;
                        transferFO_LineItem.cel_product2_Id__c = OrderItemSummaryBySku.get(algoProduct.productId).Product2Id;
                        transferFO_LineItem.cel_transfer_fulfillment_order__c = (orderDeliveryGroupSummary.cel_type__c ==
                            CEL_OMS_Constants.TYPE_PREORDER)
                            ? transferDataStruct.get(indexOfProduct).get(algoAlloc.allocationPoint).Id
                            : transferDataStruct.get(indexOfShipment).get(algoAlloc.allocationPoint).Id;

                        // Add Element to list
                        lstTransferLineItems.add(transferFO_LineItem);
                    } // fin if transfer true
                } // fin allocation
            } // Fin produit
        } // fin shipment

        // Insert
        insert lstTransferLineItems;
        return lstTransferLineItems;
    }

    public static Boolean hasTransfer(CEL_WRP001_AlgoAllocHDResponse responseWrp) {
        for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments algoShipment : responseWrp.root.get(0).shipments) {
            for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products algoProduct : algoShipment.products) {
                for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    if (algoAlloc.transfer == true && algoAlloc.rank == 1) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    /********************************* */
    /* Method create transfer for C&C  */
    /******************************** */

    public static List<cel_transfer_fulfillment_order__c> createTransferFO_CC(
        List<String> fulfillmentOrderIds,
        OrderSummary orderSum,
        CEL_WRP001_AlgoAllocCCResponse responseWrp,
        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 ccShip,
        Map<String, sObject> shipLocationMap,
        Map<Integer, Map<String, cel_transfer_fulfillment_order__c>> transferDataStruct
    ) {
        // FulfillmentOrder Map
        Map<Id, FulfillmentOrder> mapFO = new Map<Id, FulfillmentOrder>();
        Set<Id> setIds = new Set<Id>();
        for (String idFO : fulfillmentOrderIds) {
            setIds.add(idFO);
        }
        for (FulfillmentOrder fo : CEL_DM003_FulfillmentOrder.getByIds(setIds)) {
            mapFO.put(fo.Id, fo);
        }

        // Get Order DeliveryGroup Summarry
        OrderDeliveryGroupSummary orderDeliveryGroupSummary;
        for (OrderDeliveryGroupSummary odgs : orderSum.OrderDeliveryGroupSummaries) {
            orderDeliveryGroupSummary = odgs;
        }

        // Loop on response body
        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 algoRootPath = ccShip;
        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment algoShipment : ccShip.shipments) {
            Integer indexOfShipment = ccShip.shipments.indexOf(algoShipment);

            for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products algoProduct : algoShipment.products) {
                Integer indexOfProduct = algoShipment.products.indexOf(algoProduct);
                for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    Integer indexOfAlloc = algoProduct.allocations.indexOf(algoAlloc);
                    if (algoAlloc.transfer == true && algoAlloc.rank == 1) {
                        // TRANSFER Fulfillments Locations
                        String transferShipmentFromLocationId;
                        String transferShipmentToLocationId;
                        try {
                            transferShipmentFromLocationId = shipLocationMap.get(algoAlloc.allocationPoint.left(5)).Id;
                            transferShipmentToLocationId = shipLocationMap.get(algoShipment.shippingPoint).Id;
                        } catch (Exception e) {
                            if (transferShipmentFromLocationId == null)
                                throw new CEL_CustomException(
                                    'No Location found with the following shipping point : ' + algoAlloc.allocationPoint.left(5)
                                );
                            if (transferShipmentToLocationId == null)
                                throw new CEL_CustomException('No Location found with the following shipping point : ' + algoShipment.shippingPoint);
                        }

                        // TFO
                        cel_transfer_fulfillment_order__c transferFO;
                        transferFO = new cel_transfer_fulfillment_order__c();
                        transferFO.cel_fulfilled_from_location__c = transferShipmentFromLocationId;
                        transferFO.cel_fulfilled_to_location__c = transferShipmentToLocationId;
                        //TO-DO : transferFO.cel_client_promise__c   = ;
                        transferFO.cel_delivery_method__c = orderDeliveryGroupSummary.OrderDeliveryMethodId;
                        //TO-DO : transferFO.cel_expected_delivery_date__c   = ;
                        //TO-DO : transferFO.cel_expected_preparation_date__c   = ;
                        transferFO.cel_order_summary__c = orderSum.Id;
                        transferFO.cel_original_order__c = orderSum.OriginalOrderId;
                        transferFO.cel_parent_fulfillment__c = (orderDeliveryGroupSummary.cel_type__c == CEL_OMS_Constants.TYPE_PREORDER)
                            ? fulfillmentOrderIds.get(indexOfProduct)
                            : fulfillmentOrderIds.get(indexOfShipment);
                        transferFO.cel_status__c = CEL_OMS_Constants.status_created;
                        transferFO.CurrencyIsoCode = orderSum.CurrencyIsoCode;

                        if (orderDeliveryGroupSummary.cel_type__c == CEL_OMS_Constants.TYPE_PREORDER) {
                            if (transferDataStruct.containsKey(indexOfProduct)) {
                                if (transferDataStruct.get(indexOfProduct).containsKey(algoAlloc.allocationPoint)) {
                                    // Transfer already Added in List
                                } else {
                                    transferDataStruct.get(indexOfProduct).put(algoAlloc.allocationPoint, transferFO);
                                }
                            } else {
                                transferDataStruct.put(
                                    indexOfProduct,
                                    new Map<String, cel_transfer_fulfillment_order__c>{ algoAlloc.allocationPoint => transferFO }
                                );
                            }
                        } else {
                            if (transferDataStruct.containsKey(indexOfShipment)) {
                                if (transferDataStruct.get(indexOfShipment).containsKey(algoAlloc.allocationPoint)) {
                                    // Transfer already Added in List
                                } else {
                                    transferDataStruct.get(indexOfShipment).put(algoAlloc.allocationPoint, transferFO);
                                }
                            } else {
                                transferDataStruct.put(
                                    indexOfShipment,
                                    new Map<String, cel_transfer_fulfillment_order__c>{ algoAlloc.allocationPoint => transferFO }
                                );
                            }
                        }
                        // Add Element to list
                    } // fin if transfer true
                } // fin allocation
            } // Fin produit
        } // fin Shipment

        // List of Transfer to create
        List<cel_transfer_fulfillment_order__c> lstTransfers = new List<cel_transfer_fulfillment_order__c>();
        for (Map<String, cel_transfer_fulfillment_order__c> mapSub : transferDataStruct.values()) {
            if (mapSub.values() != null && mapSub.values().size() > 0) {
                lstTransfers.addAll(mapSub.values());
            }
        }
        // Sequence Management
        Integer sequence = 1;

        for (cel_transfer_fulfillment_order__c t : lstTransfers) {
            t.cel_transfer_sequence__c = sequence;
            t.cel_transfer_fulfillment_external_id__c =
                mapFO.get(t.cel_parent_fulfillment__c).cel_fulfillment_order_external_id__c +
                '_' +
                String.valueOf(sequence);
            t.cel_tfo_original_ref__c = t.cel_transfer_fulfillment_external_id__c;
        }

        // Insert
        insert lstTransfers;
        return lstTransfers;
    }

    public static List<cel_transfer_fulfillment_order_line_item__c> createTransferFO_LineItems_CC(
        List<String> fulfillmentOrderIds,
        OrderSummary orderSum,
        CEL_WRP001_AlgoAllocCCResponse responseWrp,
        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 ccShip,
        Map<String, sObject> shipLocationMap,
        Map<Integer, Map<String, cel_transfer_fulfillment_order__c>> transferDataStruct
    ) {
        // Get Order DeliveryGroup Summarry
        OrderDeliveryGroupSummary orderDeliveryGroupSummary;
        for (OrderDeliveryGroupSummary odgs : orderSum.OrderDeliveryGroupSummaries) {
            orderDeliveryGroupSummary = odgs;
        }

        //Map OrderItemSummaryBySku
        Map<String, OrderItemSummary> OrderItemSummaryBySku = new Map<String, OrderItemSummary>();
        for (OrderItemSummary orderItemSummary : orderSum.OrderItemSummaries) {
            if (
                orderItemSummary.Product2.Family != CEL_OMS_Constants.productFamily_delivery &&
                orderItemSummary.OrderDeliveryGroupSummaryId == orderDeliveryGroupSummary.Id
            ) {
                OrderItemSummaryBySku.put(orderItemSummary.Product2.cel_id_sku__c, orderItemSummary);
            }
        }

        // List of Transfer Line Item to create
        List<cel_transfer_fulfillment_order_line_item__c> lstTransferLineItems = new List<cel_transfer_fulfillment_order_line_item__c>();

        // Lop on response body
        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 algoRootPath = ccShip;
        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment algoShipment : ccShip.shipments) {
            Integer indexOfShipment = ccShip.shipments.indexOf(algoShipment);

            for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products algoProduct : algoShipment.products) {
                Integer indexOfProduct = algoShipment.products.indexOf(algoProduct);
                for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    Integer indexOfAlloc = algoProduct.allocations.indexOf(algoAlloc);
                    if (algoAlloc.transfer == true && algoAlloc.rank == 1) {
                        cel_transfer_fulfillment_order_line_item__c transferFO_LineItem = new cel_transfer_fulfillment_order_line_item__c();
                        transferFO_LineItem.cel_original_quantity__c = OrderItemSummaryBySku.get(algoProduct.productId).quantity;
                        transferFO_LineItem.cel_quantity__c = algoAlloc.quantity;
                        transferFO_LineItem.cel_product2_Id__c = OrderItemSummaryBySku.get(algoProduct.productId).Product2Id;
                        transferFO_LineItem.cel_transfer_fulfillment_order__c = (orderDeliveryGroupSummary.cel_type__c ==
                            CEL_OMS_Constants.TYPE_PREORDER)
                            ? transferDataStruct.get(indexOfProduct).get(algoAlloc.allocationPoint).Id
                            : transferDataStruct.get(indexOfShipment).get(algoAlloc.allocationPoint).Id;

                        // Add Element to list
                        lstTransferLineItems.add(transferFO_LineItem);
                    } // fin if transfer true
                } // fin allocation
            } // Fin produit
        } // Fin shipment

        // Insert
        insert lstTransferLineItems;
        return lstTransferLineItems;
    }

    public static Boolean hasTransfer(CEL_WRP001_AlgoAllocCCResponse responseWrp, CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 ccShip) {
        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment0 algoPathNode = ccShip;
        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment algoShipment : ccShip.shipments) {
            for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products algoProduct : algoShipment.products) {
                for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations algoAlloc : algoProduct.allocations) {
                    if (algoAlloc.transfer == true && algoAlloc.rank == 1) {
                        return true;
                    }
                }
            }
        }

        return false;
    }

    public static void manageAlgoErrorMessages(String OrderSummaryId, String responseBody, String AllocationContext) {
        //update Order
        OrderSummary orderSumToUpdate;

        if (AllocationContext == 'reservation') {
            orderSumToUpdate = new OrderSummary(Id = OrderSummaryId, Status = CEL_OMS_Constants.status_ReservationFailed);
        } else {
            orderSumToUpdate = new OrderSummary(Id = OrderSummaryId, Status = CEL_OMS_Constants.status_allocationFailed);
        }
        update orderSumToUpdate;

        String type = AllocationContext == 'fulfillmentOrder'
            ? CEL_OMS_Constants.ALLOCATION_SHORTAGE_PE_TYPE
            : CEL_OMS_Constants.RESERVATION_SHORTAGE_PE_TYPE;

        try {
            //Peocess Exception
            CEL_WRP001_AlgoAllocRespError responseErrorWrp = (CEL_WRP001_AlgoAllocRespError) System.JSON.deserialize(
                responseBody,
                CEL_WRP001_AlgoAllocRespError.class
            );

            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                type,
                responseErrorWrp.errorCode,
                String.valueOf(responseErrorWrp.errorMessages),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
        } catch (Exception ex) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                type,
                'AlgoDown : ' + ex.getMessage(),
                ex.getStackTraceString(),
                OrderSummaryId,
                OrderSummaryId
            );
            insert processE;
        }
    }

    /********************************* */
    /* Method Builders shared ***********/
    /********************************* */

    public static CEL_WRP001_AlgoAllocationRequest.CEL_cls_address buildAddress(OrderDeliveryGroupSummary odgs, Map<String, String> mapCountryCodes) {
        CEL_WRP001_AlgoAllocationRequest.CEL_cls_address address = new CEL_WRP001_AlgoAllocationRequest.CEL_cls_address();
        address.city = odgs.DeliverToCity;
        address.country = mapCountryCodes.get(odgs.DeliverToCountry);
        address.line1 = odgs.DeliverToStreet;
        address.line2 = '';
        address.line3 = '';
        address.postCode = odgs.DeliverToPostalCode;
        address.stateProvince = odgs.DeliverToState;
        return address;
    }

    // Caller for Algo Allocation
    public static CEL_WRP001_AlgoAllocationRequest.CEL_cls_caller buildCaller(
        OrderSummary orderSum,
        Map<String, String> mapChannelAllocation,
        Map<String, String> mapCountryCodes
    ) {
        CEL_WRP001_AlgoAllocationRequest.CEL_cls_caller caller = new CEL_WRP001_AlgoAllocationRequest.CEL_cls_caller();
        caller.callerLocalDate = CEL_OMS_Utils.getLocalDateTime(orderSum.cel_purchase_store__c);
        caller.channel = mapChannelAllocation.get(orderSum.cel_sales_channel__c);
        caller.storeId = orderSum.cel_stockpool_id__c;
        caller.countryId = mapCountryCodes.get(orderSum.cel_country_code__c);
        return caller;
    }

    // Build proucts list from order items
    public static List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products> buildProductsFromOrderItems(List<OrderItemSummary> orderItemSum) {
        List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products> products = new List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products>();
        for (OrderItemSummary orderItemSummary : orderItemSum) {
            if (orderItemSummary.Product2.Family != CEL_OMS_Constants.productFamily_delivery && orderItemSummary.QuantityAvailableToFulfill > 0) {
                CEL_WRP001_AlgoAllocationRequest.CEL_cls_products product = new CEL_WRP001_AlgoAllocationRequest.CEL_cls_products();
                product.productId = orderItemSummary.Product2.cel_id_sku__c;
                product.quantity = (Integer) orderItemSummary.QuantityAvailableToFulfill;
                products.add(product);
            }
        }
        return products;
    }

    // Build product list FulfillmentOrderLineItem
    public static List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products> buildProductsFromFOLI(List<FulfillmentOrderLineItem> foliList) {
        List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products> products = new List<CEL_WRP001_AlgoAllocationRequest.CEL_cls_products>();
        for (FulfillmentOrderLineItem fulfillmentOrderItem : foliList) {
            if (
                fulfillmentOrderItem.OrderItem.Product2.Family != CEL_OMS_Constants.productFamily_delivery &&
                fulfillmentOrderItem.OrderItemSummary.QuantityAvailableToFulfill > 0
            ) {
                CEL_WRP001_AlgoAllocationRequest.CEL_cls_products product = new CEL_WRP001_AlgoAllocationRequest.CEL_cls_products();
                product.productId = fulfillmentOrderItem.OrderItem.Product2.cel_id_sku__c;
                product.quantity = (Integer) fulfillmentOrderItem.Quantity;
                products.add(product);
            }
        }
        return products;
    }

    // Builds the list of deliveryModes from OrderDeliveryGroupSummaries
    public static List<String> buildDeliveryModes(List<OrderDeliveryGroupSummary> odgsList) {
        List<String> deliveryModes = new List<String>();
        for (OrderDeliveryGroupSummary odgs : odgsList) {
            if (odgs.OrderDeliveryMethod != null && String.isNotBlank(odgs.OrderDeliveryMethod.ReferenceNumber)) {
                deliveryModes.add(odgs.OrderDeliveryMethod.ReferenceNumber.toUpperCase());
            }
        }
        return deliveryModes;
    }

    // Build the algoReservationIds list from reservations
    public static List<Integer> buildAlgoReservationIds(List<cel_reservation__c> reservationsList) {
        List<Integer> algoReservIdsList = new List<Integer>();
        for (cel_reservation__c reserv : reservationsList) {
            if (reserv.cel_algo_reservation_id__c != null) {
                algoReservIdsList.add(reserv.cel_algo_reservation_id__c.intValue());
            }
        }
        return algoReservIdsList;
    }

    // Get collectpoint from ODGS
    public static String getCollectPoint(OrderDeliveryGroupSummary odgs) {
        if (odgs.cel_delivery_point__c != null) {
            Schema.Location locDeliveryPoint = CEL_DM002_Location.getById(odgs.cel_delivery_point__c);
            return locDeliveryPoint.cel_store_external_reference__c;
        }
        return null;
    }

    //Get OrderSummary from ODGS list
    public static List<OrderItemSummary> getOrderItemSummariesByODGS(List<OrderDeliveryGroupSummary> odgsList) {
        Set<Id> odgsIds = new Set<Id>();
        for (OrderDeliveryGroupSummary odgs : odgsList) {
            odgsIds.add(odgs.Id);
        }
        return CEL_DM012_OrderItemSummary.getByOrderDeliveryGroupSummaryIds(odgsIds);
    }

    //get Exported reservation from order summary
    public static List<cel_reservation__c> getExportedReservationsByOrderSummary(Id orderSummaryId) {
        return [
            SELECT Id, cel_algo_reservation_id__c
            FROM cel_reservation__c
            WHERE cel_order_summary__c = :orderSummaryId AND cel_reservation_status__c = :CEL_OMS_Constants.RESERVATION_EXPORTED
        ];
    }

    // Fulfillment group builder
    public static List<ConnectApi.FulfillmentGroupInputRepresentation> buildFulfillmentGroups(
        String fulfillmentType, // "classic"
        List<Object> shipments, // not the same depending HD or CC
        Map<String, OrderItemSummary> orderItemSummaryBySku,
        Map<String, sObject> shipLocationMap,
        String deliveryMode, // "HD" or "CC"
        String orderType
    ) {
        // "classic" ou "preorder"
        List<ConnectApi.FulfillmentGroupInputRepresentation> fulfillmentGroups = new List<ConnectApi.FulfillmentGroupInputRepresentation>();
        Boolean isCC = (deliveryMode == 'CC');
        Boolean isPreOrder = (orderType == 'preorder');
        for (Object shipmentObj : shipments) {
            // Cast selon le type
            String shipmentFromLocationId;
            List<Object> products;
            if (isCC) {
                CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment shipment = (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_Shipment) shipmentObj;
                shipmentFromLocationId = shipLocationMap.get(shipment.shippingPoint).Id;
                products = (List<Object>) shipment.products;
            } else {
                CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments shipment = (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_shipments) shipmentObj;
                shipmentFromLocationId = shipLocationMap.get(shipment.shippingPoint).Id;
                products = (List<Object>) shipment.products;
            }
            if (isPreOrder) {
                for (Object prodObj : products) {
                    String productId;
                    Integer quantity = 0;
                    if (isCC) {
                        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products prod = (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products) prodObj;
                        productId = prod.productId;
                        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations alloc : prod.allocations) {
                            if (alloc.rank == 1)
                                quantity += alloc.quantity;
                        }
                    } else {
                        CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products prod = (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products) prodObj;
                        productId = prod.productId;
                        for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations alloc : prod.allocations) {
                            if (alloc.rank == 1)
                                quantity += alloc.quantity;
                        }
                    }
                    ConnectApi.OrderItemSummaryInputRepresentation oisInput = new ConnectApi.OrderItemSummaryInputRepresentation();
                    oisInput.orderItemSummaryId = orderItemSummaryBySku.get(productId).Id;
                    oisInput.quantity = quantity;
                    ConnectApi.FulfillmentGroupInputRepresentation fg = new ConnectApi.FulfillmentGroupInputRepresentation();
                    fg.fulfilledFromLocationId = shipmentFromLocationId;
                    fg.fulfillmentType = fulfillmentType;
                    fg.orderItemSummaries = new List<ConnectApi.OrderItemSummaryInputRepresentation>{ oisInput };
                    fulfillmentGroups.add(fg);
                }
            } else {
                Map<String, Double> mapOISAndQuantity = new Map<String, Double>();
                for (Object prodObj : products) {
                    String productId;
                    Double quantity = 0;
                    if (isCC) {
                        CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products prod = (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_products) prodObj;
                        productId = prod.productId;
                        for (CEL_WRP001_AlgoAllocCCResponse.CEL_cls_allocations alloc : prod.allocations) {
                            if (alloc.rank == 1)
                                quantity += alloc.quantity;
                        }
                    } else {
                        CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products prod = (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_products) prodObj;
                        productId = prod.productId;
                        for (CEL_WRP001_AlgoAllocHDResponse.CEL_cls_allocations alloc : prod.allocations) {
                            if (alloc.rank == 1)
                                quantity += alloc.quantity;
                        }
                    }
                    String oisId = orderItemSummaryBySku.get(productId).Id;
                    if (!mapOISAndQuantity.containsKey(oisId))
                        mapOISAndQuantity.put(oisId, quantity);
                    else
                        mapOISAndQuantity.put(oisId, mapOISAndQuantity.get(oisId) + quantity);
                }
                List<ConnectApi.OrderItemSummaryInputRepresentation> orderItemSummaries = new List<ConnectApi.OrderItemSummaryInputRepresentation>();
                for (String oisId : mapOISAndQuantity.keySet()) {
                    ConnectApi.OrderItemSummaryInputRepresentation oisInput = new ConnectApi.OrderItemSummaryInputRepresentation();
                    oisInput.orderItemSummaryId = oisId;
                    oisInput.quantity = mapOISAndQuantity.get(oisId);
                    orderItemSummaries.add(oisInput);
                }
                ConnectApi.FulfillmentGroupInputRepresentation fg = new ConnectApi.FulfillmentGroupInputRepresentation();
                fg.fulfilledFromLocationId = shipmentFromLocationId;
                fg.fulfillmentType = fulfillmentType;
                fg.orderItemSummaries = orderItemSummaries;
                if (!orderItemSummaries.isEmpty())
                    fulfillmentGroups.add(fg);
            }
        }
        return fulfillmentGroups;
    }
}