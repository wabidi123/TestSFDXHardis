/**
 * @Description        : Manage SQL Query for Order Summary records
 * @Author             : Quentin Debaudringhien 
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien 
 * @Last Modified On   : 17-10-2023
 * Ver       Date            Author      		    Modification
 * 1.0    23/06/2022   Quentin Debaudringhien          Initial Version 
 **/
public with sharing class CEL_DM014_OrderPaymentSummary {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'FullName, ' +
        'Type, ' +
        'AuthorizationAmount, ' + // HD
        'AvailableToCaptureAmount, ' +
        'AvailableToRefundAmount, ' +
        'CapturedAmount, ' +
        'PaymentMethodId, ' +
        'Method, ' +
        'CurrencyIsoCode, ' +
        'cel_reauth_status__c, ' +
        'BalanceAmount, ' +
        'cel_allocated_amount__c, ' +
        //Parent Fields :
        'PaymentMethod.ImplementorType ';
        //Child Fields :       
        

    public static List<OrderPaymentSummary> getByIds(Set<Id> orderPaymentSummaryIds) {
        List<OrderPaymentSummary> listOrderPaymentSummaries;
        if (orderPaymentSummaryIds != null && orderPaymentSummaryIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM OrderPaymentSummary WHERE Id IN :orderPaymentSummaryIds';
            listOrderPaymentSummaries = ((List<OrderPaymentSummary>) Database.query(soqlQuery));
        }
        return listOrderPaymentSummaries;
    }

    public static OrderPaymentSummary getById(Id orderPaymentSummaryId) {
        List<OrderPaymentSummary> listOrderPaymentSummaries = CEL_DM014_OrderPaymentSummary.getByIds(new Set<Id>{ orderPaymentSummaryId });
        if (listOrderPaymentSummaries != null && listOrderPaymentSummaries.size() > 0) {
            return listOrderPaymentSummaries.get(0);
        }
        return null;
    }
    
    public static List<OrderPaymentSummary> getByOrderSumOrderedByBalanceAmount(String orderSummaryId) {
        List<OrderPaymentSummary> listOrderPaymentSummaries;
        if (!String.isBlank(orderSummaryId)) {
            String soqlQuery = soqlQueryTemplate + 'FROM OrderPaymentSummary WHERE OrderSummaryId = :orderSummaryId order by BalanceAmount Desc';
            listOrderPaymentSummaries = ((List<OrderPaymentSummary>) Database.query(soqlQuery));
        }

        return listOrderPaymentSummaries;
    }
}