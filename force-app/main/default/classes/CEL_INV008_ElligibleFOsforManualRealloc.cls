/**
 * @File Name          : CEL_INV008_ElligibleFOsforManualRealloc.cls
 * @Description        : Invocable Class Call CEL_SRV005_CheckEligibleFOsForRealloc.
 * @Author             : Amine KHARMACH
 * * @Created Date     : 17-01-2023
 * @Last Modified By   : Amine KHARMACH
 * @Last Modified On   : 20-01-2023
 * Ver       Date            Author      		    Modification
 * 1.0    20/01/2023      Amine KHARMACH          Initial Version
 **/
public with sharing class CEL_INV008_ElligibleFOsforManualRealloc {
    @InvocableMethod(label='CELOMS - ManualReallocation')
    public static void CEL_INV008_CheckEligibleFOsForRealloc(List<List<FulfillmentOrder>> listOfFListOfFOs) {
        
        //Getting the FO's from the list of the list received by the flow input
        List<FulfillmentOrder> listOfFulfilments = new List<FulfillmentOrder>();
        for(List<FulfillmentOrder> fuls : listOfFListOfFOs) {
            for(FulfillmentOrder innerFul : fuls) {
                if(innerFul != NULL) {
                    listOfFulfilments.add(innerFul);
                }
            }  
        }
        //Call the service 
        CEL_SRV005_CheckEligibleFOsForRealloc.checkEligibleReallocField(listOfFulfilments);
    }
}