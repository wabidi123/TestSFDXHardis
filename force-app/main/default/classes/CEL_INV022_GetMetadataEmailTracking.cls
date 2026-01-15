/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 01-07-2024
 * @last modified by  : Quentin Debauaudringhien
 **/
public class CEL_INV022_GetMetadataEmailTracking {
    @InvocableMethod(
        label='CALLOUT_TALEND: Get right metadata for emailtracking'
        description='get right meta for email tracking depending saleschannel/country/template'
    )
    public static List<String> GetTemplateEmailTracking(List<CEL_FlowGetMetaEmailInput> getMetaEmailParams) {
        // CEL_FlowGetMetaEmailInput param = getMetaEmailParams.get(0);
        List<String> results = new List<String>();
        String result;
        try {
            for (CEL_FlowGetMetaEmailInput param : getMetaEmailParams) {
                CEL_OMS_transactional_email__mdt MetaEmailTracking = CEL_OMS_Utils.getMetaForTemplate(param.templateType, param.salesChannel);
                if (MetaEmailTracking == null) {
                    result = null;
                } else {
                    if (containsCountry(MetaEmailTracking, param.country) && MetaEmailTracking.cel_harmonized_email_template__c != null) {
                        result = MetaEmailTracking.cel_harmonized_email_template__c;
                    } else {
                        result = MetaEmailTracking.cel_email_template__c;
                    }
                }
                results.add(result);
            }
        } catch (Exception e) {
            Nebula.Logger.error('Get right metadata for emailtracking - Message : ' + e.getMessage());
            Nebula.Logger.error('Get right metadata for emailtracking - StackTrace : ' + e.getStackTraceString());
            while (results.size() < getMetaEmailParams.size()) {
                results.add(null);
            }
        }
        Nebula.Logger.saveLog();
        return results;
    }

    public static Boolean containsCountry(CEL_OMS_transactional_email__mdt metaEmailTracking, String country) {
        if (String.isNotBlank(metaEmailTracking.cel_rollouted_country__c)) {
            List<String> countryTab = metaEmailTracking.cel_rollouted_country__c.split(';');
            return countryTab.contains(country);
        } else {
            return false;
        }
    }

    //input details that comes to apex from flow
    //input details that comes to apex from flow
    public class CEL_FlowGetMetaEmailInput {
        @InvocableVariable
        public String saleschannel;

        @InvocableVariable
        public String templateType;

        @InvocableVariable
        public String country;
    }
}