/**
 * @Description        : Manage SQL Query for Order Summary records
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 31-05-2024
 * Ver       Date            Author      		    Modification
 * 1.0    22/09/2022   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_DM008_PaymentAuthorization {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'AccountId, ' +
        'Status, ' +
        'GatewayRefNumber, ' +
        'GatewayRefDetails, ' +
        'GatewayAuthCode, ' +
        'CurrencyIsoCode, ' +
        'Amount, ' +
        'Date, ' +
        'ProcessingMode, ' +
        'PaymentIntentGuid, ' +
        'cel_auth_reversal_triggered__c, ' +
        //Parent Fields :
        'OrderPaymentSummaryId, ' +
        'OrderPaymentSummary.OrderSummaryId, ' +
        'PaymentMethodId, ' +
        'PaymentMethod.ImplementorType, ' +
        'PaymentGatewayId, ' +
        'PaymentGroupId, ' +
        'cel_previous_authorization__c ';
    //Child Fields :

    public static List<PaymentAuthorization> getByOrderPaymentSummaryIds(Set<Id> orderPaymentSummaryIds) {
        List<PaymentAuthorization> listPaymentAuthorizations;
        if (orderPaymentSummaryIds != null && orderPaymentSummaryIds.size() > 0) {
            String soqlQuery =
                soqlQueryTemplate + 'FROM PaymentAuthorization WHERE OrderPaymentSummaryId  IN :orderPaymentSummaryIds order by CreatedDate Desc';
            listPaymentAuthorizations = ((List<PaymentAuthorization>) Database.query(soqlQuery));
        }
        return listPaymentAuthorizations;
    }

    public static List<PaymentAuthorization> getByOrderPaymentSummaryIdsAndStatus(Set<Id> orderPaymentSummaryIds, String searchedStatus) {
        List<PaymentAuthorization> listPaymentAuthorizations;
        if (orderPaymentSummaryIds != null && orderPaymentSummaryIds.size() > 0 && !String.isBlank(searchedStatus)) {
            String soqlQuery =
                soqlQueryTemplate + 'FROM PaymentAuthorization WHERE OrderPaymentSummaryId  IN :orderPaymentSummaryIds AND Status=:searchedStatus';
            listPaymentAuthorizations = ((List<PaymentAuthorization>) Database.query(soqlQuery));
        }
        return listPaymentAuthorizations;
    }

    public static PaymentAuthorization getByGatewayRefNumberAndStatus(String gatewayRefNumber, String searchedStatus) {
        if (!String.isBlank(gatewayRefNumber) && !String.isBlank(searchedStatus)) {
            String soqlQuery =
                soqlQueryTemplate + 'FROM PaymentAuthorization WHERE GatewayRefNumber  = :gatewayRefNumber AND Status = :searchedStatus';
            List<PaymentAuthorization> listPaymentAuthorizations = ((List<PaymentAuthorization>) Database.query(soqlQuery));
            if (listPaymentAuthorizations.size() == 1) {
                return listPaymentAuthorizations.get(0);
            }
        }
        return null;
    }
}