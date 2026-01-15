/**
 * @File Name          : CEL_EM003_CybSourceReAutoriz.cls
 * @Description        :
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 31-01-2023
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    31/01/2023    Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_WRP004_CyberSourceReAuthResponse{
	public CEL_cls_links cel_c_links;
	public CEL_cls_clientReferenceInformation clientReferenceInformation;
	public CEL_cls_consumerAuthenticationInformation consumerAuthenticationInformation;
	public String id;	//6751063801196371404953
	public CEL_cls_orderInformation orderInformation;
	public CEL_cls_paymentAccountInformation paymentAccountInformation;
	public CEL_cls_paymentInformation paymentInformation;
	public CEL_cls_processorInformation processorInformation;
	public CEL_cls_riskInformation riskInformation;
	public String status;	//AUTHORIZED
	public String submitTimeUtc;	//2023-01-30T19:19:40Z
	class CEL_cls_links {
		public CEL_cls_authReversal authReversal;
		public CEL_cls_self self;
		public CEL_cls_capture capture;
	}
	class CEL_cls_authReversal {
		public String method;	//POST
		public String href;	///pts/v2/payments/6751063801196371404953/reversals
	}
	class CEL_cls_self {
		public String method;	//GET
		public String href;	///pts/v2/payments/6751063801196371404953
	}
	class CEL_cls_capture {
		public String method;	//POST
		public String href;	///pts/v2/payments/6751063801196371404953/captures
	}
	class CEL_cls_clientReferenceInformation {
		public String code;	//12345644TQDDSQFSDDGDFDGFHGFHHTHTHG
	}
	class CEL_cls_consumerAuthenticationInformation {
		public String token;	//Axj77wSTbfnUtoTkEmiZ/4hRHKwtXOICojlYWrnH0iGWQF60MmkmXoxXMZXQJybb86ltCcgk0TIA+yfO
	}
	class CEL_cls_orderInformation {
		public CEL_cls_amountDetails amountDetails;
	}
	class CEL_cls_amountDetails {
		public String authorizedAmount;	//520.00
		public String cel_currency;	//EUR
	}
	class CEL_cls_paymentAccountInformation {
		public CEL_cls_card card;
	}
	class CEL_cls_card {
		public String type;	//001
	}
	class CEL_cls_paymentInformation {
		public CEL_cls_tokenizedCard tokenizedCard;
		public String scheme;	//VISA CREDIT
		public CEL_cls_instrumentIdentifier instrumentIdentifier;
		public String bin;	//411111
		public String accountType;	//Visa Gold
		public CEL_cls_paymentInstrument paymentInstrument;
		public String issuer;	//Test Issuer Name 574
		public CEL_cls_card card;
		public CEL_cls_customer customer;
		public String binCountry;	//US
	}
	class CEL_cls_tokenizedCard {
		public String type;	//001
	}
	class CEL_cls_instrumentIdentifier {
		public String id;	//7030000000195091111
		public String state;	//ACTIVE
	}
	class CEL_cls_paymentInstrument {
		public String id;	//F37D077775429B4CE053AF598E0AD591
	}
	class CEL_cls_customer {
		public String id;	//6750892475846170204003
	}
	class CEL_cls_processorInformation {
		public String approvalCode;	//831000
		public String networkTransactionId;	//201506041511351
		public String transactionId;	//201506041511351
		public String responseCode;	//00
		public CEL_cls_avs avs;
	}
	class CEL_cls_avs {
		public String code;	//1
	}
	class CEL_cls_riskInformation {
		public String localTime;	//0:19:40
		public CEL_cls_score score;
		public CEL_cls_profile profile;
		public String casePriority;	//3
	}
	class CEL_cls_score {
		public String result;	//32
		public List<String> factorCodes;
		public String modelUsed;	//default
	}
	class CEL_cls_profile {
		public String earlyDecision;	//ACCEPT
	}
	public static CEL_WRP004_CyberSourceReAuthResponse parse(String json){
		return (CEL_WRP004_CyberSourceReAuthResponse) System.JSON.deserialize(json, CEL_WRP004_CyberSourceReAuthResponse.class);
	}

    /*
	static testMethod void testParse() {
		String json=		'{'+
		'    "_links": {'+
		'      "authReversal": {'+
		'        "method": "POST",'+
		'        "href": "/pts/v2/payments/6751063801196371404953/reversals"'+
		'      },'+
		'      "self": {'+
		'        "method": "GET",'+
		'        "href": "/pts/v2/payments/6751063801196371404953"'+
		'      },'+
		'      "capture": {'+
		'        "method": "POST",'+
		'        "href": "/pts/v2/payments/6751063801196371404953/captures"'+
		'      }'+
		'    },'+
		'    "clientReferenceInformation": {'+
		'      "code": "12345644TQDDSQFSDDGDFDGFHGFHHTHTHG"'+
		'    },'+
		'    "consumerAuthenticationInformation": {'+
		'      "token": "Axj77wSTbfnUtoTkEmiZ/4hRHKwtXOICojlYWrnH0iGWQF60MmkmXoxXMZXQJybb86ltCcgk0TIA+yfO"'+
		'    },'+
		'    "id": "6751063801196371404953",'+
		'    "orderInformation": {'+
		'      "amountDetails": {'+
		'        "authorizedAmount": "520.00",'+
		'        "currency": "EUR"'+
		'      }'+
		'    },'+
		'    "paymentAccountInformation": {'+
		'      "card": {'+
		'        "type": "001"'+
		'      }'+
		'    },'+
		'    "paymentInformation": {'+
		'      "tokenizedCard": {'+
		'        "type": "001"'+
		'      },'+
		'      "scheme": "VISA CREDIT",'+
		'      "instrumentIdentifier": {'+
		'        "id": "7030000000195091111",'+
		'        "state": "ACTIVE"'+
		'      },'+
		'      "bin": "411111",'+
		'      "accountType": "Visa Gold",'+
		'      "paymentInstrument": {'+
		'        "id": "F37D077775429B4CE053AF598E0AD591"'+
		'      },'+
		'      "issuer": "Test Issuer Name 574",'+
		'      "card": {'+
		'        "type": "001"'+
		'      },'+
		'      "customer": {'+
		'        "id": "6750892475846170204003"'+
		'      },'+
		'      "binCountry": "US"'+
		'    },'+
		'    "processorInformation": {'+
		'      "approvalCode": "831000",'+
		'      "networkTransactionId": "201506041511351",'+
		'      "transactionId": "201506041511351",'+
		'      "responseCode": "00",'+
		'      "avs": {'+
		'        "code": "1"'+
		'      }'+
		'    },'+
		'    "riskInformation": {'+
		'      "localTime": "0:19:40",'+
		'      "score": {'+
		'        "result": "32",'+
		'        "factorCodes": ['+
		'          "B",'+
		'          "G"'+
		'        ],'+
		'        "modelUsed": "default"'+
		'      },'+
		'      "profile": {'+
		'        "earlyDecision": "ACCEPT"'+
		'      },'+
		'      "casePriority": "3"'+
		'    },'+
		'    "status": "AUTHORIZED",'+
		'    "submitTimeUtc": "2023-01-30T19:19:40Z"'+
		'  }';
		CEL_WRP004_CyberSourceReAuthResponse obj = parse(json);
		System.assert(obj != null);
	}*/



}