/**
 * @File Name          : CEL_WRP004_AdyenAuthReversalResp.apxc
 * @Description        : 
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 05/06/2023
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    05/06/2023     Quentin Debaudringhien         Initial Version
 **/
public class CEL_WRP005_AdyenAuthReversalRsp {	
	
	public String pspReference;	//J44XPXT7TGNG5S82
	public String response;	//[cancel-received]
	

	public static CEL_WRP005_AdyenAuthReversalRsp parse(String json){
		return (CEL_WRP005_AdyenAuthReversalRsp) System.JSON.deserialize(json, CEL_WRP005_AdyenAuthReversalRsp.class);
	}
	    
}