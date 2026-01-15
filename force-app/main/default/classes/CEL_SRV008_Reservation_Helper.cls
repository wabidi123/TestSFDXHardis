/**
 * @File Name          : CEL_SRV008_Reservation_Helper.cls
 * @Description        : This class allows to automatic export reservation to Talend
 * @Author             : Ismail MALLEK
 * @Group              : Celine SOM
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 20-11-2024
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    1-12-2022      Ismail MALLEK            Initial Version
 **/

public class CEL_SRV008_Reservation_Helper {
    //Attribute
    static Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();

    public static List<ProcessException> listPEToInsert = new List<ProcessException>();
    public static List<ProcessException> listPEToUpdate = new List<ProcessException>();
    public static List<cel_reservation__c> listReservationToUpdate = new List<cel_reservation__c>();

    /**
     * @description Export Reservations
     * @author Ismail Mallek | 11-01-2024
     * @param List<cel_reservation__c> reservations
     **/
    public static void talendExportReservations(List<cel_reservation__c> reservations) {
        if (reservations != null) {
            Nebula.Logger.setScenario('Reservations Export ');
            for (cel_reservation__c reservation : reservations) {
                // biginning
                Nebula.Logger.info('Reservation Export ' + reservation.cel_reservation_number__c, reservation.Id);

                // resolve related opened processExcpetion before create new
                listPEToUpdate.addAll(
                    CEL_OMS_Utils.resolveProcessExceptions(reservation.ProcessExceptions, CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE)
                );
                try {
                    HttpResponse httpResponse = exportReservation(reservation);
                    if (httpResponse != null && httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                        // Parse Response Body
                        listReservationToUpdate.add(CEL_EM002_TALEND.manageResponseExportReservation(reservation, httpResponse));
                    } else {
                        CEL_WRP010_TalendExportReservationResp responseErrorWrp = CEL_WRP010_TalendExportReservationResp.parse(
                            httpResponse.getBody()
                        );
                        listReservationToUpdate.add(CEL_EM002_TALEND.manageResponseExportReservationKO(reservation, httpResponse));

                        // Create new ProcessException
                        listPEToInsert.add(
                            CEL_EM002_TALEND.createProcessExceptionForReservationKO(
                                reservation.cel_order_summary__c,
                                reservation.Id,
                                responseErrorWrp
                            )
                        );
                    }
                } catch (Exception e) {
                    //DO NOT CREATE PE IF ALREADY EXIST
                    // Create new ProcessException
                    ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                        CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE,
                        e.getMessage(),
                        e.getStackTraceString(),
                        reservation.Id,
                        reservation.cel_order_summary__c
                    );
                    listPEToInsert.add(processE);
                    Nebula.Logger.error(e.getMessage());
                }

                // End
                Nebula.Logger.info('Finishing Reservation Export ' + reservation.cel_reservation_number__c);
                Nebula.Logger.saveLog();
            }

            if (!listPEToUpdate.isEmpty()) {
                update listPEToUpdate;
            }
            if (listPEToInsert.size() > 0) {
                insert listPEToInsert;
            }
            if (listReservationToUpdate.size() > 0) {
                update listReservationToUpdate;
            }
        }
    }

    /**
     * @description Export Reservation
     * @author Ismail Mallek | 11-01-2024
     * @param cel_reservation__c reservation
     * @return HttpResponse
     **/
    public static HttpResponse exportReservation(cel_reservation__c reservation) {
        Map<String, String> headers = new Map<String, String>();

        // get ws params
        CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.TALEND_EXPORT_RESERVATION);

        // header
        headers.put('AppId', param.CEL_Application_Id__c);
        headers.put('apiKey', param.CEL_Application_Key__c);
        headers.put('Content-Type', param.CEL_Content_Type__c);

        // Request Body
        CEL_WRP010_TalendExportReservationReq talendReservRequestWR = CEL_EM002_TALEND.buildTalendExportReservationRequest(reservation);
        String jsonBody = CEL_WRP010_TalendExportReservationReq.parseJson(talendReservRequestWR);

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            param.CEL_Endpoint__c,
            headers,
            jsonBody,
            (Integer) param.CEL_TimeOut__c,
            param.CEL_is_Save_Log_Mode__c
        );
        return HttpResponse;
    }

    /**
     * @description Close Reservation
     * @author Quentin Debaudringhien | 24-01-2024
     * @param List<cel_reservation__c> reservations
     **/
    public static void talendCloseReservation(List<cel_reservation__c> reservations) {
        for (cel_reservation__c reservationSum : reservations) {
            if (
                reservationSum.cel_reservation_status__c == CEL_OMS_Constants.RESERVATION_COMPLETED ||
                reservationSum.cel_reservation_status__c == CEL_OMS_Constants.RESERVATION_CANCELLED
            ) {
                Nebula.Logger.info('Close Reservation Export For Reservation:' + reservationSum.cel_reservation_number__c, reservationSum.Id);
                try {
                    Map<String, String> headers = new Map<String, String>();

                    // get ws params
                    CEL_WS_Parameter__mdt param = wsParameters.get(CEL_OMS_Constants.TALEND_CLOSE_RESERVATION);

                    // header
                    headers.put('AppId', param.CEL_Application_Id__c);
                    headers.put('apiKey', param.CEL_Application_Key__c);
                    headers.put('Content-Type', param.CEL_Content_Type__c);

                    // Request Body
                    CEL_WRP011_TalendCloseReservationReq closeReservationRequestWR = CEL_EM002_TALEND.buildTalendCloseReservationRequest(
                        reservationSum
                    );
                    String jsonBody = CEL_WRP011_TalendCloseReservationReq.parseSerialize(closeReservationRequestWR);
                    // Call
                    HttpResponse httpResponse = CEL_HTTP_Utils.calloutPatch(
                        param.CEL_Endpoint__c,
                        headers,
                        jsonBody,
                        (Integer) param.CEL_TimeOut__c,
                        param.CEL_is_Save_Log_Mode__c
                    );

                    // resolve related opened processExcpetion before create new
                    listPEToUpdate.addAll(
                        CEL_OMS_Utils.resolveProcessExceptions(
                            reservationSum.ProcessExceptions,
                            new List<String>{ CEL_OMS_Constants.TALEND_EXPORT_CLOSE_RESA_PE_TYPE, CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE }
                        )
                    );

                    if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                        reservationSum.cel_reservation_status_Y2__c = CEL_OMS_Constants.RESERVATION_INACTIVE;
                        reservationSum.cel_reservation_status_algo__c = CEL_OMS_Constants.RESERVATION_INACTIVE;
                        reservationSum.cel_retry_counter_export__c = 0;
                        listReservationToUpdate.add(reservationSum);
                    } else {
                        reservationSum.cel_retry_counter_export__c = reservationSum.cel_retry_counter_export__c == null
                            ? (1)
                            : (reservationSum.cel_retry_counter_export__c + 1);
                        listReservationToUpdate.add(reservationSum);
                        listPEToInsert.add(
                            CEL_EM002_TALEND.manageTalendCloseReservationErrorMessages(
                                reservationSum.cel_order_summary__c,
                                reservationSum.Id,
                                httpResponse.getBody()
                            )
                        );
                    }
                } catch (Exception e) {
                    //DO NOT CREATE PE IF ALREADY EXIST
                    String pEmessage = 'Talend Export Close Reservation : ' + e.getMessage();
                    ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                        CEL_OMS_Constants.TALEND_EXPORT_CLOSE_RESA_PE_TYPE,
                        pEmessage,
                        e.getStackTraceString(),
                        reservationSum.Id,
                        reservationSum.cel_order_summary__c
                    );
                    listPEToInsert.add(processE);
                    Nebula.Logger.error(pEmessage);
                }

                // End
                Nebula.Logger.info('Finishing Close Reservation Export ' + reservationSum.cel_reservation_number__c);
            }
        }

        if (!listPEToUpdate.isEmpty()) {
            update listPEToUpdate;
        }
        if (!listReservationToUpdate.isEmpty() && listReservationToUpdate[0] != null) {
            update listReservationToUpdate;
        }

        if (listPEToInsert != null && listPEToInsert.size() > 0) {
            insert listPEToInsert;
        }
    }
}