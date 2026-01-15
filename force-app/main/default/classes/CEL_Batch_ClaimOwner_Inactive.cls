global class CEL_Batch_ClaimOwner_Inactive implements Database.Batchable<sObject> {
    static Map<user, List<String>> ccareUsersMap = CEL_ASQ_TaskMgr_Helper.ccareUsersMap();

    public CEL_Batch_ClaimOwner_Inactive() {
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    OwnerId,
                    Owner.IsActive,
                    createdById,
                    CreatedBy.cel_C_CARE_role__c,
                    cel_ccare_claim_status__c,
                    cel_ccare_claim_source_name__c,
                    Createdby.isactive,
                    RecordTypeId
                FROM Case
                WHERE
                    RecordTypeId = :CEL_Constants.caseCCareID
                    AND Owner.IsActive = FALSE
                    AND cel_ccare_claim_status__c != 'CLCCC'
                    AND CreatedBy.cel_C_CARE_role__c != NULL
                ORDER BY OwnerId
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<Case> items) {
        for (Case aCase : items) {
            getCaseOwnerId(aCase);
        }
        update items;
    }

    public static Id getCaseOwnerId(Case aCase) {
        for (User u : ccareUsersMap.keySet()) {
            if (
                ccareUsersMap.get(u).contains(aCase.cel_ccare_claim_source_name__c) &&
                u.cel_C_CARE_role__c.contains(aCase.CreatedBy.cel_C_CARE_role__c)
            ) {
                if(aCase.Createdby.isactive){
                    aCase.OwnerId = aCase.CreatedById;
                }
                else {
                    aCase.OwnerId = u.Id;
                }
            }
        }
        return aCase.OwnerId;
    }

    global void finish(Database.BatchableContext BC) {
    }
}