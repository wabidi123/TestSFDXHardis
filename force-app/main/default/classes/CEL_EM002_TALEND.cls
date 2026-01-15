/**
 * @File Name          : CEL_EM002_TALEND.apxc
 * @Description        :
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 13-02-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-07-2022   Quentin Debaudringhien         Initial Version
 * 1.1    12-12-2022   Salma HISTANE             Modified Version
 * 1.2    15/05/2025   Ahmed JOUINI
 * Ticket CELOMS-2035 : [ROLLOUT][ECO] add field "Delivery time range" in CreateFO payload
 **/
public with sharing class CEL_EM002_TALEND {
    /**
     * @author Babacar
     * @date 10/01/2023
     * @description This Methode Allow to build the request body wraper Talend export Payment Status of Fulfillment Order and update it into Y2 (sub-order)
     * @param
     **/
    public static CEL_WRP002_TalendExportFO_Request buildTalendFORequestForUpdateStatus(
        OrderSummary orderSum,
        FulfillmentOrder FoSum,
        List<cel_transfer_fulfillment_order__c> transferSumList,
        Map<Id, cel_transfer_fulfillment_order__c> mapTransferSummaryById
    ) {
        CEL_WRP002_TalendExportFO_Request talendFORequestWR = buildTalendFORequest(orderSum, FoSum, transferSumList, mapTransferSummaryById);
        talendFORequestWR.orderAction = CEL_OMS_Constants.talendY2PaymentStatusOrderAction;

        CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrder fulfillmentOrderLine = talendFORequestWR.fulfillmentOrder.get(0);
        fulfillmentOrderLine.fulfillmentOrderIdY2 = FoSum.cel_y2_number__c;
        fulfillmentOrderLine.fulfillmentOrderStumpY2 = FoSum.cel_y2_stump__c;
        fulfillmentOrderLine.fulfillmentOrderTypeY2 = FoSum.cel_y2_type__c;

        return talendFORequestWR;
    }
    /**
     * @author Quentin
     * @date 23/06/2022
     * @description This Methode Allow to build the request body wraper Talend export and Create Fulfillment Order and related transfers
     * @param
     **/
    public static CEL_WRP002_TalendExportFO_Request buildTalendFORequest(
        OrderSummary orderSum,
        FulfillmentOrder FoSum,
        List<cel_transfer_fulfillment_order__c> transferSumList,
        Map<Id, cel_transfer_fulfillment_order__c> mapTransferSummaryById
    ) {
        //init tableau de correspondance
        Map<String, String> mapSaleschannel = CEL_OMS_Utils.getMapSaleschannel();
        Map<String, String> mapDeliveryType = CEL_OMS_Utils.getMapDeliveryType();

        //has Transfer Context
        boolean hasTransfer = transferSumList != null;
        CEL_WRP002_TalendExportFO_Request talendFORequestWR = new CEL_WRP002_TalendExportFO_Request();

        // ############## order summary ##############

        talendFORequestWR.orderId = orderSum.OrderNumber;
        talendFORequestWR.customerId = orderSum.Account.cel_ext_account_id__c;
        talendFORequestWR.customerTax = orderSum.Account.cel_customer_local_tax_ID__c;
        talendFORequestWR.cel_currency = orderSum.CurrencyIsoCode;
        talendFORequestWR.creationDate = orderSum.OrderedDate.formatGMT('yyyy-MM-dd');
        talendFORequestWR.purchaseStoreId = orderSum.cel_purchase_store__c;
        talendFORequestWR.stockPoolId = orderSum.cel_stockpool_id__c;
        talendFORequestWR.salesPersonId = orderSum.cel_purchase_sa__c;
        talendFORequestWR.salesChannel = mapSaleschannel.get(orderSum.cel_sales_channel__c); // point d'attention
        talendFORequestWR.isOrderWithDeposit = String.valueOf(orderSum.cel_is_order_with_deposit__c);
        talendFORequestWR.globalDeliveryType = orderSum.cel_global_delivery_type__c;
        talendFORequestWR.paymentJourney = orderSum.cel_payment_journey__c;
        talendFORequestWR.externalSaleReference = orderSum.cel_external_sales_reference__c;
        talendFORequestWR.numberDeposit = FoSum.cel_y2_number_deposit__c;
        talendFORequestWR.stumpDeposit = FoSum.cel_y2_stump_deposit__c;
        talendFORequestWR.isPreOrder = FoSum.cel_pre_order_fulfillment__c;
        talendFORequestWR.merchantReference = orderSum.cel_merchant_reference__c;

        // ############## FulfillmentOrder ##############
        CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrder FOrder = new CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrder();
        List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrder> fulfillmentOrdersTab = new List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrder>();

        FOrder.fulfillmentOrderId = FoSum.cel_fulfillment_order_external_id__c;
        FOrder.fulfillmentType = FoSum.Type;
        FOrder.deliveryType = mapDeliveryType.get(FoSum.cel_delivery_type__c);
        FOrder.deliveryMethod = FoSum.DeliveryMethod.ReferenceNumber;
        FOrder.deliveryTimeRange = orderSum.cel_delivery_time_range__c;
        Date myInitExpctDelDate = orderSum.cel_initial_expected_delivery_date__c;
        if (myInitExpctDelDate != null) {
            FOrder.initialExpectedDeliveryDate = DateTime.newInstance(myInitExpctDelDate.year(), myInitExpctDelDate.month(), myInitExpctDelDate.day()).format('yyyy-MM-dd');
        }
        Date myDelDate = FoSum.cel_expected_delivery_date__c;
        if (myDelDate != null) {
            FOrder.expectedDeliveryDate = DateTime.newInstance(myDelDate.year(), myDelDate.month(), myDelDate.day()).format('yyyy-MM-dd');
        }
        Date myPrepDate = FoSum.cel_expected_preparation_date__c;
        if (myPrepDate != null) {
            FOrder.expectedPreparationDate = DateTime.newInstance(myPrepDate.year(), myPrepDate.month(), myPrepDate.day()).format('yyyy-MM-dd');
        }
        FOrder.expectedReleaseDate = String.valueOf(FoSum.cel_pre_order_expected_release_date__c);

        FOrder.deliveryStoreId = FoSum.cel_fulfilled_to_location__r.cel_store_external_reference__c;
        FOrder.shippingPointId = FoSum.FulfilledFromLocation.ExternalReference;
        //TO-DO : FOrder.leadTimeSlot = FoSum.cel_leadtime_slot_id__c;
        //############## FulfillmentOrderLine ##############
        //SMALL DM to get map promotion / order item
        OrderAdjustmentGroup OAG = CEL_DM013_OrderAdjustmentGroup.getAdjustmentByOrderId(orderSum.OriginalOrderId);
        Map<Id, String> mapAdjustmentByOrderitem = new Map<Id, String>();
        if (OAG != null) {
            for (OrderItemAdjustmentLineItem OIAL : OAG.OrderItemAdjustmentLineItems) {
                mapAdjustmentByOrderitem.put(OIAL.OrderItemId, OIAL.Name);
            }
        }
        List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderLine> fulfillmentOrderLinesTab = new List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderLine>();
        for (FulfillmentOrderLineItem FO_OrderLine : FoSum.FulfillmentOrderLineItems) {
            CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderLine fulfillmentOrderLine = new CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderLine();
            fulfillmentOrderLine.sku = FO_OrderLine.cel_sku_id__c;
            fulfillmentOrderLine.name = FO_OrderLine.Description;
            fulfillmentOrderLine.quantity = (Integer) FO_OrderLine.Quantity;
            fulfillmentOrderLine.basePrice = FO_OrderLine.UnitPrice; // TO-DO A VERIFIER
            fulfillmentOrderLine.unitPrice = FO_OrderLine.UnitPrice;
            fulfillmentOrderLine.grossUnitPrice = FO_OrderLine.GrossUnitPrice;
            fulfillmentOrderLine.totalAdjustmentAmount = FO_OrderLine.TotalAdjustmentAmount;
            fulfillmentOrderLine.totalAdjustmentAmountWithTax = FO_OrderLine.TotalAdjustmentAmountWithTax;
            fulfillmentOrderLine.totalTaxAmount = FO_OrderLine.TotalTaxAmount;
            fulfillmentOrderLine.taxClassId = FO_OrderLine.OrderItemSummary.cel_product_tax_class_id__c;
            fulfillmentOrderLine.salesPersonId = FO_OrderLine.OrderItemSummary.cel_purchase_SA__c;
            fulfillmentOrderLine.eventCode = FO_OrderLine.OrderItemSummary.cel_event_code__c;
            fulfillmentOrderLine.spdm = FO_OrderLine.cel_mto_spdm__c;
            fulfillmentOrderLine.promotionId = (mapAdjustmentByOrderitem.containsKey(FO_OrderLine.OrderItem.Id))
                ? mapAdjustmentByOrderitem.get(FO_OrderLine.OrderItem.Id)
                : null;
            //GET FulfillmentOrderItemTax
            List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentTaxeLine> fulfillmentTaxeLinesTab = new List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentTaxeLine>();

            Map<String, Double> taxTypeToAmountMap = getMapTypeTax(FO_OrderLine.FulfillmentOrderItemTaxes);

            for (String taxType : taxTypeToAmountMap.keySet()) {
                CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentTaxeLine taxLine = new CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentTaxeLine();
                taxLine.type = taxType;
                taxLine.amount = taxTypeToAmountMap.get(taxType);
                fulfillmentTaxeLinesTab.add(taxLine);
            }

            fulfillmentOrderLine.fulfillmentTaxeLines = fulfillmentTaxeLinesTab;
            fulfillmentOrderLinesTab.add(fulfillmentOrderLine);
        }

        //############## transferFulfillmentOrder ##############
        List<CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrder> transferFulfillmentOrdersTab;
        if (hasTransfer) {
            transferFulfillmentOrdersTab = new List<CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrder>();

            for (cel_transfer_fulfillment_order__c TF_Order : transferSumList) {
                CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrder fulfillmentOrderTransfer = new CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrder();
                fulfillmentOrderTransfer.transferFulfillmentOrderId = TF_Order.cel_transfer_fulfillment_external_id__c;
                fulfillmentOrderTransfer.fulfilledFromLocationId = TF_Order.cel_fulfilled_from_location__r.ExternalReference;
                fulfillmentOrderTransfer.fulfilledToLocationId = TF_Order.cel_fulfilled_to_location__r.ExternalReference;
                fulfillmentOrderTransfer.transporter = TF_Order.cel_carrier_name__c;
                // TO-DO ATTENTION A CHANGER DES QUE POSSIBLE
                //fulfillmentOrderTransfer.deliveryDate = String.valueOf(TF_order.cel_expected_delivery_date__c);
                fulfillmentOrderTransfer.deliveryDate = '2022-09-27';
                //############## transferFulfillmentOrderLine ##############
                List<CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrderLine> transferFulfillmentOrderlinesTab = new List<CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrderLine>();
                for (
                    cel_transfer_fulfillment_order_line_item__c TF_OrderLineItem : mapTransferSummaryById.get(TF_Order.Id)
                        .Transfers_Fulfillment_Order_Line_Items__r
                ) {
                    CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrderLine transferFulfillmentOrderLine = new CEL_WRP002_TalendExportFO_Request.CEL_cls_transferFulfillmentOrderLine();
                    transferFulfillmentOrderLine.sku = TF_OrderLineItem.cel_product2_Id__r.cel_id_sku__c;
                    transferFulfillmentOrderLine.quantity = (Integer) TF_OrderLineItem.cel_quantity__c;
                    transferFulfillmentOrderlinesTab.add(transferFulfillmentOrderLine);
                }
                // ############## construction de l'objet transfer fulfillment order ##############
                fulfillmentOrderTransfer.transferFulfillmentOrderLine = transferFulfillmentOrderlinesTab;
                transferfulfillmentOrdersTab.add(fulfillmentOrderTransfer);
            }
        }

        //############## fulfillmentDeliveryAddress ##############
        CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentDeliveryAddress fulfillmentDeliveryAddress = new CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentDeliveryAddress();
        Id orderDeliveryGroupSumId = CEL_DM005_OrderDeliveryGroupSummary.getDeliveryGroupSummaryByFO(FoSum.Id);
        OrderDeliveryGroupSummary FO_deliveryGroup = CEL_DM005_OrderDeliveryGroupSummary.getById(orderDeliveryGroupSumId);
        fulfillmentDeliveryAddress.companyName = FO_deliveryGroup.cel_deliver_to_company_name__c;
        fulfillmentDeliveryAddress.title = FO_deliveryGroup.cel_deliver_to_title__c;
        fulfillmentDeliveryAddress.firstName = FO_deliveryGroup.cel_deliver_to_first_name__c;
        fulfillmentDeliveryAddress.lastName = FO_deliveryGroup.cel_deliver_to_last_name__c;
        fulfillmentDeliveryAddress.phoneNumber = FoSum.FulfilledToPhone;
        fulfillmentDeliveryAddress.line1 = FoSum.FulfilledToStreet;
        fulfillmentDeliveryAddress.line2 = FO_deliveryGroup.cel_deliver_to_address_2__c;
        fulfillmentDeliveryAddress.aptFloor = FO_deliveryGroup.cel_deliver_to_apt_floor__c;
        fulfillmentDeliveryAddress.postalCode = FoSum.FulfilledToPostalCode;
        fulfillmentDeliveryAddress.state = FoSum.FulfilledToState;
        fulfillmentDeliveryAddress.city = FoSum.FulfilledToCity;
        fulfillmentDeliveryAddress.country = FoSum.FulfilledToCountry;
        FOrder.isGift = FO_deliveryGroup.IsGift;
        FOrder.transporter = FoSum.cel_carrier_name__c;
        FOrder.giftMessage = FO_deliveryGroup.GiftMessage;
        FOrder.kanjiFirstName = FO_deliveryGroup.cel_deliver_to_first_name_kanji__c;
        FOrder.kanjiLastName = FO_deliveryGroup.cel_deliver_to_last_name_kanji__c;
        //############## fulfillmentOrderPayment ##############
        List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderPayment> fulfillmentOrderPaymentTab = new List<CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderPayment>();
        String paymentMethodType = '';
        String paymentMethodId = '';

        if (orderSum.cel_is_multi_payment__c == true) {
            List<cel_payment_alloc__c> listPaymentAllocations = CEL_DM015_PaymentAlloc.getByFulfillmentOrderId(FoSum.Id);

            for (cel_payment_alloc__c payAlloc : listPaymentAllocations) {
                CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderPayment fulfillmentOrderPayment = new CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderPayment();
                paymentMethodType = payAlloc.cel_order_payment_summary__r.PaymentMethod.ImplementorType;
                paymentMethodId = payAlloc.cel_order_payment_summary__r.PaymentMethodId;

                if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_card) {
                    CardPaymentMethod cardPaymentSum = CEL_DM004_CardPaymentMethod.getById(paymentMethodId);

                    fulfillmentOrderPayment.methodName = CEL_OMS_Constants.paymentMethodName_card;
                    fulfillmentOrderPayment.cardNumber = cardPaymentSum.DisplayCardNumber;
                    fulfillmentOrderPayment.cardType = cardPaymentSum.CardType;
                    fulfillmentOrderPayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(cardPaymentSum.PaymentAuthorizations, cardPaymentSum.Payments);
                    fulfillmentOrderPayment.amount = payAlloc.cel_allocated_amount__c;
                } else if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_digitalWallet) {
                    DigitalWallet DigitalWalletSum = CEL_DM010_DigitalWallet.getById(paymentMethodId);
                    fulfillmentOrderPayment.methodName = DigitalWalletSum.Type;
                    fulfillmentOrderPayment.amount = payAlloc.cel_allocated_amount__c;
                    fulfillmentOrderPayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(DigitalWalletSum.PaymentAuthorizations, DigitalWalletSum.Payments);
                } else {
                    AlternativePaymentMethod AlternativePaymentMethodSum = CEL_DM018_AlternativePaymentMethod.getById(paymentMethodId);
                    fulfillmentOrderPayment.methodName = AlternativePaymentMethodSum.RecordType.DeveloperName.toUppercase();
                    fulfillmentOrderPayment.amount = payAlloc.cel_allocated_amount__c;
                    fulfillmentOrderPayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(AlternativePaymentMethodSum.PaymentAuthorizations, AlternativePaymentMethodSum.Payments);
                }
                fulfillmentOrderPayment.paymentStatus = FOSum.cel_capture_status__c;
                fulfillmentOrderPaymentTab.add(fulfillmentOrderPayment);
            }
        } else {
            CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderPayment fulfillmentOrderPayment = new CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentOrderPayment();

            for (OrderPaymentSummary orderPaymentSummary : orderSum.OrderPaymentSummaries) {
                paymentMethodType = orderPaymentSummary.PaymentMethod.ImplementorType;
                paymentMethodId = orderPaymentSummary.PaymentMethodId;
            }
            if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_card) {
                CardPaymentMethod cardPaymentSum = CEL_DM004_CardPaymentMethod.getById(paymentMethodId);

                fulfillmentOrderPayment.methodName = CEL_OMS_Constants.paymentMethodName_card;
                fulfillmentOrderPayment.cardNumber = cardPaymentSum.DisplayCardNumber;
                fulfillmentOrderPayment.cardType = cardPaymentSum.CardType;
                fulfillmentOrderPayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(cardPaymentSum.PaymentAuthorizations, cardPaymentSum.Payments);
                //TO-DO : fulfillmentOrderPayment.transactionNumber;
                fulfillmentOrderPayment.amount = FOSum.GrandTotalAmount;
            } else if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_digitalWallet) {
                DigitalWallet DigitalWalletSum = CEL_DM010_DigitalWallet.getById(paymentMethodId);
                fulfillmentOrderPayment.methodName = DigitalWalletSum.Type;
                fulfillmentOrderPayment.amount = FOSum.GrandTotalAmount;
                fulfillmentOrderPayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(DigitalWalletSum.PaymentAuthorizations, DigitalWalletSum.Payments);
            } else {
                AlternativePaymentMethod AlternativePaymentMethodSum = CEL_DM018_AlternativePaymentMethod.getById(paymentMethodId);
                fulfillmentOrderPayment.methodName = AlternativePaymentMethodSum.RecordType.DeveloperName.toUpperCase();
                fulfillmentOrderPayment.amount = FOSum.GrandTotalAmount;
                fulfillmentOrderPayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(AlternativePaymentMethodSum.PaymentAuthorizations, AlternativePaymentMethodSum.Payments);
            }
            fulfillmentOrderPayment.paymentStatus = FOSum.cel_capture_status__c;
            fulfillmentOrderPaymentTab.add(fulfillmentOrderPayment);
        }

        // ############## construction de l'objet fulfillment order ##############
        FOrder.fulfillmentOrderLine = fulfillmentOrderLinesTab;
        if (hasTransfer) {
            FOrder.transferFulfillmentOrder = transferfulfillmentOrdersTab;
        }
        FOrder.fulfillmentDeliveryAddress = fulfillmentDeliveryAddress;
        FOrder.fulfillmentOrderPayment = fulfillmentOrderPaymentTab;
        fulfillmentOrdersTab.add(FOrder);
        //############## fulfillmentInvoiceAddress ##############
        CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentInvoiceAddress fulfillmentInvoiceAddress = new CEL_WRP002_TalendExportFO_Request.CEL_cls_fulfillmentInvoiceAddress();

        fulfillmentInvoiceAddress.companyName = orderSum.cel_billing_company_name__c;
        fulfillmentInvoiceAddress.title = orderSum.cel_billing_title__c;
        fulfillmentInvoiceAddress.firstName = orderSum.cel_billing_first_name__c;
        fulfillmentInvoiceAddress.lastName = orderSum.cel_billing_last_name__c;
        fulfillmentInvoiceAddress.phoneNumber = orderSum.BillingPhoneNumber;
        fulfillmentInvoiceAddress.line1 = orderSum.BillingStreet;
        fulfillmentInvoiceAddress.line2 = orderSum.cel_billing_address_2__c;
        fulfillmentInvoiceAddress.aptFloor = orderSum.cel_billing_apt_floor__c;
        fulfillmentInvoiceAddress.postalCode = orderSum.BillingPostalCode;
        fulfillmentInvoiceAddress.state = orderSum.BillingState;
        fulfillmentInvoiceAddress.city = orderSum.BillingCity;
        fulfillmentInvoiceAddress.country = orderSum.BillingCountry;

        // ############## construction de l'objet final ##############

        talendFORequestWR.fulfillmentOrder = fulfillmentOrdersTab;
        talendFORequestWR.fulfillmentInvoiceAddress = fulfillmentInvoiceAddress;

        return talendFORequestWR;
    }

    /**
     * @author Quentin
     * @date 23/06/2022
     * @description This Methode Allow to parse the response of Talend Export and Create Fulfillment Order and related transfers
     * @param
     **/
    public static FulfillmentOrder manageResponseExportFO(
        OrderSummary orderSum,
        FulfillmentOrder FoSum,
        List<cel_transfer_fulfillment_order__c> transferSumList,
        HttpResponse httpResponse
    ) {
        CEL_WRP002_TalendResponse responseWrp = CEL_WRP002_TalendResponse.parse(httpResponse.getBody());

        // Update FO fields sent by Talend

        FulfillmentOrder FO = new FulfillmentOrder(
            Id = FoSum.Id,
            cel_y2_number__c = String.valueOf(responseWrp.nbr),
            cel_y2_stump__c = String.valueOf(responseWrp.stump),
            cel_y2_type__c = String.valueOf(responseWrp.type),
            cel_y2_number_deposit__c = String.valueOf(responseWrp.numberDeposit),
            cel_y2_stump_deposit__c = String.valueOf(responseWrp.stumpDeposit),
            cel_date_create__c = DateTime.now()
        );

        return FO;
    }

    //TO-DO :
    public static FulfillmentOrder manageTalendErrorMessages(
        String orderSummaryId,
        FulfillmentOrder fo,
        String responseBody,
        String processExceptionType,
        List<ProcessException> peToCreateList,
        List<ProcessException> peToUpdateList
    ) {
        CEL_WRP002_TalendRespError responseErrorWrp = new CEL_WRP002_TalendRespError();
        FulfillmentOrder foToUpdate;
        ProcessException peToCreate;
        try {
            responseErrorWrp = CEL_WRP002_TalendRespError.parse(responseBody);
            if (responseErrorWrp.DepositCreated == true) {
                foToUpdate = new FulfillmentOrder(
                    Id = fo.Id,
                    cel_y2_number_deposit__c = String.valueOf(responseErrorWrp.numberDeposit),
                    cel_y2_stump_deposit__c = String.valueOf(responseErrorWrp.stumpDeposit)
                );
            }
            List<ProcessException> listPEsToUpdate = CEL_OMS_Utils.resolveProcessExceptions(fo.ProcessExceptions, processExceptionType);
            if (listPEsToUpdate.size() > 0) {
                peToUpdateList.addAll(listPEsToUpdate);
            }
            peToCreate = CEL_OMS_Utils.createProcessExceptionFromType(
                processExceptionType,
                responseErrorWrp.getMessage(),
                responseErrorWrp.getDescription(),
                fo.id,
                orderSummaryId
            );
        } catch (Exception e) {
            peToCreate = CEL_OMS_Utils.createProcessExceptionFromType(
                processExceptionType,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                fo.Id,
                orderSummaryId
            );
        }
        peToCreateList.add(peToCreate);
        return foToUpdate;
    }

    /**
     * @author Ismail Mallek
     * @date 23/11/2023
     * @description This Methode Allow to build the request body wraper Talend export reservation to Y2 and Algo
     * @param
     **/
    public static CEL_WRP010_TalendExportReservationReq buildTalendExportReservationRequest(cel_reservation__c reservationSum) {
        CEL_WRP010_TalendExportReservationReq talendReservationRequestWR = new CEL_WRP010_TalendExportReservationReq();
        List<CEL_WRP010_TalendExportReservationReq.cls_reservation> reservations = new List<CEL_WRP010_TalendExportReservationReq.cls_reservation>();

        // ############## Reservation ##############
        CEL_WRP010_TalendExportReservationReq.cls_reservation reservation = new CEL_WRP010_TalendExportReservationReq.cls_reservation();

        reservation.customerId = reservationSum.cel_order_summary__r.Account.cel_ext_account_id__c;
        reservation.orderId = reservationSum.cel_order_summary__r.OrderNumber;
        reservation.reservationDate = reservationSum.cel_reservation_date__c;
        reservation.reservationNumber = reservationSum.cel_reservation_number__c;
        reservation.id = reservationSum.Id;
        reservation.cel_currency = reservationSum.cel_location__r.CurrencyIsoCode;
        reservation.storeId = reservationSum.cel_location__r.cel_store_external_reference__c;
        reservation.warehouseId = reservationSum.cel_location__r.ExternalReference;

        // ############## ReservationLine ##############
        List<CEL_WRP010_TalendExportReservationReq.cls_reservationLine> reservationLineTab = new List<CEL_WRP010_TalendExportReservationReq.cls_reservationLine>();

        for (cel_reservation_line_item__c reservLine : reservationSum.Reservation_Line_Items__r) {
            CEL_WRP010_TalendExportReservationReq.cls_reservationLine reservationLine = new CEL_WRP010_TalendExportReservationReq.cls_reservationLine();

            reservationLine.cel_number = reservLine.cel_reservation_line_number__c;
            reservationLine.name = reservLine.cel_order_product_summary__r.Name;
            reservationLine.sku = reservLine.cel_id_sku__c;
            reservationLine.grossUnitPrice = reservLine.cel_gross_unit_price__c;
            reservationLine.quantity = reservLine.cel_quantity__c;
            reservationLine.unitPrice = reservLine.cel_unit_price__c;
            reservationLine.promotionId = null; // We don't yet have a field called cel_promotion_id on Reservation_Line_Item__c

            List<CEL_WRP010_TalendExportReservationReq.cls_taxe> taxes = new List<CEL_WRP010_TalendExportReservationReq.cls_taxe>();
            CEL_WRP010_TalendExportReservationReq.cls_taxe taxe = new CEL_WRP010_TalendExportReservationReq.cls_taxe();
            taxe.amount = reservLine.cel_total_tax_amount__c;
            taxe.taxClassId = reservLine.cel_order_product_summary__r.cel_product_tax_class_id__c;
            taxes.add(taxe);
            reservationLine.taxe = taxes;

            reservationLineTab.add(reservationLine);
        }
        reservation.reservationLine = reservationLineTab;
        reservations.add(reservation);

        talendReservationRequestWR.reservation = reservations;
        return talendReservationRequestWR;
    }

    public static cel_reservation__c manageResponseExportReservation(cel_reservation__c reservationSum, HttpResponse httpResponse) {
        CEL_WRP010_TalendExportReservationResp responseWrp = CEL_WRP010_TalendExportReservationResp.parse(httpResponse.getBody());

        // Update Reservation fields
        cel_reservation__c reservation = new cel_reservation__c(
            Id = reservationSum.Id,
            cel_algo_reservation_id__c = double.valueOf(responseWrp.algoReservationId),
            cel_y2_reservation_number__c = double.valueOf(responseWrp.nbr),
            cel_y2_reservation_stump__c = String.valueOf(responseWrp.stump),
            cel_y2_reservation_type__c = String.valueOf(responseWrp.type),
            cel_reservation_status__c = CEL_OMS_Constants.RESERVATION_EXPORTED,
            cel_retry_counter_export__c = 0
        );
        if (responseWrp.algoReservationId != null) {
            reservation.cel_reservation_status_algo__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
        }
        if (responseWrp.nbr != null && responseWrp.stump != null && responseWrp.type != null) {
            reservation.cel_reservation_status_Y2__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
        }

        return reservation;
    }

    public static cel_reservation__c manageResponseExportReservationKO(cel_reservation__c reservation, HttpResponse httpResponse) {
        CEL_WRP010_TalendExportReservationResp responseErrorWrp = CEL_WRP010_TalendExportReservationResp.parse(httpResponse.getBody());
        cel_reservation__c reservToUpdate = new cel_reservation__c(
            Id = reservation.Id,
            cel_retry_counter_export__c = reservation.cel_retry_counter_export__c == null ? 1 : reservation.cel_retry_counter_export__c + 1,
            cel_y2_reservation_number__c = double.valueOf(responseErrorWrp.nbr),
            cel_y2_reservation_stump__c = String.valueOf(responseErrorWrp.stump),
            cel_y2_reservation_type__c = String.valueOf(responseErrorWrp.type)
        );
        if (responseErrorWrp.nbr != null && responseErrorWrp.stump != null && responseErrorWrp.type != null) {
            reservToUpdate.cel_reservation_status_Y2__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
        }
        return reservToUpdate;
    }

    public static ProcessException createProcessExceptionForReservationKO(
        String orderSummaryId,
        String reservationId,
        CEL_WRP010_TalendExportReservationResp responseErrorWrp
    ) {
        //Process Exception
        ProcessException processE;
        String message = responseErrorWrp.errorCode + '-' + responseErrorWrp.message;
        String description = String.valueOf(responseErrorWrp.message);
        processE = CEL_OMS_Utils.createProcessExceptionFromType(
            CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE,
            message,
            description,
            reservationId,
            orderSummaryId
        );
        return processE;
    }

    // @author Quentin Debaudringhien
    // @date 07122023
    // @description This Methode Allow to build the request body wraper Talend close reservation to Y2 and Algo
    // @param
    public static CEL_WRP011_TalendCloseReservationReq buildTalendCloseReservationRequest(cel_reservation__c reservationSum) {
        CEL_WRP011_TalendCloseReservationReq closeResaRequestWR = new CEL_WRP011_TalendCloseReservationReq();

        //    ############## Reservation ##############
        CEL_WRP011_TalendCloseReservationReq.cls_reservation reservation = new CEL_WRP011_TalendCloseReservationReq.cls_reservation();

        reservation.orderNumber = reservationSum.cel_order_summary__r.OrderNumber;
        reservation.algoReservationId = String.valueOf(reservationSum.cel_algo_reservation_id__c);
        reservation.reservationNumber = String.valueOf(reservationSum.cel_reservation_number__c);
        reservation.cel_number = String.valueOf(reservationSum.cel_Y2_reservation_number__c);
        reservation.stump = reservationSum.cel_Y2_reservation_stump__c;
        reservation.type = reservationSum.cel_Y2_reservation_type__c;
        closeResaRequestWR.reservation = reservation;
        return closeResaRequestWR;
    }

    public static ProcessException manageTalendCloseReservationErrorMessages(String OrderSummaryId, String reservationId, String responseBody) {
        try {
            CEL_WRP002_TalendRespError responseErrorWrp = CEL_WRP002_TalendRespError.parse(responseBody);

            return CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_EXPORT_CLOSE_RESA_PE_TYPE,
                responseErrorWrp.getMessage(),
                responseErrorWrp.getDescription(),
                reservationId,
                OrderSummaryId
            );
        } catch (Exception e) {
            return CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_EXPORT_CLOSE_RESA_PE_TYPE,
                'Apex Exception : ' + e.getMessage(),
                e.getStackTraceString(),
                reservationId,
                OrderSummaryId
            );
        }
    }

    public static Map<String, Double> getMapTypeTax(List<FulfillmentOrderItemTax> fulfillmentOrderItemTaxes) {
        Map<String, Double> taxTypeToAmountMap = new Map<String, Double>();
        for (FulfillmentOrderItemTax fulfillmentOrderItemTax : fulfillmentOrderItemTaxes) {
            String taxType = fulfillmentOrderItemTax.OrderItemTaxLineItemSummary.cel_TaxType__c;
            Double taxAmount = fulfillmentOrderItemTax.Amount;
            // Add amount in the map
            if (taxTypeToAmountMap.containsKey(taxType)) {
                taxTypeToAmountMap.put(taxType, taxTypeToAmountMap.get(taxType) + taxAmount);
            } else {
                taxTypeToAmountMap.put(taxType, taxAmount);
            }
        }
        return taxTypeToAmountMap;
    }
}