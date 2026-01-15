public class CEL_Constants {

    /**
	 * PROFILES
	 */
    public static final String PROFILE_ADMIN = 'System Administrator';
    public static final String PROFILE_API_INTEGRATION_USER = 'API Integration User';
    public static final String PROFILE_SALES_ASSOCIATE = 'Sales Associate';
    public static final String PROFILE_CSC = 'CSC';
    /**
	 * PERMISSION SET
	 */
    public static final String PERMISSION_ADMIN = 'Admin';
    public static final String PERMISSION_API_INTEGRATION = 'API_Integration_User';
    public static final String PERMISSION_SALES_ASSOCIATE = 'Sales_Associate';
    /**
     * Profiles Ids
     */
    public static ID apiIntegrationUserProfileId = [SELECT Id FROM profile WHERE Name = :PROFILE_API_INTEGRATION_USER LIMIT 1]?.Id;
    public static ID cscProfileID = [SELECT Id FROM profile WHERE Name = :PROFILE_CSC LIMIT 1]?.Id;
    /**
     * Email tracking template for DUE feedback
     */
    public static final String TEMPLATE_DUE_AFTER_SALES = 'TEMPLATE_DUE_AFTER_SALES';
    public static final String TEMPLATE_DUE_RETAIL = 'TEMPLATE_DUE_RETAIL';
    public static final String TEMPLATE_DUE_PROSPECT = 'TEMPLATE_DUE_PROSPECT';
    public static final String TEMPLATE_DUE_REMOTE_PURCHASE = 'TEMPLATE_DUE_REMOTE_PURCHASE';

    public static ID peronAccountRtID= Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
    public static ID storeRtID= Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Store').getRecordTypeId();
    public static ID slavePersonAccountRtID= Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Slave').getRecordTypeId();
   	public static ID caseCaseRtID = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('cel_ccare').getRecordTypeId();
  	public static ID caseClaimRtID = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('cel_ccare').getRecordTypeId();
    public static ID caseCCareID = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('cel_ccare').getRecordTypeId();
    public static ID caseCSCId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('CEL_claim_case').getRecordTypeId();
    public static ID TaskCCareID = Schema.SObjectType.task.getRecordTypeInfosByDeveloperName().get('cel_task_ccare').getRecordTypeId();
    public static ID TaskClientelingID = Schema.SObjectType.task.getRecordTypeInfosByDeveloperName().get('cel_clienteling_task').getRecordTypeId();
    public static ID WishlistBISRecordTypeID = Schema.SObjectType.cel_wishlist__c.getRecordTypeInfosByDeveloperName().get('cel_tracking_list_wishlist').getRecordTypeId();
    public static ID WishlistLineBISRecordTypeID = Schema.SObjectType.cel_wishlist_line__c.getRecordTypeInfosByDeveloperName().get('cel_tracking_list_wishlist_line').getRecordTypeId();
    public static ID EmailAfterSalesID = Schema.SObjectType.cel_email_tracking__c.getRecordTypeInfosByDeveloperName().get('CEL_EMAIL_AFTER_SALES').getRecordTypeId();
    public static ID EmailTrackingDUERecordType = Schema.SObjectType.cel_email_tracking__c.getRecordTypeInfosByDeveloperName().get('CEL_EMAIL_DUE').getRecordTypeId();
    public static ID OmsEmailTrackingRecordTypeId = Schema.SObjectType.cel_email_tracking__c.getRecordTypeInfosByDeveloperName().get('CEL_EMAIL_OMS').getRecordTypeId();
    public static ID salesMovementRtID = Schema.SObjectType.cel_Transaction__c.getRecordTypeInfosByDeveloperName().get('cel_sales_movement').getRecordTypeId();
    public static ID transcoTitleRtID = Schema.SObjectType.cel_transcodification__c.getRecordTypeInfosByDeveloperName().get('cel_title').getRecordTypeId();
    public static ID transcoAreaRtID = Schema.SObjectType.cel_transcodification__c.getRecordTypeInfosByDeveloperName().get('Area').getRecordTypeId();
    public static ID transcoCountryRtID = Schema.SObjectType.cel_transcodification__c.getRecordTypeInfosByDeveloperName().get('Country').getRecordTypeId();
    public static ID transcoRegionRtID = Schema.SObjectType.cel_transcodification__c.getRecordTypeInfosByDeveloperName().get('Region').getRecordTypeId();
    public static ID dueAfterSalesRecordTypeId = Schema.SObjectType.due__Diduenjoy_Feedback__c.getRecordTypeInfosByDeveloperName().get('CEL_VOC_After_Sales').getRecordTypeId();
    public static ID dueRetailRecordTypeId = Schema.SObjectType.due__Diduenjoy_Feedback__c.getRecordTypeInfosByDeveloperName().get('CEL_VOC_Retail').getRecordTypeId();
    public static ID WishlistPreOrderRecordTypeID = Schema.SObjectType.cel_wishlist__c.getRecordTypeInfosByDeveloperName().get('cel_pre_order_wishlist').getRecordTypeId();

    public static String gdprReportCustomerCard = CEL_CustomSettingsMgr.self().getGdprReportCustomerCard() == null ? '' : CEL_CustomSettingsMgr.self().getGdprReportCustomerCard();
    public static String gdprReportTransaction = CEL_CustomSettingsMgr.self().getGdprReportTransaction() == null ? '' : CEL_CustomSettingsMgr.self().getGdprReportTransaction();
    public static String gdprReportCampaign = CEL_CustomSettingsMgr.self().getGdprReportCampaign() == null ? '' : CEL_CustomSettingsMgr.self().getGdprReportCampaign();
    public static String gdprReportCase = CEL_CustomSettingsMgr.self().getGdprReportCase() == null ? '' : CEL_CustomSettingsMgr.self().getGdprReportCase();

    public static String campaignReportIdAction = CEL_CustomSettingsMgr.self().getReportCampaignIdAction() == null ? '' : CEL_CustomSettingsMgr.self().getReportCampaignIdAction();
    public static String campaignReportIdMembers = CEL_CustomSettingsMgr.self().getReportCampaignIdMembers() == null ? '' : CEL_CustomSettingsMgr.self().getReportCampaignIdMembers();
    public static String campaignReportIdTransactions = CEL_CustomSettingsMgr.self().getReportCampaignIdTransactions() == null ? '' : CEL_CustomSettingsMgr.self().getReportCampaignIdTransactions();
    public static String campaignReportIdLines = CEL_CustomSettingsMgr.self().getReportCampaignIdLines() == null ? '' : CEL_CustomSettingsMgr.self().getReportCampaignIdLines();
    public static Set<String> taskOpenStatuses = CEL_CustomSettingsMgr.self().getTaskOpenStatuses() == null ? new Set<String>() : CEL_CustomSettingsMgr.self().getTaskOpenStatuses();

    public static String campaignParentRecordType = Schema.SObjectType.Campaign.getRecordTypeInfosByDeveloperName().get('ParentAction').getRecordTypeId();
    public static String campaignEnfantRecordType = Schema.SObjectType.Campaign.getRecordTypeInfosByDeveloperName().get('ChildAction').getRecordTypeId();
    public static String storeRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Store').getRecordTypeId();
    public static String cscRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('CSC').getRecordTypeId();
    public static String whRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Wholesaler').getRecordTypeId();
    public static String RCRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('cel_C_CARE_repair_center').getRecordTypeId();

	public static String salesVocRecordType = Schema.SObjectType.cel_VOC_Feedback__c.getRecordTypeInfosByDeveloperName().get('CEL_VOC_Feedback_SALES').getRecordTypeId();
    public static String cscVocRecordType = Schema.SObjectType.cel_VOC_Feedback__c.getRecordTypeInfosByDeveloperName().get('CEL_VOC_Feedback_CSC').getRecordTypeId();
    public static final String DTS_MONITORING_EMAIL = 'DTS_Monitoring_Email' ;
    public static final String AFTERSALES_MONITORING_EMAIL = 'AFTERSALES_MONITORING_EMAIL' ;
    public static final String OMS_MONITORING_EMAIL = 'OMS_MONITORING_EMAIL' ;
    public static final String DUE_MONITORING_EMAIL = 'DUE_MONITORING_EMAIL' ;
    public static final String emailTrackingNamedCredentiel = 'callout:email_tracking';
    public static final String patchFeedbackNamedCredentiel = 'callout:due_patch_feedback';
    public static final String dueGenerateFeedbackNamedCredentiel = 'callout:due_generate_feedbackId';
    public static final String H_TEMPLATE_ITEM_READY_STORE = 'H_TEMPLATE_ITEM_READY_STORE';


    public static Map<String, String> storeStatus = new Map<String, String>{
        'Open' => 'Open',
        'Future' => 'Future',
        'Closed' => 'Closed'
    };

    public static Map<String, String> consentPurpose = new Map<String, String>{
        'CCM' => 'CCM',
        'CRM' => 'CRM',
        'ASM' => 'ASM'
    };

    public static Map<String, String> consentType = new Map<String, String>{
        'Transaction' => 'Transaction',
        'Claim' => 'Claim',
        'Case' => 'Case'
    };

    public static Map<String, String> consentStatus = new Map<String, String>{
        'ON' => 'true',
        'OFF' => 'false'
    };

    public static Map<String, String> accountModificationFrom = new Map<String, String>{
        'RCU' => 'RCU',
        'IndividualTrigger' => 'IndividualTrigger'
    };

    public static Map<String, String> levelsCampaign = new Map<String, String>{
        'Level_1' => '1',
        'Level_2' => '2',
        'Level_3' => '3',
        'Level_4' => '4'
    };

    public static Map<String, String> namePicklistCampaign = new Map<String, String>{
        'Picklist_Region' => 'Region',
        'Picklist_Country' => 'Country',
        'Picklist_Store' => 'Store'
    };

    public static String typeAccountKey = 'CLI';

    public static String regionNameALL = 'ALL';

    public static Map<String, String> taskStatus = CEL_Utils.getFieldValuesMap(Task.Status.getDescribe(),null);

    public static Map<String, String> taskTypes = CEL_Utils.getFieldValuesMap(Task.Type.getDescribe(),null);

    public static Map<String, String> taskSubjects = CEL_Utils.getFieldValuesMap(Task.Subject.getDescribe(),null);

    public static Map<String, String> activityClosureTypes = CEL_Utils.getFieldValuesMap(Task.cel_Activity_Closure_Reason__c.getDescribe(),null);

    public static Map<String, String> activityStatus = CEL_Utils.getFieldValuesMap(Task.cel_Activity_Status__c.getDescribe(),null);

    public static Map<String, String> taskStatusMap = new Map<String, String>{
        'Open_Status' => 'Open',
        'Closed_Status' => 'Closed'
    };

    public static Map<String, Integer> segmentationMap = new Map<String, Integer>{
                    'ELITE'     => 1,
                    'VVIC'      => 2,
                    'VIC'       => 3,
                    'PREREP'    => 4,
                    'FASHR'     => 5,
                    'COREREP'   => 6,
                    'CRUSHER'   => 7,
                    'FASHC'     => 8,
                    'BAGLR'     => 9,
                    'DREAMER'   => 10,
                    'EXPLORER'  => 11,
                    'SLEEPY'    => 12,
                    'ASLEEP'    => 13,
                    'PR'        => 14
    };

    public static Map <String,Account> getRCByCodeRC (){
        list<Account> RepairCenters = new List <Account>();
        Map <String,Account> allRepairCenter = new Map <String,Account>();
        String RCRecordType = CEL_Constants.RCRecordType;

        RepairCenters = [SELECT Id,
                           cel_ext_store_id__c,
                           RecordTypeId
                           FROM Account
                           WHERE RecordTypeId =: RCRecordType
						];

 		for(Account aAccount : RepairCenters) {
            if(aAccount.cel_ext_store_id__c != null) {
                allRepairCenter.put(aAccount.cel_ext_store_id__c,aAccount);

            }
        }
        return allRepairCenter ;
    }

}