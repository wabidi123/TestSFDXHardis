/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 10-10-2024
 * @last modified by  : Quentin Debauaudringhien
**/
public class CEL_INV023_GetMetaEmail {
    @InvocableMethod(
        label='CALLOUT_TALEND: Get full meta for emailtracking'
        description='get full meta for email tracking depending saleschannel/template'
    )
    public static List<CEL_OMS_transactional_email__mdt> getMetaEmailTracking(List<CEL_FlowGetMetaEmailInput> getMetaEmailParams) {
        // CEL_FlowGetMetaEmailInput param = getMetaEmailParams.get(0);
        List<CEL_OMS_transactional_email__mdt> results = new List<CEL_OMS_transactional_email__mdt>();        
        try {
            for (CEL_FlowGetMetaEmailInput param : getMetaEmailParams) {
                CEL_OMS_transactional_email__mdt metaEmailTracking = CEL_OMS_Utils.getMetaForTemplate(param.templateType, param.salesChannel);
                results.add(metaEmailTracking);      
            }
        } catch (Exception e) {
            Nebula.Logger.error('Get full metadata for emailtracking - Message : ' + e.getMessage());
            Nebula.Logger.error('Get full metadata for emailtracking - StackTrace : ' + e.getStackTraceString());
            while (results.size() < getMetaEmailParams.size()) {
                results.add(null);
            }
        }
        Nebula.Logger.saveLog();
        return results;
    }
    

    //input details that comes to apex from flow
    //input details that comes to apex from flow
    public class CEL_FlowGetMetaEmailInput {
        @InvocableVariable
        public String saleschannel;

        @InvocableVariable
        public String templateType;
    }
}