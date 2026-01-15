/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 18-10-2024
 * @last modified by  : Ahmed Jouini
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   07-03-2024   Ismail Mallek   Initial Version
 * Ticket : CELOMS-1486 [DOCUMENT] Raise a PE when document generation is in ERROR
 **/
public with sharing class CEL_DM021_Document {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'Name, ' +
        'cel_document_type__c, ' +
        'cel_status__c, ' + 
        'cel_retry_number__c, ' +  
        //Parent Fields :
        '(Select Id, OwnerId, AttachedToId, CaseId, Message, Category, ExternalReference, OrderSummaryId, Priority, Severity, Status, cel_type__c From ProcessExceptions), ' +
        'cel_parent_email_tracking__r.cel_order_summary__c ';

    public static cel_document__c getById(Id documentId) {
        List<cel_document__c> listDocument;
        if (documentId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM cel_document__c WHERE Id = :documentId';
            listDocument = ((List<cel_document__c>) Database.query(soqlQuery));
            if (listDocument != null && listDocument.size() > 0) {
                return listDocument.get(0);
            }
        }
        return null;
    }
}