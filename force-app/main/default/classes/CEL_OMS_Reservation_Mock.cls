/**
 * @description       : Override MultiMock response and replace reservationId with random Id
 * @author            : Foued ELGUENBRI
 * @group             : CELINE
 * @last modified on  : 02-04-2024
 * @last modified by  : Foued ELGUENBRI
 * Modifications Log
 * Ver   Date         Author            Modification
 * 1.0   02-04-2024   Foued ELGUENBRI   Initial Version
 **/
@isTest
global class CEL_OMS_Reservation_Mock implements HttpCalloutMock {
    public MultiStaticResourceCalloutMock multiMock = new MultiStaticResourceCalloutMock();

    public void setMultiStaticResourceCalloutMock(MultiStaticResourceCalloutMock aMultiMock) {
        this.multiMock = aMultiMock;
    }

    global HTTPResponse respond(HTTPRequest req) {
        HTTPResponse response = multiMock.respond(req);
        //Alter Response
        String body = response.getBody();
        Integer randomResId = (Integer) (Math.random() * 9000) + 1000;
        String newBody = body.replaceAll('"00000"', String.valueOf(randomResId));
        response.setBody(newBody);
        return response;
    }
}