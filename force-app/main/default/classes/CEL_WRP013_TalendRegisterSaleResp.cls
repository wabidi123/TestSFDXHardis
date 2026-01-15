/**
 * @description       : Body response of Sale registration Talend -> SOM
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 06-02-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   06-02-2024   Ismail Mallek   Initial Version
 **/
public with sharing class CEL_WRP013_TalendRegisterSaleResp {
    public String cel_number;
    public String stump;
    public String type;

    public static CEL_WRP013_TalendRegisterSaleResp parse(String json) {
        json = json.replace('"number"', '"cel_number"');
        return (CEL_WRP013_TalendRegisterSaleResp) System.JSON.deserialize(json, CEL_WRP013_TalendRegisterSaleResp.class);
    }
}