/**
 * @File Name          : CEL_SFMCSyncFlag_Helper.cls
 * @Description        : This Class is used to calculate SFMC Synchronization Flag
 * @Author             : Nouha MEJRI
 * @Group              : SFSC
 * @Last Modified By   : Nouha MEJRI
 * @Last Modified On   : 14-02-2023
 * @Jira                 :CELRCU-2439
 * @Confluence           :https://lvmh-celine.atlassian.net/wiki/spaces/SFMC/pages/2889318607/Spec+Contacts+Count+Management
 */

public class CEL_SFMCSyncFlag_Helper {
    //Check if all Conditions on cel_segmentation__c,PersonEmail,PersonDoNotCall,cel_optin_sms__c are satisfied
    public static Boolean FirstCheck(Account anAccount) {
        if (
            !System.Label.cel_sfmc_sync_best_segment.contains(';' + anAccount.cel_segmentation__c + ';') &&
            String.isBlank(anAccount.PersonEmail) &&
            !anAccount.PersonDoNotCall &&
            !anAccount.cel_optin_sms__c
        ) {
            return true;
        } else {
            return false;
        }
    }
     
    //CHECK if all Conditions on cel_segmentation__c,cel_segmentation_best__c,PersonEmail,PersonDoNotCall,cel_optin_sms__c are satisfied
    public static Boolean SecondCheck(Account anAccount) {
        if (
            (!String.isEmpty(anAccount.cel_segmentation__c) && System.Label.cel_sfmc_sync_segment.contains(';' + anAccount.cel_segmentation__c + ';')) &&
            !System.Label.cel_sfmc_sync_best_segment.contains(';' + anAccount.cel_segmentation_best__c + ';') &&
            String.isBlank(anAccount.PersonEmail) &&
            (anAccount.PersonDoNotCall || anAccount.cel_optin_sms__c) &&
            anAccount.cel_creation_date__c <= Date.Today().addYears(-2)
        ) {
            return true;
        } else {
            return false;
        }
    }

    public static void CalculateSFMCSyncFlag(Account anAccount) {
        Boolean FirstResult = FirstCheck(anAccount);
        Boolean SecondResult = SecondCheck(anAccount);

        if (anAccount.recordtypeid == CEL_Constants.peronAccountRtID) {
            if (anAccount.cel_last_tracking_line_creation_date__c >= Date.today().addDays(-35)  || anAccount.cel_sync_with_sfmc_exp_limit_date__c >= Date.today()) {
                anAccount.cel_is_sfmc_optin__pc = true;
                anAccount.cel_is_sfmc_optin__c = true;
            } else if (FirstResult || SecondResult) {
                anAccount.cel_is_sfmc_optin__pc = false;
                anAccount.cel_is_sfmc_optin__c = false;
            } else {
                anAccount.cel_is_sfmc_optin__pc = true;
                anAccount.cel_is_sfmc_optin__c = true;
            }
        } else if (anAccount.recordtypeid == CEL_Constants.storeRtID && anAccount.cel_store_status__c == 'Open') {
            anAccount.cel_is_sfmc_optin__c = true;
        }
    }
}