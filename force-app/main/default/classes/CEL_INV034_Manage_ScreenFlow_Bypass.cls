public with sharing class CEL_INV034_Manage_ScreenFlow_Bypass {
    @InvocableMethod(label='Update Custom Setting for Current User' category='Custom Settings')
    public static void CEL_INV034_Manage_ScreenFlow_Bypass(List<ScreenFlowByPassInput> inputs) {
        Id currentUserId = inputs[0].UserId;
        Boolean status = inputs[0].BypassStatus;
        CEL_Screenflow_Bypass__c setting = CEL_Screenflow_Bypass__c.getInstance(currentUserId);
        if (String.isBlank(setting.cel_origin__c) && setting.cel_bypass_vr__c != status) {
            setting.cel_bypass_vr__c = status;
            upsert setting;
        }
    }

    public class ScreenFlowByPassInput {
        @InvocableVariable
        public String UserId;

        @InvocableVariable
        public Boolean BypassStatus;
    }
}