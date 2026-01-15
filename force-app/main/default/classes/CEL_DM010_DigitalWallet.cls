/**
 * @Description        : Manage SQL Query for DigitalWallet records
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 07-01-2025
 * Ver       Date            Author      		    Modification
 * 1.0    31-01-2023   Pape Babacar DIOUF          Initial Version
 **/
public with sharing class CEL_DM010_DigitalWallet {
    public static List<DigitalWallet> getByIds(Set<Id> paymentMethodIds) {
        if (paymentMethodIds != null && paymentMethodIds.size() > 0) {
            String soqlQuery =
                'SELECT ' +
                'Id, ' +
                'Status, ' +
                'Type, ' +
                'ProcessingMode, ' +
                'GatewayToken, ' +
                //Parent Fields :
                //Child Fields :
                'PaymentGateway.cel_enable_refund__c, ' +
                '(Select Id, GatewayRefNumber FROM PaymentAuthorizations), ' +
                '(Select Id, GatewayRefNumber FROM Payments) ' +
                'FROM DigitalWallet WHERE Id IN :paymentMethodIds';
                return ((List<DigitalWallet>) Database.query(soqlQuery));
        }
        return null;
    }

    public static DigitalWallet getById(Id paymentMethodId) {
        List<DigitalWallet> listPaymentMethods = CEL_DM010_DigitalWallet.getByIds(new Set<Id>{ paymentMethodId });
        if (listPaymentMethods != null && listPaymentMethods.size() > 0) {
            return listPaymentMethods.get(0);
        }
        return null;
    }
}