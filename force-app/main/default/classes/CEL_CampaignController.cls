public class CEL_CampaignController {
    
    /**
     * getCampaignDetails : get details of campaign
     * @param {String} campaignId
     * @return {Campaign} c
     */
    @AuraEnabled
    public static Campaign getCampaignDetails(Id CampaignId){
        return CEL_CampaignMgr.getCampaignDetails(CampaignId);
    }

    /**
     * getDetailAndMakeCalcul :
     * If Little Children : Make a fake update on a Members Status to refresh all calculs
     * If Campaign has children : Get details to his children and make sum make a fake update on a MembersStatus for the current campaign
     * @param {String} CampaignId
     */
    @AuraEnabled
    public static void getDetailAndMakeCalcul(String CampaignId){
        //Make map with Conversion rate
        Map<String, decimal> mapCurrentRate = new Map<String, decimal>();
        mapCurrentRate = CEL_DatedConversionRateMgr.getMapCurrentConversionRate();

        //Get recordType Campaign
        String recordTypeParent = CEL_Constants.campaignParentRecordType;
        String recordTypeEnfant = CEL_Constants.campaignEnfantRecordType;

        Campaign c = CEL_CampaignMgr.getCampaignParentWithChildren(CampaignId);
        if( c != null ){
            
            c = CEL_CampaignMgr.convertAmount(c, mapCurrentRate);
            update c;

            // Only if c is Active
            if(c.IsActive){
                // If c Is a Parent get his children to make calcul details Else make a fake update on CampaignMemberStatus
                if(c.ChildCampaigns != null && !c.ChildCampaigns.isEmpty()){
                    //Init campaigns list
                    List<Campaign> parents = new List<Campaign>();
                    List<Campaign> childrens = new List<Campaign>();
                    List<Campaign> littleChildrens = new List<Campaign>();

                    // c is All campaign
                    if(c.ParentId == null && c.RecordTypeId == recordTypeParent && c.cel_region_all__c){
                        //Get all parents
                        List<Campaign> allParents = CEL_CampaignMgr.getAllCampaignParent(c.Id);
                        parents.addAll(allParents);

                        //Get parents Id
                        Set<Id> parentIds = new Set<Id>();
                        for(Campaign cp : parents){
                            parentIds.add(cp.Id);
                        }

                        //Get all childrens
                        List<Campaign> childs = CEL_CampaignMgr.getAllCampaignChildren(parentIds);
                        childrens.addAll(childs);

                        //Get LittleChildren Id
                        Set<Id> childrenIds = new Set<Id>();
                        for(Campaign cc : childrens){
                            childrenIds.add(cc.Id);
                        }
                        List<Campaign> allLittleChildrens = CEL_CampaignMgr.getAllCampaignChildren(childrenIds);

                        //Fake update des Campaign Members Status
                        makeFakeUpdateCampaignMemberStatus(allLittleChildrens);

                        //Calcul child details with little children details
                        for(Campaign cc : childrens){
                            if(allLittleChildrens != null && !allLittleChildrens.isEmpty()){
                                calculAllDetailWithChildren(cc,allLittleChildrens,mapCurrentRate);
                            }
                        }
                        if(childrens != null && !childrens.isEmpty()){
                            update childrens;
                        }

                        //Calcul parent details with children details
                        for(Campaign cp : parents){
                            if(childrens != null && !childrens.isEmpty()){
                                calculAllDetailWithChildren(cp,childrens,mapCurrentRate);
                            }
                        }

                        //Calcul parent details with children details
                        if(parents != null && !parents.isEmpty()){
                            update parents;
                            calculAllDetailWithChildren(c,parents,mapCurrentRate);
                        }
                        update c;
                    }
                    // c is a Parent
                    else if(c.RecordTypeId == recordTypeParent && !c.cel_region_all__c){
                        //Get all childrens
                        List<Campaign> childs = CEL_CampaignMgr.getAllCampaignParent(c.Id);
                        childrens.addAll(childs);

                        //Get LittleChildren Id
                        Set<Id> childrenIds = new Set<Id>();
                        for(Campaign cc : childrens){
                            childrenIds.add(cc.Id);
                        }
                        List<Campaign> allLittleChildrens = CEL_CampaignMgr.getAllCampaignChildren(childrenIds);

                        //Fake update des Campaign Members Status
                        makeFakeUpdateCampaignMemberStatus(allLittleChildrens);

                        //Calcul child details with little children details
                        for(Campaign cc : childrens){
                            if(allLittleChildrens != null && !allLittleChildrens.isEmpty()){
                                calculAllDetailWithChildren(cc,allLittleChildrens,mapCurrentRate);
                            }
                        }
                        if(childrens != null && !childrens.isEmpty()){
                            update childrens;
                        }

                        //Calcul parent details with children details
                        calculAllDetailWithChildren(c,childrens,mapCurrentRate);
                        update c;
                    }
                    // c is Children
                    else if(c.RecordTypeId == recordTypeEnfant){
                        childrens.add(c);
                        littleChildrens.addAll(c.ChildCampaigns);

                        //Fake update des Campaign Members Status
                        makeFakeUpdateCampaignMemberStatus(littleChildrens);
                        //Calcul details with children details
                        calculAllDetailWithChildren(c,c.ChildCampaigns, mapCurrentRate);
                        update c;
                    }
                }
                // If c is a Little Children make a fake update of his first CampaignMemberStatus to refresh calcul
                else{
                    List<Campaign> littleChildrens = new List<Campaign>();
                    littleChildrens.add(c);

                    //Fake update des Campaign Members Status
                    makeFakeUpdateCampaignMemberStatus(littleChildrens);

                    //Calcul details for little children details
                    calculAllDetailForLittleChildren(c,mapCurrentRate);
                    update c;
                }
            }
        }
    }

    /**
     * makeFakeUpdateCampaignMemberStatus : udpate the first Campaign Members Status to refrech calculs
     * @param {List<Campaign>} littleChildrens
     */
    public static void makeFakeUpdateCampaignMemberStatus(List<Campaign> littleChildrens){
        List<cel_Campaign_Member_Status__c> allCms = new List<cel_Campaign_Member_Status__c>();
        for(Campaign child : littleChildrens){
            cel_Campaign_Member_Status__c cms = getFirstCampaignMemberStatus(child.Id);
            if(cms != null){
                allCms.add(cms);
            }
        }
        if(allCms != null && !allCms.isEmpty()){
            update allCms;
        }
    }

    /**
     * getFirstCampaignMemberStatus : return the first Campaign Members Status
     * @param {String} CampaignId
     * @return {cel_Campaign_Member_Status__c} cms
     */
    public static cel_Campaign_Member_Status__c getFirstCampaignMemberStatus(String CampaignId){
        return CEL_CampaignMgr.getFirstCampaignMemberStatus(CampaignId);
    }

    /**
     * calculAllDetailWithChildren : calcul details with children details
     * @param {Campaign} c
     * @param {List<Campaign>} children
     * @param {Map<String, decimal>} mapCurrentRate
     */
    public static void calculAllDetailWithChildren(Campaign c, List<Campaign> children, Map<String, decimal> mapCurrentRate){
        String recordTypeEnfant = CEL_Constants.campaignEnfantRecordType;
        Decimal rateConvertion = (c.cel_local_Currency__c != null && mapCurrentRate.get(c.cel_local_Currency__c) != 0) ? 1/mapCurrentRate.get(c.cel_local_Currency__c) : 1;

        //Reset details if c has at least one children
        for(Campaign child : children){
            if(c.Id == child.ParentId){
                c.cel_TotalInvitedParent__c = 0;
                c.cel_TotalContactedParentAction__c = 0;
                c.cel_Confirmed_Parent__c = 0;
                c.cel_TotalShowupParent__c = 0;
                c.cel_TotalPurchasing_Parent__c = 0;
                c.cel_TotalDirectSales__c = 0;
                c.cel_TotalResWDep__c = 0;
                c.cel_TotalResWODep__c = 0;
                c.cel_TotalBudgetedCost__c = 0;
                c.cel_BudgetEuro__c = 0;
                c.cel_SalesTargetResWDepositEuro__c = 0;
                c.cel_SalesTargetResWODepositEuro__c = 0;
                c.cel_SalesTargetDirectSalesEuro__c = 0;
                c.cel_TotalSales__c = 0;
                c.cel_TotalSLG__c = 0;
                c.cel_TotalRTW__c = 0;
                c.cel_TotalShoes__c = 0;
                c.cel_TotalBags__c = 0;
                c.cel_TotalACC__c = 0;
                c.cel_Total__c = 0;
            }
        }

        for(Campaign child : children){
            if(c.Id == child.ParentId){
                //Calcul details if child is a enfant
                if(child.RecordTypeId == recordTypeEnfant){
                    c.cel_TotalInvitedParent__c += child.cel_TotalInvited__c != null ? child.cel_TotalInvited__c : 0;
                    c.cel_TotalContactedParentAction__c += child.cel_TotalContacted__c != null ? child.cel_TotalContacted__c : 0;
                    c.cel_Confirmed_Parent__c += child.cel_TotalConfirmed__c != null ? child.cel_TotalConfirmed__c : 0;
                    c.cel_TotalShowupParent__c += child.cel_TotalShowUp__c != null ? child.cel_TotalShowUp__c : 0;
                    c.cel_TotalPurchasing_Parent__c += child.cel_TotalPurchasing__c != null ? child.cel_TotalPurchasing__c : 0;
                }
                //Calcul details if child is a parent
                else{
                    c.cel_TotalInvitedParent__c += child.cel_TotalInvitedParent__c != null ? child.cel_TotalInvitedParent__c : 0;
                    c.cel_TotalContactedParentAction__c += child.cel_TotalContactedParentAction__c != null ? child.cel_TotalContactedParentAction__c : 0;
                    c.cel_Confirmed_Parent__c += child.cel_Confirmed_Parent__c != null ? child.cel_Confirmed_Parent__c : 0;
                    c.cel_TotalShowupParent__c += child.cel_TotalShowupParent__c != null ? child.cel_TotalShowupParent__c : 0;
                    c.cel_TotalPurchasing_Parent__c += child.cel_TotalPurchasing_Parent__c != null ? child.cel_TotalPurchasing_Parent__c : 0;
                }
                c.cel_TotalDirectSales__c += child.cel_TotalDirectSales__c != null ? child.cel_TotalDirectSales__c : 0;
                c.cel_TotalResWDep__c += child.cel_TotalResWDep__c != null ? child.cel_TotalResWDep__c: 0;
                c.cel_TotalResWODep__c += child.cel_TotalResWODep__c != null ? child.cel_TotalResWODep__c : 0;
                c.cel_TotalSLG__c += child.cel_TotalSLG__c != null ? child.cel_TotalSLG__c : 0;
                c.cel_TotalRTW__c += child.cel_TotalRTW__c != null ? child.cel_TotalRTW__c : 0;
                c.cel_TotalShoes__c += child.cel_TotalShoes__c != null ? child.cel_TotalShoes__c : 0;
                c.cel_TotalBags__c += child.cel_TotalBags__c != null ? child.cel_TotalBags__c : 0;
                c.cel_TotalACC__c += child.cel_TotalACC__c != null ? child.cel_TotalACC__c : 0;
                c.cel_Total__c += child.cel_Total__c != null ? child.cel_Total__c : 0;
            }
        }
    }

    /**
     * calculAllDetailForLittleChildren : calcul details for little children details
     * @param {Campaign} c
     * @param {Map<String, decimal>} mapCurrentRate
     */
    public static void calculAllDetailForLittleChildren(Campaign c, Map<String, decimal> mapCurrentRate){
        Decimal rateConvertion = (c.cel_local_Currency__c != null && mapCurrentRate.get(c.cel_local_Currency__c) != 0) ? 1/mapCurrentRate.get(c.cel_local_Currency__c) : 1;

        List<cel_Campaign_Member_Status__c> allCms = CEL_CampaignMgr.getCampaignMembersStatusByCampaignId(c.id);

        c.cel_TotalSLG__c = 0;
        c.cel_TotalRTW__c = 0;
        c.cel_TotalShoes__c = 0;
        c.cel_TotalBags__c = 0;
        c.cel_TotalACC__c = 0;
        c.cel_Total__c = 0;
        c.cel_TotalResWDep__c = 0;
        c.cel_TotalResWODep__c = 0;
        c.cel_TotalDirectSales__c = 0;

        for(cel_Campaign_Member_Status__c cms : allCms){
            if(c.id == cms.cel_Campaign__c){
                c.cel_TotalSLG__c += cms.cel_SLG__c != null ? cms.cel_SLG__c : 0;
                c.cel_TotalRTW__c += cms.cel_RTW__c != null ? cms.cel_RTW__c : 0;
                c.cel_TotalShoes__c += cms.cel_Shoes__c != null ? cms.cel_Shoes__c : 0;
                c.cel_TotalBags__c += cms.cel_Bags__c != null ? cms.cel_Bags__c : 0;
                c.cel_TotalACC__c += cms.cel_ACC__c != null ? cms.cel_ACC__c : 0;
            }
        }
    }

    @AuraEnabled
    public static Map<String, String> getCampaignRecordTypes() {
        Map<String, String> recordTypes = new Map<String, String>();
        recordTypes.put('ParentAction', CEL_Constants.campaignParentRecordType);
        recordTypes.put('ChildAction', CEL_Constants.campaignEnfantRecordType);
        return recordTypes;
    }

}