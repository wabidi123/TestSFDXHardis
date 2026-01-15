/**
 * @File Name          : CEL_WRP006_CybersourceTransactionResp.apxc
 * @Description        : Body response from CyberSource->SOM for transaction details
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 06-07-2023
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    06-07-2023     Quentin Debaudringhien      Initial Version
 **/
public with sharing class CEL_WRP006_CybersourceTransactionResp { 
	public String id;	//6872661945966397104002
	public String rootId;	//6872631223336469304953
	public String reconciliationId;	//6132395914
	public String submitTimeUTC;	//2023-06-20T13:03:14Z
	public String merchantId;	//celine_ecommerce_fr
	public cls_applicationInformation applicationInformation;
	public cls_buyerInformation buyerInformation;
	public cls_clientReferenceInformation clientReferenceInformation;
	public cls_consumerAuthenticationInformation consumerAuthenticationInformation;
	public cls_deviceInformation deviceInformation;
	public cls_errorInformation errorInformation;
	public cls_installmentInformation installmentInformation;
	public cls_fraudMarkingInformation fraudMarkingInformation;
	public cls_merchantInformation merchantInformation;
	public cls_orderInformation orderInformation;
	public cls_paymentInformation paymentInformation;
	public cls_paymentInsightsInformation paymentInsightsInformation;
	public cls_payoutInformation payoutInformation;
	public cls_payoutOptions payoutOptions;
	public cls_processingInformation processingInformation;
	public cls_processorInformation processorInformation;
	public cls_pointOfSaleInformation pointOfSaleInformation;
	public cls_riskInformation riskInformation;
	public cls_recipientInformation recipientInformation;
	public cls_senderInformation senderInformation;
	public cls_tokenInformation tokenInformation;
	public cls_links cel_links;
	public class cls_applicationInformation {
		public String status;	//PENDING
		public Integer reasonCode;	//100
		public List<cls_applications> applications;
	}
	public class cls_applications {
		public String name;	//ics_bill
		public String status;	//PENDING
		public String reasonCode;	//100
		public String rCode;	//1
		public String rFlag;	//SOK
		public String reconciliationId;	//6132395914
		public String rMessage;	//Request was processed successfully.
		public Integer returnCode;	//1260000
	}
	public class cls_buyerInformation {
	}
	public class cls_clientReferenceInformation {
		public String code;	//TC50171_3
		public String applicationName;	//EBC2 FOLLOWONS
		public String applicationVersion;	//1.0
		public String applicationUser;	//quentind
		public cls_partner partner;
	}
	public class cls_partner {
	}
	public class cls_consumerAuthenticationInformation {
		public cls_strongAuthentication strongAuthentication;
	}
	public class cls_strongAuthentication {
	}
	public class cls_deviceInformation {
	}
	public class cls_errorInformation {
		public String message;	//Request was processed successfully.
	}
	public class cls_installmentInformation {
	}
	public class cls_fraudMarkingInformation {
	}
	public class cls_merchantInformation {
		public cls_merchantDescriptor merchantDescriptor;
	}
	public class cls_merchantDescriptor {
		public String name;	//celine_ecommerce_fr
	}
	public class cls_orderInformation {
		public cls_billTo billTo;
		public cls_shipTo shipTo;
		public cls_amountDetails amountDetails;
		public cls_shippingDetails shippingDetails;
		public cls_invoiceDetails invoiceDetails;
		public List<cls_lineItems> lineItems;
	}
	public class cls_billTo {
		public String firstName;	//JOHN
		public String lastName;	//DOE
		public String address1;	//1 Market St
		public String locality;	//san francisco
		public String administrativeArea;	//CA
		public String postalCode;	//94105
		public String email;	//test@cybs.com
		public String country;	//US
		public String phoneNumber;	//4158880000
	}
	public class cls_shipTo {
	}
	public class cls_amountDetails {
		public String totalAmount;	//1500
		public String celcurrency;	//EUR
		public String taxAmount;	//0
		public String authorizedAmount;	//1500
	}
	public class cls_shippingDetails {
	}
	public class cls_invoiceDetails {
	}
	public class cls_lineItems {
		public String productCode;	//default
		public Integer taxAmount;	//0
		public Integer quantity;	//1
		public Integer unitPrice;	//1500
		public String fulfillmentType;	//P 
	}
	public class cls_paymentInformation {
		public cls_customer customer;
		public cls_paymentType paymentType;
		public cls_card card;
		public cls_invoice invoice;
		public cls_accountFeatures accountFeatures;
		public cls_fluidData fluidData;
		public cls_issuerInformation issuerInformation;
		public cls_paymentAccountInformation paymentAccountInformation;
	}
	public class cls_customer {
	}
	public class cls_paymentInstrument {
	}
	public class cls_instrumentIdentifier {
	}
	public class cls_shippingAddress {
	}
	public class cls_paymentType {
		public String name;	//opdfde
		public String type;	//credit card
		public String method;	//VI
	}
	public class cls_card {
		public String suffix;	//1111
		public String expirationMonth;	//12
		public String expirationYear;	//31  
		public String type;	//001
	}
	public class cls_invoice {
	}
	public class cls_accountFeatures {
	}
	public class cls_fluidData {
	}
	public class cls_issuerInformation {
	}
	public class cls_paymentAccountInformation {
	}
	public class cls_features {
	}
	public class cls_network {
	}
	public class cls_paymentInsightsInformation {
		public cls_responseInsights responseInsights;
		public cls_ruleResults ruleResults;
	}
	public class cls_responseInsights {
	}
	public class cls_ruleResults {
	}
	public class cls_payoutInformation {
		public cls_pushFunds pushFunds;
		public cls_pullFunds pullFunds;
	}
	public class cls_pushFunds {
	}
	public class cls_pullFunds {
	}
	class cls_payoutOptions {
	}
	public class cls_processingInformation {
		public String paymentSolution;	//Visa
		public String commerceIndicator;	//7
		public String commerceIndicatorLabel;	//internet
		public cls_authorizationOptions authorizationOptions;
		public cls_bankTransferOptions bankTransferOptions;
		public cls_japanPaymentOptions japanPaymentOptions;
		public cls_fundingOptions fundingOptions;
		public String ecommerceIndicator;	//7
	}
	public class cls_authorizationOptions {
		public String authType;	//O
		public cls_initiator initiator;
	}
	public class cls_initiator {
		public cls_merchantInitiatedTransaction merchantInitiatedTransaction;
	}
	public class cls_merchantInitiatedTransaction {
	}
	public class cls_bankTransferOptions {
	}
	public class cls_japanPaymentOptions {
	}
	public class cls_fundingOptions {
		public boolean firstRecurringPayment;
	}
	public class cls_processorInformation {
		public cls_processor processor;
		public String approvalCode;	//831000
		public cls_avs avs;
		public cls_cardVerification cardVerification;
		public cls_achVerification achVerification;
		public cls_electronicVerificationResults electronicVerificationResults;
		public String eventStatus;	//Pending
	}
	public class cls_processor {
		public String name;	//opdfde
	}
	public class cls_avs {
		public String code;	//1
		public String codeRaw;	// 
	}
	public class cls_cardVerification {
	}
	public class cls_achVerification {
	}
	public class cls_electronicVerificationResults {
	}
	public class cls_pointOfSaleInformation {
		public String terminalId;	//CYBS0001
	}
	public class cls_riskInformation {
		public cls_score score;
	}
	public class cls_score {
	}
	public class cls_recipientInformation {
	}
	public class cls_senderInformation {
		public cls_paymentInformation paymentInformation;
	}
	public class cls_tokenInformation {
	}
	public class cls_links {
		public cls_self self;
		public List<cls_relatedTransactions> relatedTransactions;
	}
	public class cls_self {
		public String href;	//https://apitest.cybersource.com/tss/v2/transactions/6872661945966397104002
		public String method;	//GET
	}
	public class cls_relatedTransactions {
		public String href;	//https://apitest.cybersource.com/tss/v2/transactions/6872631223336469304953
		public String method;	//GET
	}	

    public static CEL_WRP006_CybersourceTransactionResp parse(String json){
		return (CEL_WRP006_CybersourceTransactionResp) System.JSON.deserialize(json, CEL_WRP006_CybersourceTransactionResp.class);
	}
}