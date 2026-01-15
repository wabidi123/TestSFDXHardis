/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 07-02-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   07-02-2024   Ismail Mallek   Initial Version
 **/
public with sharing class CEL_DM020_OrderPaymentSummary {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'PaymentMethodId, ' +
        //Parent Fields :
        'PaymentMethod.ImplementorType ';

    /**
     * @description
     * @author Ismail Mallek | 07-02-2024
     * @param Id orderSummaryId
     * @return OrderPaymentSummary
     **/
    public static List<OrderPaymentSummary> getByOrderSummaryId(Id orderSummaryId) {
        List<OrderPaymentSummary> listOrderPaymentSummary;
        if (orderSummaryId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM OrderPaymentSummary WHERE OrderSummaryId = :orderSummaryId';
            listOrderPaymentSummary = ((List<OrderPaymentSummary>) Database.query(soqlQuery));
            if (listOrderPaymentSummary != null && listOrderPaymentSummary.size() > 0) {
                return listOrderPaymentSummary;
            }
        }
        return null;
    }
}