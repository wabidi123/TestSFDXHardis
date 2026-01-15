@isTest

global class CEL_DUE_Feedback_Mock implements HttpCalloutMock{
    public List<HTTPRequest> requests = new List<HTTPRequest>();
    global HTTPResponse respond(HTTPRequest req) {
        requests.add(req);
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"example":"test"}');
        res.setStatusCode(200);
        return res;
    }
}