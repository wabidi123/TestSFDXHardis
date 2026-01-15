public class CEL_WRP010_TalendExportReservationResp {
    public Double nbr;
    public String stump;
    public String type;
    public Double algoReservationId;
    public String errorCode;
    public String message;
    public String informations;
    public cls_cause cause;

    public class cls_cause {
        public String systm;
        public String errorCode;
        public cls_message message;
    }

    public class cls_message {
        public String origin;
        public String message;
    }

    public static CEL_WRP010_TalendExportReservationResp parse(String json) {
        json = json.replace('"number"', '"nbr"');
        json = json.replace('"system"', '"systm"');
        return (CEL_WRP010_TalendExportReservationResp) System.JSON.deserialize(json, CEL_WRP010_TalendExportReservationResp.class);
    }
}