/**
 * @description       : this Class allow to register sale for order with delivery type is Take Away. it's lunched from Celine OMS Payment Link Flow
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 24-04-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   01-02-2024   Ismail Mallek   Initial Version
 **/
public with sharing class CEL_INV015_SaleRegistration {
    @InvocableMethod(label='CALLOUT_TALEND: Register Sale  - ASYNC' description='Callout Talend and register Sale')
    public static void registerSale(List<CEL_FlowSaleRegistrationInputs> saleRegistrationParams) {
        OrderDeliveryGroupSummary odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsTakeAwayByOS(saleRegistrationParams[0].orderSummaryId);
        List<OrderDeliveryGroupSummary> listOdgsToUpdate = new List<OrderDeliveryGroupSummary>();
        Nebula.Logger.setScenario('Sale Registration ' + odgs.OrderDeliveryGroupSummaryNumber);
        if (odgs != null && odgs.cel_y2_sales_stump__c == null && odgs.cel_y2_sales_number__c == null) {
            try {
                Nebula.Logger.info('Sale Registration of ' + odgs.OrderDeliveryGroupSummaryNumber);
                if (saleRegistrationParams[0].manualExport == true) {
                    CEL_SRV011_Sale.registerSale(odgs);
                } else {
                    CEL_SRV011_Sale.registerSale_future(JSON.serialize(odgs));
                }
                Nebula.Logger.info('Finishing sale registration successfully ' + odgs.OrderDeliveryGroupSummaryNumber);
            } catch (Exception e) {
                insert CEL_SRV011_Sale.logODGSExportError(e.getMessage(), e.getStackTraceString(), odgs, listOdgsToUpdate);
            }
        } else {
            Nebula.logger.warn('No sales to register: condition not met');
        }
        CEL_SRV011_Sale.updateODGS(listOdgsToUpdate);
        Nebula.Logger.info('Finishing sale registration');
        Nebula.Logger.saveLog();
    }

    //input details that comes to apex from flow
    public class CEL_FlowSaleRegistrationInputs {
        @InvocableVariable
        public String orderSummaryId;

        @InvocableVariable
        public Boolean manualExport;
    }
}