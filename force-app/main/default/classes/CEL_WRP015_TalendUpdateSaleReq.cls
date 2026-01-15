/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 26-03-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   26-03-2024   Ismail Mallek   Initial Version
 **/

public with sharing class CEL_WRP015_TalendUpdateSaleReq {
    public String saleNumber;
    public String saleStump;
    public String saleExternalReference;

    public static CEL_WRP015_TalendUpdateSaleReq parse(String json) {
        return (CEL_WRP015_TalendUpdateSaleReq) System.JSON.deserialize(json, CEL_WRP015_TalendUpdateSaleReq.class);
    }

    public static String parseSerialize(CEL_WRP015_TalendUpdateSaleReq updateSaleRequestWR) {
        return JSON.serialize(updateSaleRequestWR, true);
    }
}