/**
 * @File Name          : CEL_WRP001_AlgoAllocHDResponse.apxc
 * @Description        : Body constructor for SOM->Algo
 * @Author             : Pape Babacar DIOUF
 * @Group              :
 * @Last Modified By   : Pape Babacar DIOUF
 * @Last Modified On   : 22-09-2022
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-09-2022     Pape Babacar DIOUF         Initial Version
 **/

public with sharing class CEL_WRP001_AlgoAllocHDResponse {
    public List<CEL_cls_0> root { get; set; }

    public class CEL_cls_0 {
        public String deliveryMode { get; set; } //EXPRESS
        public List<CEL_cls_shipments> shipments { get; set; }
        public String stockPoolStockSnapshot { get; set; }
    }

    public class CEL_cls_shipments {
        public String shippingPoint { get; set; } //FRW01
        public String transporterCode { get; set; } //UPS
        public String expectedDeliveryDate { get; set; } //2020-07-22
        public String expectedPreparationDate { get; set; } //2020-07-22
        public String firstDeliveryTimeSlot { get; set; } //00
        public List<CEL_cls_products> products { get; set; }
    }

    public class CEL_cls_products {
        public String productId { get; set; } //10B552BQ3.38NO
        public List<CEL_cls_allocations> allocations { get; set; }
    }

    public class CEL_cls_allocations implements Comparable {
        public String id { get; set; } //cpOa-WWw0-UBlS
        public Integer rank { get; set; } //1
        public String allocationPoint { get; set; } //FRW01B
        public boolean transfer { get; set; }
        public Integer preparationTime { get; set; } //0
        public Integer shipmentTime { get; set; } //2
        public Integer leadTime { get; set; } //2
        public Integer quantity { get; set; } //2

        // Compare  based on the cls_allocations transfer.
        public Integer compareTo(Object compareTo) {
            CEL_cls_allocations compareToAlloc = (CEL_cls_allocations) compareTo;

            // The return value of 0 indicates that both elements are equal.
            Integer returnValue = 0;
            if (transfer == false && compareToAlloc.transfer == true) {
                returnValue = -1;
            } else if (transfer == true && compareToAlloc.transfer == false) {
                returnValue = 1;
            }
            return returnValue;
        }
    }

    public static CEL_WRP001_AlgoAllocHDResponse parse(String json) {
        return (CEL_WRP001_AlgoAllocHDResponse) System.JSON.deserialize('{"root":' + json + '}', CEL_WRP001_AlgoAllocHDResponse.class);
    }
}