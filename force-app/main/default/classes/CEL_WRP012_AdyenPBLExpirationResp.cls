/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 26-01-2024
 * @last modified by  : Quentin Debauaudringhien
**/
public class CEL_WRP012_AdyenPBLExpirationResp {
    public cls_amount amount;
	public String countryCode;	//NL
	public String expiresAt;	//2021-04-08T14:06:39Z
	public String merchantAccount;	//YOUR_MERCHANT_ACCOUNT
	public String reference;	//shopper-reference-ekvL83
	public String shopperLocale;	//hu-HU
	public String shopperReference;	//shopper-reference-LZfdWZ
	public String status;	//expired
	public String url;	//https://test.adyen.link/PL61C53A8B97E6915A
	public String id;	//PL61C53A8B97E6915A
	class cls_amount {
		public String cel_currency;	//EUR
		public Integer value;	//8700
	}
	public static CEL_WRP012_AdyenPBLExpirationResp parse(String json){
        json = json.replace('"cel_currency"', '"currency"');
		return (CEL_WRP012_AdyenPBLExpirationResp) System.JSON.deserialize(json, CEL_WRP012_AdyenPBLExpirationResp.class);
	}
}