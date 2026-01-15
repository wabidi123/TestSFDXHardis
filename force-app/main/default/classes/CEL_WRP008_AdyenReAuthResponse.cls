public class CEL_WRP008_AdyenReAuthResponse {
	
	public String pspReference;
	public String merchantReference;
	public String resultCode;

	public static CEL_WRP008_AdyenReAuthResponse parse(String json){
		return (CEL_WRP008_AdyenReAuthResponse) System.JSON.deserialize(json, CEL_WRP008_AdyenReAuthResponse.class);
	}
}