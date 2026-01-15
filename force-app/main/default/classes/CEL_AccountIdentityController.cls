public with sharing class CEL_AccountIdentityController {
    /**
     * getAvailableList: Return available lists for screen
     * @return {Map<String, List<Map<String, String>>>}
    */
    @AuraEnabled
    public static Map<String, List<Map<String, String>>> getAvailableList() {
        return new Map<String, List<Map<String, String>>> {
            'allCountries' => CEL_AccountMgr.getAvailableNationalityList(),
            'allTitles' => CEL_AccountMgr.getAvailableSalutationList(),
            'allSkipCalculation' => CEL_AccountMgr.getAvailableSkipCalculationList()
        };
    }
    
    /**
    * getFieldsAccess: return a map of fields with their access rights based on the profile logged
    * @return {Map<String, Boolean>}
    */
    @AuraEnabled
    public static Map<String, Boolean> getFieldsAccess() {
        Map<String, Boolean> mapp = new Map<String, Boolean>();
        boolean skipMainStoreSACalculation = false;
        mapp.put('title', CEL_Utils.hasFieldEditAccess('Account','Name'));
        mapp.put('birthdate', CEL_Utils.hasFieldEditAccess('Account','cel_birthdate_day__c'));
        mapp.put('firstname2', CEL_Utils.hasFieldEditAccess('Account','cel_firstname_2__c'));
        mapp.put('lastname2', CEL_Utils.hasFieldEditAccess('Account','cel_lastname_2__c'));
        mapp.put('customerCode', CEL_Utils.hasFieldEditAccess('Account','cel_ext_account_id__c'));
        mapp.put('passeportNumber', CEL_Utils.hasFieldEditAccess('Account','cel_passeport_number__c'));
        mapp.put('passeportExpirationDate', CEL_Utils.hasFieldEditAccess('Account','cel_passeport_expiry_date__c'));
        mapp.put('localCustomer', CEL_Utils.hasFieldEditAccess('Account','cel_customer_local_type__c'));
        mapp.put('nationality', CEL_Utils.hasFieldEditAccess('Account','cel_nationality__c'));
        mapp.put('clientIsCompany', CEL_Utils.hasFieldEditAccess('Account','cel_Client_Is_Company__c'));
        mapp.put('userKnowyourClient', CEL_Utils.hasFieldEditAccess('Account','cel_user_know_your_client__c'));
        mapp.put('gender', CEL_Utils.hasFieldEditAccess('Account','cel_Gender__c'));
       	mapp.put('flenisactive', CEL_Utils.hasFieldEditAccess('Account','cel_FLEN_Active__c'));
        mapp.put('flen', CEL_Utils.hasFieldEditAccess('Account','cel_FLEN__c'));
        mapp.put('IdCheck', CEL_Utils.hasFieldEditAccess('Account','cel_id_check__c'));
        mapp.put('mysteryShopper', CEL_Utils.hasFieldEditAccess('Account','cel_mystery_shopper__c'));
        mapp.put('CrossGroupConsent', CEL_Utils.hasFieldEditAccess('Account','cel_cross_group_consent__c'));
        mapp.put('knowyourclientsSAID', CEL_Utils.hasFieldEditAccess('Account','cel_know_your_client_SA_ID__c'));
        mapp.put('skipMainStoreSACalculation', CEL_Utils.hasFieldEditAccess('Account','cel_skip_main_store_main_SA_calculation__c'));
        if (FeatureManagement.checkPermission('cel_skip_main_store_SA_calculation') && CEL_Utils.hasFieldEditAccess('Account','cel_override_main_store_SA_calculation__c')){
            skipMainStoreSACalculation = true;
        }

        mapp.put('OverrideskipMainStoreSACalculation', skipMainStoreSACalculation);
        return mapp; 
    }
}