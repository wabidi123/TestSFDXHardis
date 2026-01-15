global with sharing class CEL_Batch_Claim_DeliveryAddress implements Database.Batchable<sObject> {
    String claimLocation;
    public List<String> claimLocationList;
    public Integer index;
    private String query =
        'SELECT ' +
        '   id, ' +
        '   cel_ccare_claim_source__c, ' +
        '   cel_ccare_claim_source__r.Id, ' +
        '   cel_ccare_claim_status__c, ' +
        '   cel_final_delivery_addr__c, ' +
        '   cel_ccare_spare_part_destination__c, ' +
        '   cel_ccare_repair_center_location__c, ' +
        '   cel_rc_location_sp_final_destination__c, ' +
        '   cel_ccare_claim_source__r.cel_asq_office_store_code__c ' +
        'FROM Case ' +
        'WHERE ' +
        'cel_ccare_claim_status__c != \'CLCCC\' ' +
        'AND cel_ccare_spare_part_destination__c IN (\'STE\' , \'ASQ\', \'RCR\') ' +
        'AND cel_ccare_repair_center_location__c != null ' +
        'AND cel_rc_location_sp_final_destination__c != null ' +
        'AND cel_final_delivery_addr__c = null ';

    private static final Set<String> excludedLocations = new Set<String>{
        'RCCN006',
        'RCTW004',
        'RCHK004',
        'RCUS003',
        'RCKR009',
        'RCJP016',
        'RCSG003'
    };
    static Map<String, Account> RepairCenterMap = CEL_Constants.getRCByCodeRC();
    public CEL_Batch_Claim_DeliveryAddress() {
    }
    global CEL_Batch_Claim_DeliveryAddress(List<String> claimLocationList) {
        if (claimLocationList != null) {
            this(claimLocationList, 0);
        }
    }
    global CEL_Batch_Claim_DeliveryAddress(List<String> claimLocationList, Integer index) {
        this.claimLocationList = claimLocationList;
        this.index = index;
        claimLocation = claimLocationList?.get(index);
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        if (!String.isEmpty(claimLocation)) {
            updateQuery(' cel_ccare_repair_center_location__c = \'' + claimLocation + '\' ', ' AND ');
        }
        return Database.getQueryLocator(query);
    }
    public void updateQuery(String condition, String operator) {
        query = String.join(new List<String>{ query, condition }, operator);
    }

    global void execute(Database.BatchableContext BC, List<Case> claims) {
        List<Case> claimsToUpdate = new List<Case>();
        for (Case claim : claims) {
            if (!excludedLocations.contains(claim.cel_ccare_repair_center_location__c)) {
                if (claim.cel_ccare_spare_part_destination__c == 'STE') {
                    claim.cel_final_delivery_addr__c = claim.cel_ccare_claim_source__c;
                    claimsToUpdate.add(claim);
                } else if (
                    claim.cel_ccare_spare_part_destination__c == 'ASQ' &&
                    claim.cel_ccare_claim_source__r.cel_asq_office_store_code__c != null
                ) {
                    claim.cel_final_delivery_addr__c = claim.cel_ccare_claim_source__r.cel_asq_office_store_code__c;
                    claimsToUpdate.add(claim);
                } else if (
                    claim.cel_ccare_spare_part_destination__c == 'RCR' &&
                    claim.cel_rc_location_sp_final_destination__c == claim.cel_ccare_repair_center_location__c &&
                    RepairCenterMap.get(claim.cel_rc_location_sp_final_destination__c) != null
                ) {
                    claim.cel_final_delivery_addr__c = RepairCenterMap.get(claim.cel_rc_location_sp_final_destination__c).Id;
                    claimsToUpdate.add(claim);
                }
            }
        }
        if (claimsToUpdate.size() > 0) {
            update claimsToUpdate;
        }
    }

    global void finish(Database.BatchableContext BC) {
        if (claimLocationList != null && index != null && index < claimLocationList.size() - 1 && claimLocationList.get(index) != null) {
            CEL_Batch_Claim_DeliveryAddress nextBatch = new CEL_Batch_Claim_DeliveryAddress(claimLocationList, index + 1);
            Database.executeBatch(nextBatch, 2000);
        }
    }
}