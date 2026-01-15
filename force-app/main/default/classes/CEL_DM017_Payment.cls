/**
 * @description       : Manage SOQL Query for Payment SObject
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 12-20-2023
 * @last modified by  : Foued ELGUENBRI
 **/
public with sharing class CEL_DM017_Payment {
    private static String soqlQueryTemplate =
        'SELECT  ' +
        'Id, ' +
        'AccountId, ' +
        'Status, ' +
        'GatewayRefNumber, ' +
        'GatewayRefDetails, ' +
        'GatewayResultCodeDescription, ' +
        'Amount, ' +
        'Date, ' +
        'ProcessingMode, ' +
        'PaymentIntentGuid, ' +
        'OrderPaymentSummaryId, ' +
        'OrderPaymentSummary.OrderSummaryId, ' +
        'PaymentMethod.ImplementorType, ' +
        'PaymentGatewayId, ' +
        'PaymentGroupId, ' +
        'ClientContext, ' +
        'Type, ' +
        'CurrencyIsoCode, ' +
        'EffectiveDate, ' +
        'PaymentAuthorizationId,' +
        'PaymentAuthorization.GatewayRefNumber, ' +
        'PaymentMethodId ';

    public static List<Payment> getByOrderPaymentSummaryIds(Set<Id> orderPaymentSummaryIds) {
        List<Payment> listPayments;
        if (orderPaymentSummaryIds != null && orderPaymentSummaryIds.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM Payment WHERE OrderPaymentSummaryId  IN :orderPaymentSummaryIds';
            listPayments = ((List<Payment>) Database.query(soqlQuery));
        }
        return listPayments;
    }

    public static List<Payment> getByOrderPaymentSummaryIds(Id orderPaymentSummaryIds) {
        return getByOrderPaymentSummaryIds(new Set<Id>{ orderPaymentSummaryIds });
    }

    public static Payment getByGatewayRefNumber(String gatewayRefNumber) {
        if (!String.isBlank(gatewayRefNumber)) {
            String soqlQuery = soqlQueryTemplate + 'FROM Payment WHERE GatewayRefNumber  = :gatewayRefNumber';
            List<Payment> listPayments = ((List<Payment>) Database.query(soqlQuery));
            if (listPayments.size() == 1) {
                return listPayments.get(0);
            }
        }
        return null;
    }

    public static List<Payment> getByOrderPaymentSummaryIdsAndStatus(Id orderPaymentSummaryId, String searchedStatus) {
        List<Payment> listPayments;
        if (orderPaymentSummaryId != null && !String.isBlank(searchedStatus)) {
            String soqlQuery = soqlQueryTemplate + 'FROM Payment WHERE OrderPaymentSummaryId = :orderPaymentSummaryId AND Status= :searchedStatus';
            listPayments = ((List<Payment>) Database.query(soqlQuery));
        }
        return listPayments;
    }
}