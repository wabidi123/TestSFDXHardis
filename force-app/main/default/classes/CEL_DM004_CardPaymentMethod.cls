/**
 * @Description        : Manage SQL Query for CardPaymentMethod records
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 26-07-2022
 * Ver       Date            Author      		    Modification
 * 1.0    26-07-2022   Quentin Debaudringhien         Initial Version
 **/
public with sharing class CEL_DM004_CardPaymentMethod {
    public static List<CardPaymentMethod> getByIds(Set<Id> cardPaymentMethodIds) {
        List<CardPaymentMethod> listCardPaymentMethods;
        if (cardPaymentMethodIds != null && cardPaymentMethodIds.size() > 0) {
            String soqlQuery =
                'SELECT ' +
                'Id, ' +
                'Status, ' +
                'DisplayCardNumber, ' +
                'CardType, ' +
                'CardLastFour, ' +
                'ExpiryMonth, ' +
                'ExpiryYear, ' +
                'GatewayToken, ' +
                //Parent Fields :

                //Child Fields :
                'PaymentGateway.cel_enable_refund__c, ' +
                '(Select Id, GatewayRefNumber FROM PaymentAuthorizations), ' +
                '(Select Id, GatewayRefNumber FROM Payments) ' +
                'FROM CardPaymentMethod WHERE Id IN :cardPaymentMethodIds';
            listCardPaymentMethods = ((List<CardPaymentMethod>) Database.query(soqlQuery));
        }

        return listCardPaymentMethods;
    }

    public static CardPaymentMethod getById(Id cardPaymentMethodId) {
        List<CardPaymentMethod> listCardPaymentMethods = CEL_DM004_CardPaymentMethod.getByIds(new Set<Id>{ cardPaymentMethodId });
        if (listCardPaymentMethods != null && listCardPaymentMethods.size() > 0) {
            return listCardPaymentMethods.get(0);
        }
        return null;
    }
}