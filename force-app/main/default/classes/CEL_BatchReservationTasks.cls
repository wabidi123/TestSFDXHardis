public class CEL_BatchReservationTasks {
    static Map<String, user> mapContactUser = CEL_UserMgr.getMapContactsUsers();
    public CEL_BatchReservationTasks(List<cel_transaction__c> items, cel_email_task__mdt taskCustomMetadata) {
        List<Task> tasksList = new List<Task>();
        for (cel_transaction__c Reservation : items) {
            User salesAssociate;
            if (Reservation.Transactions_Line__r.size() > 0) {
                if (mapContactUser.containsKey(Reservation.Transactions_Line__r.get(0).cel_sale_associate__c)){
                    salesAssociate = mapContactUser.get(Reservation.Transactions_Line__r.get(0).cel_sale_associate__c);
                }
            }
            if (
                Reservation.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c != null &&
                Reservation.cel_AccountId__r.cel_main_store__r.cel_Seamless_Task_Typology__c.contains(taskCustomMetadata.cel_task__c) &&
                salesAssociate != null
            ) {
                Task task = CEL_Task_Helper.createTask(
                    taskCustomMetadata,
                    salesAssociate.Id,
                    'RE',
                    Date.today(),
                    Reservation.cel_AccountId__r.Id,
                    null,
                    Reservation.Id,
                    null,
                    null,
                    null
                );
                tasksList.add(task);
            }
        }
        Database.insert(tasksList);
    }
}