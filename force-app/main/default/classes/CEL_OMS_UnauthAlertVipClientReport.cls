global class CEL_OMS_UnauthAlertVipClientReport implements TxnSecurity.EventCondition {

    public boolean evaluate(SObject event) {
        switch on event{
            when ReportEvent reportEvent {
                return evaluate(reportEvent);
            }
            when null {
                 return false;   
            }
            when else{
                return false;
            }
        }
    }
    
    private boolean evaluate(ReportEvent reportEvent) {
        // Check if this is a quarterly report.
        if (reportEvent.Name.contains('VIP')) {
            String userId= reportEvent.UserId ;
            system.debug(userId);
            List<PermissionSetAssignment> pset = [select id from PermissionSetAssignment  where PermissionSet.Name='cel_oms_share_VIP_Client_report' and AssigneeId =: userId];
            system.debug(pset);
            if (pset.IsEmpty()){return true;}
        }
        return false; 
    }
}