/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 28-08-2025
 * @last modified by  : Ahmed  Jouini
 * Ticket : CELOMS-1843 [SOM x SEAMLESS][CA] Sales creation adaptation
 * Ticket : CELOMS-2095 [NOVA] [SalesCreation] Interface update to add Adyen Merchant Ref
 **/
public with sharing class CEL_EM006_Sale {
    /**
     * @description this method allow to buil registration sale request
     * @author Ismail Mallek | 06-02-2024
     * @param OrderDeliveryGroupSummary odgs
     * @param List<OrderItemSummary> orderProductSummaries
     * @return CEL_WRP013_TalendRegisterSaleReq
     **/
    public static CEL_WRP013_TalendRegisterSaleReq buildRegisterSaleRequest(
        OrderDeliveryGroupSummary odgs,
        List<OrderItemSummary> orderProductSummaries
    ) {
        ///////////////////// Sale ////////////////////
        CEL_WRP013_TalendRegisterSaleReq registerSaleRequestWR = new CEL_WRP013_TalendRegisterSaleReq();

        registerSaleRequestWR.customerId = odgs.OrderSummary.Account.cel_ext_account_id__c;
        registerSaleRequestWR.cel_currency = orderProductSummaries[0].CurrencyIsoCode;
        registerSaleRequestWR.saleId = odgs.OrderSummary.OrderNumber;
        registerSaleRequestWR.salesPersonId = odgs.OrderSummary.cel_purchase_sa__c;
        registerSaleRequestWR.storeId = odgs.cel_delivery_point__r.cel_store_external_reference__c;
        registerSaleRequestWR.country = odgs.OrderSummary.cel_country_code__c;
        registerSaleRequestWR.paymentJourney = odgs.OrderSummary.cel_payment_journey__c;
        registerSaleRequestWR.sendSale = odgs.cel_send_sales__c;
        registerSaleRequestWR.merchantReference = odgs.OrderSummary.cel_merchant_reference__c;
        registerSaleRequestWR.externalSaleReference = odgs.OrderSummary.cel_external_sales_reference__c;

        /////////////////  customer address ////////////////
        CEL_WRP013_TalendRegisterSaleReq.cls_customerAddress customerAddress = new CEL_WRP013_TalendRegisterSaleReq.cls_customerAddress();
        customerAddress.zipCode = odgs.DeliverToPostalCode;
        customerAddress.countryId = odgs.DeliverToCountry;
        customerAddress.title = odgs.cel_deliver_to_title__c;
        customerAddress.firstName = odgs.cel_deliver_to_first_name__c;
        customerAddress.lastName = odgs.cel_deliver_to_last_name__c;
        customerAddress.state = odgs.DeliverToState;
        customerAddress.city = odgs.DeliverToCity;
        customerAddress.street = odgs.DeliverToStreet;
        registerSaleRequestWR.customerAddress = customerAddress;

        ///////////////////// Sale Line ////////////////////
        List<CEL_WRP013_TalendRegisterSaleReq.cls_saleLine> salesLineTab = new List<CEL_WRP013_TalendRegisterSaleReq.cls_saleLine>();
        Double totalAmntSale = 0;
        for (OrderItemSummary ordProdSum : orderProductSummaries) {
            CEL_WRP013_TalendRegisterSaleReq.cls_saleLine saleLine = new CEL_WRP013_TalendRegisterSaleReq.cls_saleLine();

            saleLine.productName = ordProdSum.Name;
            saleLine.adjustmentAmount = ordProdSum.OrderItemAdjustmentLineItemSummaries.size() > 0
                ? ordProdSum.OrderItemAdjustmentLineItemSummaries[0].Amount
                : null;
            saleLine.promotionId = ordProdSum.OrderItemAdjustmentLineItemSummaries.size() > 0
                ? ordProdSum.OrderItemAdjustmentLineItemSummaries[0].Name
                : null;
            saleLine.barCode = ordProdSum.Product2.cel_ean_code__c;
            saleLine.unitPrice = ordProdSum.UnitPrice;
            saleLine.grossUnitPrice = ordProdSum.grossUnitPrice;
            saleLine.totalAdjustmentAmount = ordProdSum.totalAdjustmentAmount;
            saleLine.totalAdjustmentAmountwithTax = ordProdSum.TotalAdjustmentAmtWithTax;
            saleLine.quantity = ordProdSum.quantity;
            saleLine.totalTaxAmount = ordProdSum.TotalTaxAmount;
            saleLine.totalTaxPrice = ordProdSum.TotalPrice;
            saleLine.taxClassId = ordProdSum.cel_product_tax_class_id__c;
            totalAmntSale += ordProdSum.AdjustedLineAmtWithTax;

            /////////////////  sale Taxe Lines ////////////////
            List<CEL_WRP013_TalendRegisterSaleReq.cls_saleTaxeLines> saleTaxeLinesList = new List<CEL_WRP013_TalendRegisterSaleReq.cls_saleTaxeLines>();
            Map<String, Double> taxMap = new Map<String, Double>();
            Map<String, Double> rateMap = new Map<String, Double>();
            for (OrderItemTaxLineItemSummary taxSummary : ordProdSum.OrderItemTaxLineItemSummaries) {
                if (taxMap.containsKey(taxSummary.cel_TaxType__c)) {
                    taxMap.put(taxSummary.cel_TaxType__c, taxMap.get(taxSummary.cel_TaxType__c) + taxSummary.Amount);
                } else {
                    taxMap.put(taxSummary.cel_TaxType__c, taxSummary.Amount);
                    rateMap.put(taxSummary.cel_TaxType__c, taxSummary.Rate);
                }
            }
            for (String taxLine : taxMap.keySet()) {
                CEL_WRP013_TalendRegisterSaleReq.cls_saleTaxeLines saleTaxeLines = new CEL_WRP013_TalendRegisterSaleReq.cls_saleTaxeLines();
                saleTaxeLines.amount = taxMap.get(taxLine);
                saleTaxeLines.type = taxLine;
                saleTaxeLines.taxRate = rateMap.get(taxLine);
                saleTaxeLinesList.add(saleTaxeLines);
            }
            saleLine.saleTaxeLines = saleTaxeLinesList;
            salesLineTab.add(saleLine);
        }
        registerSaleRequestWR.saleLine = salesLineTab;

        ///////////////////// Sale Payment ////////////////////
        List<OrderPaymentSummary> orderPaymentSummaries = CEL_DM020_OrderPaymentSummary.getByOrderSummaryId(odgs.OrderSummaryId);
        List<CEL_WRP013_TalendRegisterSaleReq.cls_salePayment> salePaymentTab = new List<CEL_WRP013_TalendRegisterSaleReq.cls_salePayment>();

        Set<Id> cardIds = new Set<Id>();
        Set<Id> dwIds = new Set<Id>();
        //Distinguish the payment method
        for (OrderPaymentSummary orderPaymentSummary : orderPaymentSummaries) {
            string paymentMethodType = orderPaymentSummary.PaymentMethod.ImplementorType;
            if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_card) {
                cardIds.add(orderPaymentSummary.PaymentMethodId);
            } else if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_digitalWallet) {
                dwIds.add(orderPaymentSummary.PaymentMethodId);
            }
        }
        // Get paymentMethod from OrderPayment Summaries
        Map<Id, sObject> paymentMethodMap;

        if (!cardIds.isEmpty()) {
            paymentMethodMap = new Map<Id, sObject>(CEL_DM004_CardPaymentMethod.getByIds(cardIds));
        } else if (!dwIds.isEmpty()) {
            paymentMethodMap = new Map<Id, sObject>(CEL_DM010_DigitalWallet.getByIds(dwIds));
        }

        for (OrderPaymentSummary orderPaymentSummary : orderPaymentSummaries) {
            CEL_WRP013_TalendRegisterSaleReq.cls_salePayment salepayment = new CEL_WRP013_TalendRegisterSaleReq.cls_salePayment();
            string paymentMethodType = orderPaymentSummary.PaymentMethod.ImplementorType;
            if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_card) {
                CardPaymentMethod cardPayment = (CardPaymentMethod) paymentMethodMap.get(orderPaymentSummary.PaymentMethodId);

                salePayment.methodName = CEL_OMS_Constants.paymentMethodName_card;
                salePayment.cardType = cardPayment.CardType;
                salePayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(cardPayment.PaymentAuthorizations, cardPayment.Payments);
            } else if (paymentMethodType == CEL_OMS_Constants.paymentMethodType_digitalWallet) {
                DigitalWallet digitalWallet = (DigitalWallet) paymentMethodMap.get(orderPaymentSummary.PaymentMethodId);

                salePayment.methodName = digitalWallet.Type;
                salePayment.authorizationNumber = CEL_OMS_Utils.getGatewayRefNumber(digitalWallet.PaymentAuthorizations, digitalWallet.Payments);
            }
            salePayment.amount = totalAmntSale;
            salePaymentTab.add(salePayment);
        }

        registerSaleRequestWR.salePayment = salePaymentTab;
        return registerSaleRequestWR;
    }

    /**
     * @description
     * @author Ismail Mallek | 26-03-2024
     * @param OrderDeliveryGroupSummary odgs
     * @return CEL_WRP015_TalendUpdateSaleReq
     **/
    public static CEL_WRP015_TalendUpdateSaleReq buildUpdateSaleRequest(OrderDeliveryGroupSummary odgs) {
        CEL_WRP015_TalendUpdateSaleReq updateSaleRequestWR = new CEL_WRP015_TalendUpdateSaleReq();

        updateSaleRequestWR.saleNumber = odgs.cel_y2_sales_number__c;
        updateSaleRequestWR.saleStump = odgs.cel_y2_sales_stump__c;
        updateSaleRequestWR.saleExternalReference = odgs.OrderSummary.OrderNumber;

        return updateSaleRequestWR;
    }
}