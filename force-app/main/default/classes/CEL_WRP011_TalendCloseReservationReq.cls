public class CEL_WRP011_TalendCloseReservationReq {    
    public cls_reservation reservation;
	public class cls_reservation {
		public String orderNumber;	//FR0013875
		public String algoReservationId;	//49
		public String reservationNumber;	//RES_FR0013875_01
		public String cel_number;	//9574
		public String stump;	//WEU01
		public String type;	//CustomersReservation
	}
	public static CEL_WRP011_TalendCloseReservationReq parse(String json){        
		return (CEL_WRP011_TalendCloseReservationReq) System.JSON.deserialize(json, CEL_WRP011_TalendCloseReservationReq.class);
	}

	public static String  parseSerialize(CEL_WRP011_TalendCloseReservationReq closeReservationRequestWR){
		String jsonBody = JSON.serialize(closeReservationRequestWR, true);
        jsonBody = jsonBody.replace('"cel_number"', '"number"');   
		return jsonBody;
	}
}