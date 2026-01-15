/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 28-05-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   28-05-2025   Ahmed JOUINI   Initial Version
 **/
global class CEL_OMS_UnauthVipClientReport implements TxnSecurity.EventCondition {
    private static final String PERMISSION_SET_NAME = 'Celine OMS share VIP Client report';

    public boolean evaluate(SObject event) {
        switch on event {
            when ReportEvent reportEvent {
                return evaluate(reportEvent);
            }
            when null {
                return false;
            }
            when else {
                return false;
            }
        }
    }

    private boolean evaluate(ReportEvent reportEvent) {
        if (reportEvent.Name.contains('VIP')) {
            Set<String> customPermLabels = new Set<String>();

            List<SetupEntityAccess> accesses = [
                SELECT SetupEntityId, Parent.Label
                FROM SetupEntityAccess
                WHERE SetupEntityType = 'CustomPermission' AND Parent.Label = :PERMISSION_SET_NAME
            ];

            if (accesses.isEmpty())
                return false;

            Set<Id> customPermIds = new Set<Id>();
            for (SetupEntityAccess sea : accesses) {
                customPermIds.add(sea.SetupEntityId);
            }

            for (CustomPermission cp : [SELECT MasterLabel FROM CustomPermission WHERE Id IN :customPermIds]) {
                if (!String.isBlank(cp.MasterLabel)) {
                    customPermLabels.add(cp.MasterLabel.toLowerCase());
                }
            }

            List<PermissionSetAssignment> psAssignments = [
                SELECT Id
                FROM PermissionSetAssignment
                WHERE PermissionSet.Label IN :customPermLabels AND AssigneeId = :reportEvent.UserId
                LIMIT 1
            ];

            if (psAssignments.isEmpty()) {
                return true;
            }
        }
        return false;
    }
}