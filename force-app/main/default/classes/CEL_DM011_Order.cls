/**
 * @Description        : Manage SQL Query for Order records
 * @Author             : Amine Kharmach
 * @Group              :
 * @Last Modified By   : Amine Kharmach
 * @Last Modified On   : 14-03-2022
 * Ver       Date            Author              Modification
 * 1.0    14-03-2022   Amine Kharmach          Initial Version
 **/
public with sharing class CEL_DM011_Order {
    private static final string SOQL_QUERY_TEMPLATE =
        'SELECT ' +
        'Id,' +
        'AccountId,' +
        'cel_country__c,' +
        'cel_fraud_check_status__c,' +
        'Name,' +
        'OrderNumber,' +
        'OrderReferenceNumber,' +
        'cel_order_key__c,' +
        'cel_sales_channel__c,' +
        'Status,' +
        'Pricebook2Id,' +
        'TotalTaxAmount' +
        ' FROM Order';

    public static List<Order> getByIds(Set<Id> orderIds) {
        List<Order> listOrders;
        if (orderIds != null && orderIds.size() > 0) {
            String soqlQuery = SOQL_QUERY_TEMPLATE + ' WHERE Id IN :orderIds';
            listOrders = ((List<Order>) Database.query(soqlQuery));
        }
        return listOrders;
    }

    public static List<Order> getLastOrderByCountryAndSalesChannel(String country, String salesChannel) {
        String soqlQuery =
            SOQL_QUERY_TEMPLATE +
            ' WHERE cel_country__c =:country AND cel_sales_channel__c =: salesChannel AND cel_order_key__c != \'\' Order by OrderNumber DESC Limit 1';
        try {
            return ((List<Order>) Database.query(soqlQuery));
        } catch (System.QueryException e) {
            return null;
        }
    }
}