/**
 * @File Name          : CEL_WRP007_PaymentNotificationResp.apxc
 * @Description        : Body response from Adyen->SOM after capture
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 04-08-2023
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    04-08-2023     Quentin Debaudringhien      Initial Version
 **/
public with sharing class CEL_WRP007_PaymentNotificationResp {
    public String live; //true
    public List<cls_notificationItems> notificationItems;

    public class cls_notificationItems {
        public cls_NotificationRequestItem NotificationRequestItem;
    }
    public class cls_NotificationRequestItem {
        public cls_additionalData additionalData;
        public cls_amount amount;
        public String eventCode; //CAPTURE
        public String eventDate; //2023-08-04T09:05:24+02:00
        public String merchantAccountCode; //FRC01_CSC_FR_MOTO
        public String merchantReference; //00169000035L3p6AAC1691075028
        public String originalReference; //Z94KK22ZD3VMPPG2
        public String paymentMethod; //visa
        public String pspReference; //J4KQ3QDFGXMSC2C2
        public String reason; //
        public String success; //true
    }
    public class cls_additionalData {
        public String bookingDate; //2023-08-04T09:06:14Z
        public String checkoutSessionId; //CSA5078AAAC7E9130B
    }
    public class cls_amount {
        public String cel_currency; //EUR
        public Integer value; //23000
    }
    public static CEL_WRP007_PaymentNotificationResp parse(String json) {
        String JsonReplace = json.replace('"currency"', '"cel_currency"');
        return (CEL_WRP007_PaymentNotificationResp) System.JSON.deserialize(JsonReplace, CEL_WRP007_PaymentNotificationResp.class);
    }
}