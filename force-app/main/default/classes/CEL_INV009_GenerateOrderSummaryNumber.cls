/**
 * @File Name          : CEL_INV009_GenerateOrderSummaryNumber.cls
 * @Description        : Invocable Class Call CEL_SRV006_GenerateOrderSummaryNumber.
 * @Author             : Amine KHARMACH
 * * @Created Date     : 14-03-2023
 * @Last Modified By   : Amine KHARMACH
 * @Last Modified On   : 14-03-2023
 * Ver       Date            Author      		    Modification
 * 1.0    20/01/2023      Amine KHARMACH          Initial Version
 **/
public with sharing class CEL_INV009_GenerateOrderSummaryNumber {
    @InvocableMethod(label='CELOMS - GenerateOrderSummaryNumber' description='It calls the service006 in order to generate the OrderSummaryNumber')
    public static List<String> CEL_INV009_GenerateOrderSummaryNumber(List<CEL_FlowGenOrderSumNumberRequestInputs> orderParams) {
        return CEL_SRV006_GenerateOrderSummaryNumber.generateOrderSummaryNumber(orderParams.get(0).country, orderParams.get(0).salesChannel);
    }

    //Input details that comes to apex from OrderFlow
    public class CEL_FlowGenOrderSumNumberRequestInputs {
        @InvocableVariable
        public String country;

        @InvocableVariable
        public String salesChannel;
    }
}