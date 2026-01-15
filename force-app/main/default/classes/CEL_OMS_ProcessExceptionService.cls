/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 29-05-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   29-05-2025   Ahmed JOUINI   Initial Version
 **/
public with sharing class CEL_OMS_ProcessExceptionService {
    @AuraEnabled(cacheable=true)
    public static Boolean hasActiveException(Id recordId) {
        if (recordId == null)
            return false;

        Integer count = [
            SELECT COUNT()
            FROM ProcessException
            WHERE AttachedTo.Id = :recordId
            AND Status != 'Resolved'
        ];
        return count > 0;
    }

    @AuraEnabled(cacheable=true)
    public static List<ProcessException> getExceptions(Id recordId) {
        return [
            SELECT Id, ProcessExceptionNumber, Status, Category, Priority, Severity, CreatedDate 
            FROM ProcessException 
            WHERE AttachedToId = :recordId
            ORDER BY CreatedDate DESC
        ];
    }
}