/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @last modified on  : 01-02-2024
 * @last modified by  : Quentin Debauaudringhien
 **/
public class CEL_DM019_PaymentLink {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        'cel_status__c, ' +
        'cel_url__c, ' +
        'cel_order_summary_id__c, ' +
        'cel_expiration_date__c,' +
        'cel_expiration_delay__c, ' +
        'cel_psp_pbl_id__c ';

    public static List<cel_payment_link__c> getByIds(Set<Id> paymentLinks) {
        List<cel_payment_link__c> listPaymentLinks;
        if (paymentLinks != null && paymentLinks.size() > 0) {
            String soqlQuery = soqlQueryTemplate + 'FROM cel_payment_link__c WHERE Id IN :paymentLinks';
            listPaymentLinks = ((List<cel_payment_link__c>) Database.query(soqlQuery));
        }

        return listPaymentLinks;
    }

    public static cel_payment_link__c getById(Id paymentLinkId) {
        List<cel_payment_link__c> listPaymentLinks = CEL_DM019_PaymentLink.getByIds(new Set<Id>{ paymentLinkId });
        if (listPaymentLinks != null && listPaymentLinks.size() > 0) {
            return listPaymentLinks.get(0);
        }
        return null;
    }

    public static cel_payment_link__c getByOrderSummary(Id orderSummaryId) {
        List<cel_payment_link__c> listPaymentLinks;
        if (orderSummaryId != null) {
            String soqlQuery = soqlQueryTemplate + 'FROM cel_payment_link__c WHERE cel_order_summary_id__c = :orderSummaryId';
            listPaymentLinks = ((List<cel_payment_link__c>) Database.query(soqlQuery));
            if (listPaymentLinks != null && listPaymentLinks.size() > 0) {
                return listPaymentLinks.get(0);
            }
        }
        return null;
    }
}