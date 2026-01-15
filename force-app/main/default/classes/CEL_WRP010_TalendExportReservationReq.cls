/**
 * @File Name          : CEL_WRP010_TalendExportReservationReq.apxc
 * @Description        : Body constructor for export reservation SOM-> Talend
 * @Author             : Ismail MALLEK
 * @Group              : Celine OMS
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 27-05-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    23-11-2022      Ismail MALLEK            Initial Version
 **/
public class CEL_WRP010_TalendExportReservationReq {
    public List<cls_reservation> reservation;

    public class cls_reservation {
        public String customerId;
        public String orderId;
        public DateTime reservationDate;
        public String reservationNumber;
        public String id;
        public String cel_currency;
        public String storeId;
        public String warehouseId;
        public List<cls_reservationLine> reservationLine;
    }
    
    public class cls_reservationLine {
        public String cel_number;
        public String name;
        public String sku;
        public Decimal grossUnitPrice;
        public Decimal quantity;
        public Decimal unitPrice;
        public String promotionId;
        public List<cls_taxe> taxe;
    }

    public class cls_taxe {
        public Double amount;
        public String taxClassId;
    }

    public static CEL_WRP010_TalendExportReservationReq parse(String json) {
        return (CEL_WRP010_TalendExportReservationReq) System.JSON.deserialize(json, CEL_WRP010_TalendExportReservationReq.class);
    }
    public static String parseJson(CEL_WRP010_TalendExportReservationReq talendReservRequestWR) {
        return JSON.serialize(talendReservRequestWR, true);
    }
}