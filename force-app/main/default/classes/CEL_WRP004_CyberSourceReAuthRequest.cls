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
public with sharing class CEL_WRP004_CyberSourceReAuthRequest{
	public CEL_cls_clientReferenceInformation clientReferenceInformation;
	public CEL_cls_processingInformation processingInformation;
	public CEL_cls_paymentInformation paymentInformation;
	public CEL_cls_orderInformation orderInformation;
	public class CEL_cls_clientReferenceInformation {
		public String code;	//12345644TQDDSQFSDDGDFDGFHGFHHTHTHG
	}
	public class CEL_cls_processingInformation {
		public CEL_cls_authorizationOptions authorizationOptions;
	}
	public class CEL_cls_authorizationOptions {
		public CEL_cls_initiator initiator;
	}
	public class CEL_cls_initiator {
		public String type;	//merchant
		public boolean storedCredentialUsed;
		public CEL_cls_merchantInitiatedTransaction merchantInitiatedTransaction;
	}
	public class CEL_cls_merchantInitiatedTransaction {
		public String reason;	//3
		public String previousTransactionId;	//201506041511351
	}
	public class CEL_cls_paymentInformation {
		public CEL_cls_customer customer;
	}
	public class CEL_cls_customer {
		public String id;	//6750892475846170204003
	}
	public class CEL_cls_orderInformation {
		public CEL_cls_amountDetails amountDetails;
	}
	public class CEL_cls_amountDetails {
		public String totalAmount;	//520.00
		public String cel_currency;	//EUR
	}
	public static CEL_WRP004_CyberSourceReAuthRequest parse(String json){
		return (CEL_WRP004_CyberSourceReAuthRequest) System.JSON.deserialize(json, CEL_WRP004_CyberSourceReAuthRequest.class);
	}

    /*
	static testMethod void testParse() {
		String json=		'{'+
		'    "clientReferenceInformation": {'+
		'      "code": "12345644TQDDSQFSDDGDFDGFHGFHHTHTHG"'+
		'    },'+
		'    "processingInformation": {'+
		'      "authorizationOptions": {'+
		'        "initiator": {'+
		'          "type": "merchant",'+
		'          "storedCredentialUsed": true,'+
		'          "merchantInitiatedTransaction": {'+
		'            "reason": "3",'+
		'            "previousTransactionId": "201506041511351"'+
		'          }'+
		'        }'+
		'      }'+
		'    },'+
		'    "paymentInformation": {'+
		'      "customer": {'+
		'        "id": "6750892475846170204003"'+
		'      }'+
		'    },'+
		'    "orderInformation": {'+
		'      "amountDetails": {'+
		'        "totalAmount": "520.00",'+
		'        "currency": "EUR"'+
		'      }'+
		'    }'+
		'  }';
		CEL_WRP004_CyberSourceReAuthRequest obj = parse(json);
		System.assert(obj != null);
	}*/

}