/**
 * @description       : 
 * @author            : Ismail Mallek
 * @group             : 
 * @last modified on  : 29-03-2024
 * @last modified by  : Ismail Mallek 
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   29-03-2024   Ismail Mallek   Initial Version
**/
public with sharing class CEL_INV019_SaleUpdate {
    @InvocableMethod(label='CALLOUT_TALEND: Update Sale - ASYNC' description='Callout Talend and update Sale')
    public static void updateSale(List<CEL_FlowSaleUpdateInputs> saleUpdateParams) {
        try {
            CEL_SRV011_Sale.updateSale_future(saleUpdateParams[0].orderDeliveryGroupId);
        } catch (Exception e) {
            ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                CEL_OMS_Constants.TALEND_UPDATE_SALE_PE_TYPE,
                e.getMessage(),
                e.getStackTraceString(),
                saleUpdateParams[0].orderSummaryId,
                saleUpdateParams[0].orderSummaryId
            );
            insert processE;
        }
    }

    //input details that comes to apex from flow
    public class CEL_FlowSaleUpdateInputs {
        @InvocableVariable
        public String orderDeliveryGroupId;
        @InvocableVariable
        public String orderSummaryId;
    }
}