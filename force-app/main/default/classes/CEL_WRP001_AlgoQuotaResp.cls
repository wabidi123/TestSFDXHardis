/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 14-01-2025
 * @last modified by  : Quentin Debauaudringhien
**/
public class CEL_WRP001_AlgoQuotaResp {
    public Integer id; // 199
    public String zoneCode; // "EUECO"
    public String zoneDescription; // "EUROPE ECOMMERCE"
    public String quotaName; // "Preorder - Campaign1"
    public String skuCode; // "2000J865C.07MR.40"
    public Integer maxQuota; // 50
    public Integer quotaConsumption; // 0


    public static CEL_WRP001_AlgoQuotaResp parse(String json){                
            return (CEL_WRP001_AlgoQuotaResp) System.JSON.deserialize(json, CEL_WRP001_AlgoQuotaResp.class);
    }

    // deserialize list json
    public static List<CEL_WRP001_AlgoQuotaResp> parseList(String json) {
        return (List<CEL_WRP001_AlgoQuotaResp>) System.JSON.deserialize(json, List<CEL_WRP001_AlgoQuotaResp>.class);
    }
}