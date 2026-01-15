/**
 * @description       : This class is responsible for sending email notifications related to stock preparation.
 * @author            : Quentin Debaudringhien
 * @group             :
 * @last modified on  : 03/11/2025
 * @last modified by  : Ahmed Jouini 
 **/
public with sharing class CEL_INV028_Send_Email_Stock_Preparation {
    @InvocableMethod(label='OS stock preparation email' description='Send Email when stock preparation')
    public static void sendStockPreparationEmail(List<StockPreparationInput> inputs) {
        for (StockPreparationInput input : inputs) {
            Set<Id> odgsIds = new Set<Id>();
            for (OrderDeliveryGroupSummary odgs : input.listODGSTosendEmail) {
                if (odgs.Id != null) {
                    odgsIds.add(odgs.Id);
                }
            }
            List<OrderDeliveryGroupSummary> odgsList = CEL_DM005_OrderDeliveryGroupSummary.getByIds(odgsIds);
            Set<OrderDeliveryGroupSummary> odgsSet = new Set<OrderDeliveryGroupSummary>(odgsList);
            CEL_SRV015_SendEmail_StockPreparation.send(odgsSet, input.templateName);
        }
    }

    public class StockPreparationInput {
        @InvocableVariable
        public List<OrderDeliveryGroupSummary> listODGSTosendEmail;
        @InvocableVariable
        public String templateName;
    }
}