/**
 * @Description        : Manage SQL Query for Payment Allocation records
 * @Author             : Ismail Mallek
 * @Group              :
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 14-11-2023
 * Ver       Date            Author      		    Modification
 * 1.0    14-11-2023     Ismail Mallek            Initial Version 
 **/
public with sharing class CEL_DM015_PaymentAlloc {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'cel_allocated_amount__c, ' +
        'cel_fulfillment_order__c, ' +
        'cel_order_payment_summary__c, ' +
        'cel_order_payment_summary__r.PaymentMethodId, ' +
        'cel_order_payment_summary__r.PaymentMethod.ImplementorType ';
        

    public static List<cel_payment_alloc__c> getByFulfillmentOrderId(Id fulfillmentOrderId) {
        List<cel_payment_alloc__c> listPaymentAllocations;
        if (fulfillmentOrderId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM cel_payment_alloc__c WHERE cel_fulfillment_order__c = :fulfillmentOrderId AND cel_status__c = \'Active\'';
            listPaymentAllocations = ((List<cel_payment_alloc__c>) Database.query(soqlQuery));
            return listPaymentAllocations;
        }
        return null;
    }
}