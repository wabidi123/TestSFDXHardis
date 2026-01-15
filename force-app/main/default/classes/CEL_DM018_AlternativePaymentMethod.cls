/**
 * @Description        : Manage SQL Query for CardPaymentMethod records
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 07-01-2025
 * Ver       Date            Author      		    Modification
 * 1.0    03-10-2022   Quentin Debaudringhien         Initial Version
 **/
public class CEL_DM018_AlternativePaymentMethod {
public static List<AlternativePaymentMethod> getByIds(Set<Id> alternativePaymentMethodIds) {
        List<AlternativePaymentMethod> listAlternativePaymentMethods;
        if (alternativePaymentMethodIds != null && alternativePaymentMethodIds.size() > 0) {
            String soqlQuery =
                'SELECT ' +
                'Id, ' +
                'Status, ' +
                'CompanyName, ' +
                //Parent Fields :
                'RecordType.DeveloperName, ' +
                'RecordType.Name, ' +
                'PaymentGateway.cel_enable_refund__c, ' +
                //Child Fields :
                '(Select Id, GatewayRefNumber FROM PaymentAuthorizations), ' +
                '(Select Id, GatewayRefNumber FROM Payments) ' +
                'FROM AlternativePaymentMethod WHERE Id IN :alternativePaymentMethodIds';
            listAlternativePaymentMethods = ((List<AlternativePaymentMethod>) Database.query(soqlQuery));
        }

        System.debug(listAlternativePaymentMethods);
        return listAlternativePaymentMethods;
    }

    public static AlternativePaymentMethod getById(Id alternativePaymentMethodId) {
        List<AlternativePaymentMethod> listAlternativePaymentMethods = CEL_DM018_AlternativePaymentMethod.getByIds(new Set<Id>{ alternativePaymentMethodId });
        if (listAlternativePaymentMethods != null && listAlternativePaymentMethods.size() > 0) {
            return listAlternativePaymentMethods.get(0);
        }
        return null;
    }
}