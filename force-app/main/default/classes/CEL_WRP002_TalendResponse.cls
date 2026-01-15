/**
 * @File Name          : CEL_WRP002_TalendResponse.apxc
 * @Description        : Body constructor for Talend->SOM
 * @Author             : Salma HISTANE
 * @Group              :
 * @Last Modified By   : Salma HISTANE
 * @Last Modified On   : 09-12-2022
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    09-12-2022     Salma HISTANE       Initial Version
 **/
public with sharing class CEL_WRP002_TalendResponse {
    
        public String nbr;    //112196
        public String stump;    //CNW01
        public String type;    //CustomerOrder
        public String numberDeposit;    //112
        public String stumpDeposit;    //CN034
        
             public static CEL_WRP002_TalendResponse parse(String json){
                String JsonReplace = json.replace('"number"', '"nbr"');
            return (CEL_WRP002_TalendResponse) System.JSON.deserialize(JsonReplace, CEL_WRP002_TalendResponse.class);
        }
    
}