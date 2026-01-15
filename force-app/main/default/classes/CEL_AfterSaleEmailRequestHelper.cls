public class CEL_AfterSaleEmailRequestHelper {

    public CEL_AfterSaleEmailRequestHelper() {
    }

    public static void createEmailTracking(Map<Id, String> emailTrakings) {
        Set<Id> caseIds = emailTrakings.keySet();
        List<cel_email_tracking__c> emailTrakingToInsert = new List<cel_email_tracking__c>();
        Map<Id, Case> mapCases = new Map<Id, Case>(
            [
                SELECT
                    Id,
                    RecordTypeId,
                    Origin,
                    cel_ccare_second_ASQ_Passage__c,
                    cel_ccare_request_type__c,
                    AccountId,
                    Account.cel_prefered_communication_language__c,
                    (
                        SELECT Id, cel_case_id__c, cel_template__c, cel_external_id__c
                        FROM Emails_Trackings__r
                        ORDER BY CreatedDate DESC
                    )
                FROM Case
                WHERE Id IN :caseIds
            ]
        );
        for (Id caseId : caseIds) {
            Case aCase = mapCases.get(caseId);
            String template = emailTrakings.get(caseId);
            List<cel_email_tracking__c> emailTrackings = getExistingEmailTraking(aCase, template);
            if (
                aCase != null &&
                aCase.RecordTypeId == CEL_Constants.caseCCareID &&
                aCase.Origin != 'STK' &&
                !(aCase.cel_ccare_request_type__c == 'RIS' &&
                template != 'G_TEMPLATE_REPAIR_IN_STORE')
            ) {
                cel_email_tracking__c anEmailTrack = new cel_email_tracking__c();
                anEmailTrack.cel_case_id__c = caseId;
                anEmailTrack.cel_template__c = template;
                anEmailTrack.RecordTypeId = CEL_Constants.EmailAfterSalesID;
                anEmailTrack.cel_account__c = aCase.AccountId != null ? aCase.AccountId : null;
                if (template == Cel_Constants.H_TEMPLATE_ITEM_READY_STORE) {
                    anEmailTrack.cel_status__c = 'READY TO SEND';
                }
                if (aCase.AccountId!= null &&  aCase.Account.cel_prefered_communication_language__c != null) {
                    anEmailTrack.cel_communication_language__c = aCase.Account.cel_prefered_communication_language__c;
                }

                if (!emailTrackings.isEmpty()) {
                    if (emailTrackings.size() == 1 && aCase.cel_ccare_second_ASQ_Passage__c) {
                        //check second passage if existing email track with SECOND ASSESSMENT continue
                        anEmailTrack.cel_external_id__c = String.join(
                            new List<String>{ emailTrackings.get(0).cel_external_id__c, 'SECOND_ASSESSMENT' },
                            '_'
                        );
                        emailTrakingToInsert.add(anEmailTrack);
                    }
                } else {
                    emailTrakingToInsert.add(anEmailTrack);
                }
            }
        }
        if (emailTrakingToInsert.size() > 0) {
            insert emailTrakingToInsert;
        }
    }

    public static List<cel_email_tracking__c> getExistingEmailTraking(Case aCase, String template) {
        List<cel_email_tracking__c> emailTracks = new List<cel_email_tracking__c>();
        for (cel_email_tracking__c anEmailTrack : aCase.Emails_Trackings__r) {
            if (anEmailTrack.cel_template__c.equals(template)) {
                emailTracks.add(anEmailTrack);
            }
        }
        return emailTracks;
    }

    @Future(callout=true)
    public static void sendEmailTrackExternalAPI(Set<Id> Ids) {
        List<cel_email_tracking__c> newList = [
            SELECT Id, cel_error_description__c, cel_case_id__c, cel_external_id__c, cel_template__c, cel_status__c, cel_retry_number__c
            FROM cel_email_tracking__c
            WHERE Id IN :ids AND cel_template__c != :Cel_Constants.H_TEMPLATE_ITEM_READY_STORE
        ];
        updateEmailTrackStatus(newList);
    }

    public static void updateEmailTrackStatus(List<cel_email_tracking__c> newList) {
        for (cel_email_tracking__c anEmailTrack : newList) {
            HttpResponse aResponse = sendEmailTrack(anEmailTrack);
            if (aResponse.getStatusCode() == 200) {
                anEmailTrack.cel_status__c = 'IN PROGRESS';
            } else {
                anEmailTrack.cel_status__c = 'ERROR';
                anEmailTrack.cel_error_description__c = getErrorDescription(aResponse);
                anEmailTrack.cel_retry_number__c++;
            }
        }
        update newList;
    }

    public static HttpResponse sendEmailTrack(cel_email_tracking__c emailTrack) {
        CEL_EmailRequest anEmailRequest = getWSBodyData(emailTrack);
        if (!FeatureManagement.checkPermission('bypassSendEmailTracking')) {
            try {
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint(CEL_Constants.emailTrackingNamedCredentiel);
                request.setMethod('POST');
                request.setTimeout(50000);
                request.setBody(JSON.serialize(anEmailRequest));
                return http.send(request);
            } catch (System.CalloutException e) {
                HttpResponse aResponse = new HttpResponse();
                aResponse.setStatusCode(408);
                aResponse.setBody(e.getMessage());
                return aResponse;
            }
        }
        return null;
    }

    public static CEL_EmailRequest getWSBodyData(cel_email_tracking__c emailTrack) {
        CEL_EmailRequest emailRequest = new CEL_EmailRequest();
        emailRequest.templateName = emailTrack.cel_template__c;
        emailRequest.caseId = String.valueOf(emailTrack.cel_case_id__c);

        return emailRequest;
    }

    public static String getErrorDescription(System.HttpResponse aResponse) {
        if (aResponse != null && !String.isEmpty(aResponse.getBody())) {
            try {
                CEL_ResponseTemplate Resp = parse(aResponse.getBody());
                return String.valueOf(Resp.cause.message);
            } catch (Exception e) {
                return String.valueOf(aResponse.getBody());
            }
        }
        return null;
    }

    public class CEL_EmailRequest {
        public String templateName;
        public String caseId;
    }

    public class CEL_CauseError {
        public String errorCode;
        public String message;
        public CEL_CauseError() {
        }
    }

    public class CEL_ResponseTemplate {
        public CEL_CauseError cause;
        public CEL_ResponseTemplate() {
        }
    }
    public static CEL_ResponseTemplate parse(String json) {
        return (CEL_ResponseTemplate) System.JSON.deserialize(json, CEL_ResponseTemplate.class);
    }
}