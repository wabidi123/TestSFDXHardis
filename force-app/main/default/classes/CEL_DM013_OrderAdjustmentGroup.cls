/**
 * @Description        : Manage SQL Query for Fulfillment Order records
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 31-05-2023
 * Ver       Date            Author      		    Modification
 * 1.0    31-05-2023   Quentin Debaudringhien         Initial Version
 **/
public class CEL_DM013_OrderAdjustmentGroup {
    private static String soqlQueryTemplate =
        'SELECT ' +
        'Id, ' +
        //Parent Fields :
        //Child Fields :
        '(Select id, OrderItemId, Name from OrderItemAdjustmentLineItems) ';

    public static OrderAdjustmentGroup getAdjustmentByOrderId(Id orderId) {
        String soqlQuery = soqlQueryTemplate + 'FROM OrderAdjustmentGroup WHERE OrderId = :orderId LIMIT 1';
        try {
            return ((OrderAdjustmentGroup) Database.query(soqlQuery));
        } catch (System.QueryException e) {
            return null;
        }
    }
}