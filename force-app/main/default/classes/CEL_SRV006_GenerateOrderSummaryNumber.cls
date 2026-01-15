/**
 * @File Name          : CEL_SRV006_GenerateOrderSummaryNumber.cls
 * @Description        : Generates OrderSummaryNumber by filling OrderUniqueKey & OrderReferenceNumber on Order Object when SalesChannel != 'E-Commerce'.
 * @Author             : Amine KHARMACH
 * * @Created Date     : 14-03-2023
 * @Last Modified By   : Quentin Debaudringhien
 * @Last Modified On   : 07-10-2025
 * Ver       Date            Author      		    Modification
 * 1.0    14/03/2023      Amine KHARMACH          Initial Version
 **/
public with sharing class CEL_SRV006_GenerateOrderSummaryNumber {
    /**
     * @author Amine KHARMACH
     * @date 14/03/2023
     * @description This Method gets a country and a saleschannel as input, gives an new generatedOrderNumber as output for CSC and Seamless saleschannels only.
     * @param country country example : FRA, @param salesChannel salesChannel example : CSC
     **/
    public static List<String> generateOrderSummaryNumber(String country, String salesChannel) {
        //Prepare OrderSummaryNumber with format example : FRCXXXXXX or FROXXXXXX

        // Country Prefix
        String countryPrefix = CEL_OMS_Utils.getCountryTransco3To2(country);

        // SalesChanel Prefix : For Example, C if CSC, O if Seamless
        String salesChannelPrefix = CEL_OMS_SalesChannel__mdt.getInstance(salesChannel).label;

        // Generated Sequence
        String generatedSequence = getFormatedOrderNumberSequence(country, salesChannel);
        //ADD D prefix if the org is not a production org
        String orgPrefix = CEL_OMS_CustomSettings__c.getInstance().cel_order_env_prefix__c;
        String generatedOrderNumber = String.join(new List<String>{ countryPrefix, salesChannelPrefix, orgPrefix, generatedSequence }, '');
        return new List<String>{ generatedOrderNumber };
    }

    /**
     * @author Pape Babacar DIOUF
     * @date 30/03/2023
     * @description This Method gets a country and a saleschannel as input, gives an new formatedOrderNumber as output
     * @param country country example : FRA, @param salesChannel salesChannel example : CSC
     **/
    private static String getFormatedOrderNumberSequence(String country, String salesChannel) {
        Integer orderNumberSequence = getOrderNumberSequence(country, salesChannel);
        String formatedSequence = String.valueOf(orderNumberSequence).leftPad(7, '0');
        return formatedSequence;
    }

    /**
     * @author Pape Babacar DIOUF
     * @date 30/03/2023
     * @description This Method gets a country and a saleschannel as input, gives an new generatedOrderNumber as output
     * @param country country example : FRA, @param salesChannel salesChannel example : CSC
     **/
    private static Integer getOrderNumberSequence(String country, String salesChannel) {
        List<Order> listLastOrders = CEL_DM011_Order.getLastOrderByCountryAndSalesChannel(country, salesChannel);
        if (listLastOrders != null && listLastOrders.size() > 0) {
            Order lastOrder = listLastOrders.get(0);

            // Find the index of the first digit in cel_order_key__c
            String orderKey = lastOrder.cel_order_key__c;

            Integer lastOrderSequence = Integer.valueOf(orderKey.substring(CEL_OMS_Utils.getFistDigitPosition(orderKey)));
            return lastOrderSequence + 1;
        } else {
            return 1;
        }
    }
}