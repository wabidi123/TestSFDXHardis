/**
 * @description       :
 * @author            : Malek YEDES
 * @group             :
 * @last modified on  : 28-11-2025
 * @last modified by  : Malek YEDES
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   28-11-2025   Malek YEDES   Initial Version
**/
public class CEL_MergeQueueable implements Queueable {
    private cel_merge_request__c mergeReq;
    private Account masterAccount;
    private Account slaveAccount;

    public CEL_MergeQueueable(cel_merge_request__c request, Account master, Account slave) {
        this.mergeReq = request;
        this.masterAccount = master;
        this.slaveAccount = slave;
    }

    public void execute(QueueableContext qc) {

        try {
            List<CompareMasterSlaveAccounts> pair = new List<CompareMasterSlaveAccounts>{
                new CompareMasterSlaveAccounts(masterAccount),
                new CompareMasterSlaveAccounts(slaveAccount)
            };

            List<SObject> mergedRecords = new MergeMasterSlaves().mergeAccount(pair);

            if (!mergedRecords.isEmpty()) {
                Database.update(mergedRecords, false);
            }
            
            mergeReq.cel_status__c = 'MERGED';
            mergeReq.cel_date_merge__c = Date.today();
        } catch (Exception ex) {
            mergeReq.cel_status__c = 'ERROR';
            mergeReq.cel_error_message__c = CEL_OMS_Utils.truncateFieldValue(Schema.cel_merge_request__c.cel_error_message__c, ex.getMessage()) ;
        }

        update mergeReq;
    }
}