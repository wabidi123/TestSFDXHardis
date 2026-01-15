/**
 * @description       : Body rquest for Sale registration SOM -> Talend
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 28-08-2025
 * @last modified by  : Ahmed  Jouini
 * Ticket : CELOMS-1843 [SOM x SEAMLESS][CA] Sales creation adaptation
 * Ticket : CELOMS-2095 [NOVA] [SalesCreation] Interface update to add Adyen Merchant Ref
 **/
public with sharing class CEL_WRP013_TalendRegisterSaleReq {
    public String customerId;
    public String cel_currency;
    public String saleId;
    public String salesPersonId;
    public String storeId;
    public String country;
    public String paymentJourney;
    public String merchantReference;
    public String externalSaleReference;
    public Boolean sendSale;
    public cls_customerAddress customerAddress;
    public List<cls_saleLine> saleLine;
    public List<cls_salePayment> salePayment;

    public class cls_customerAddress {
        public String zipCode;
        public String countryId;
        public String title;
        public String firstName;
        public String lastName;
        public String state;
        public String city;
        public String street;
    }

    public class cls_saleLine {
        public String productName;
        public Double adjustmentAmount;
        public String promotionId;
        public String barCode;
        public Double unitPrice;
        public Double grossUnitPrice;
        public Double totalAdjustmentAmount;
        public Double totalAdjustmentAmountwithTax;
        public Decimal quantity;
        public Double totalTaxAmount;
        public Double totalTaxPrice;
        public String taxClassId;
        public List<cls_saleTaxeLines> saleTaxeLines;
    }
    public class cls_saleTaxeLines {
        public Double amount;
        public String type;//cel_tax_type
        public Double taxRate;//Rate
    }

    public class cls_salePayment {
        public Double amount;
        public String methodName;
        public String cardType;
        public String authorizationNumber;
    }

    public static CEL_WRP013_TalendRegisterSaleReq parse(String json) {
        return (CEL_WRP013_TalendRegisterSaleReq) System.JSON.deserialize(json, CEL_WRP013_TalendRegisterSaleReq.class);
    }

    public static String parseSerialize(CEL_WRP013_TalendRegisterSaleReq registerSaleRequestWR) {
        String jsonBody = JSON.serialize(registerSaleRequestWR, true);
        jsonBody = jsonBody.replace('"cel_currency"', '"currency"');
        return jsonBody;
    }
}