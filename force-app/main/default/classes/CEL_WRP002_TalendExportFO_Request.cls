/**
 * @File Name          : CEL_WRP002_TalendExportFO_Request.apxc
 * @Description        : Body constructor for SOM->Y2
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 27-05-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-07-2022   Quentin Debaudringhien         Initial Version
 * 1.1    15/05/2025   Ahmed JOUINI
 * Ticket CELOMS-2035 : [ROLLOUT][ECO] add field "Delivery time range" in CreateFO payload
 **/
public with sharing class CEL_WRP002_TalendExportFO_Request {
    public String orderAction;
    public boolean isPreOrder;
    public String orderId;
    public String customerId;
    public String customerTax;
    public String cel_currency;
    public String creationDate;
    public String salesPersonId;
    public String purchaseStoreId;
    public String stockPoolId;
    public String salesChannel;
    public String isOrderWithDeposit;    
    public String globalDeliveryType;
    public String paymentJourney;
    public String numberDeposit;
    public String stumpDeposit; 
    public String externalSaleReference;
    public String merchantReference;
    public List<CEL_cls_fulfillmentOrder> fulfillmentOrder;
    public CEL_cls_fulfillmentInvoiceAddress fulfillmentInvoiceAddress;

    public class CEL_cls_fulfillmentOrder {
        public String fulfillmentOrderId;
        public String fulfillmentType;
        public String deliveryType;
        public String deliveryMethod;
        public String expectedDeliveryDate;
        public String expectedPreparationDate;
        public String expectedReleaseDate;
        public String deliveryStoreId;
        public String shippingPointId;
        public String stockPoolId;
        public boolean isGift;
        public String giftMessage;
        public String transporter;
        public String leadTimeSlot;
        public String fulfillmentOrderIdY2;
        public String fulfillmentOrderStumpY2;
        public String fulfillmentOrderTypeY2;
        public String initialExpectedDeliveryDate;
        public String deliveryTimeRange;
        public String kanjiFirstName;
        public String kanjiLastName;
        public CEL_cls_fulfillmentDeliveryAddress fulfillmentDeliveryAddress;
        public List<CEL_cls_fulfillmentOrderLine> fulfillmentOrderLine;
        public List<CEL_cls_fulfillmentOrderPayment> fulfillmentOrderPayment;
        public List<CEL_cls_transferFulfillmentOrder> transferFulfillmentOrder;
    }
    public class CEL_cls_fulfillmentOrderLine {
        public String sku;
        public String name;
        public Integer quantity;
        public Decimal basePrice;
        public Decimal unitPrice;
        public Decimal grossUnitPrice;
        public Double totalAdjustmentAmount;
        public Double totalAdjustmentAmountWithTax;
        public Double totalTaxAmount;
        public String taxClassId;
        public String salesPersonId;
        public String eventCode;
        public String promotionId;
        public String spdm;
        public List<CEL_cls_fulfillmentTaxeLine> fulfillmentTaxeLines;
    }
    public class CEL_cls_fulfillmentDeliveryAddress {
        public String companyName;
        public String title;
        public String firstName;
        public String lastName;
        public String phoneNumber;
        public String line1;
        public String line2;
        public String aptFloor;
        public String postalCode;
        public String state;
        public String city;
        public String country;
    }
    public class CEL_cls_fulfillmentOrderPayment {
        public String methodName;
        public String paymentStatus;
        public String cardNumber;
        public String cardType;
        public String authorizationNumber;
        public String transactionNumber;
        public Decimal amount;
    }
    public class CEL_cls_fulfillmentInvoiceAddress {
        public String companyName;
        public String title;
        public String firstName;
        public String lastName;
        public String phoneNumber;
        public String line1;
        public String line2;
        public String aptFloor;
        public String postalCode;
        public String state;
        public String city;
        public String country;
    }

    public class CEL_cls_transferFulfillmentOrder {
        public String transferFulfillmentOrderId;
        public String fulfilledFromLocationId;
        public String fulfilledToLocationId;
        public String transporter;
        public String deliveryDate;
        public List<CEL_cls_transferFulfillmentOrderLine> transferFulfillmentOrderLine;
    }

    public class CEL_cls_transferFulfillmentOrderLine {
        public String sku;
        public Integer quantity;
    }

    public class CEL_cls_fulfillmentTaxeLine{
        public String type;
        public Double amount;
    }

    public static CEL_WRP002_TalendExportFO_Request parse(String json) {
        return (CEL_WRP002_TalendExportFO_Request) System.JSON.deserialize(json, CEL_WRP002_TalendExportFO_Request.class);
    }
}