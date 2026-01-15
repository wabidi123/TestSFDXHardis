/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 20-11-2024
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   08-03-2024   Ismail Mallek   Initial Version
 * Ticket : CELOMS-1486 [DOCUMENT] Raise a PE when document generation is in ERROR
 * Ticket : CELOMS-1488 [DOCUMENT] Retry document generation
 **/
public with sharing class CEL_SRV012_Document {
    public static List<cel_document__c> docsToUpdate = new List<cel_document__c>();
    /**
     * @description
     * @author Ahmed JOUINI | 31-10-2024
     * @param Id documentId
     **/
    public static void generateDocument(Id documentId) {
        cel_document__c document = CEL_DM021_Document.getById(documentId);
        docsToUpdate = generateDocument(new List<cel_document__c>{ document });
        if (docsToUpdate.size() > 0) {
            update docsToUpdate;
        }
    }

    /**
     * @description
     * @author Ismail Mallek | 13-03-2024
     * @param List<cel_document__c> documents
     **/
    public static List<cel_document__c> generateDocument(List<cel_document__c> documents) {
        List<ProcessException> listPEsToUpdate = new List<ProcessException>();
        List<ProcessException> listPEsToInsert = new List<ProcessException>();

        if (documents.size() > 1) {
            Nebula.Logger.setScenario('Generate Document-batch Size ' + documents.size());
        } else {
            Nebula.Logger.setScenario('Generate Document ' + documents.get(0).Name);
        }

        for (cel_document__c document : documents) {
            listPEsToUpdate.addAll(
                CEL_OMS_Utils.resolveProcessExceptions(document.ProcessExceptions, CEL_OMS_Constants.TALEND_GENERATE_DOCUMENT_PE_TYPE)
            );

            try {
                Nebula.Logger.info('Generate Document ' + document.Name, document.Id);

                // Genarate Document
                HttpResponse httpResponse = talendGenerateDocument(document);
                if (httpResponse.getStatusCode() == CEL_HTTP_Utils.StatusCode_OK) {
                    // Update Document
                    cel_document__c documentToUpdate = new cel_document__c(
                        Id = document.Id,
                        cel_status__c = CEL_OMS_Constants.DOCUMENT_IN_PROGRESS,
                        cel_retry_number__c = document.cel_retry_number__c
                    );
                    //  update documentToUpdate;
                    docsToUpdate.add(documentToUpdate);
                    Nebula.Logger.info('Document Generated Successfully ');
                } else {
                    CEL_WRP010_TalendExportReservationResp responseWrp = CEL_WRP010_TalendExportReservationResp.parse(httpResponse.getBody());

                    // Update Document with ERROR
                    docsToUpdate.add(updateDocumentError(document, responseWrp.message));

                    ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                        CEL_OMS_Constants.TALEND_GENERATE_DOCUMENT_PE_TYPE,
                        responseWrp.message,
                        httpResponse.getBody(),
                        document.Id,
                        document.cel_parent_email_tracking__r.cel_order_summary__c
                    );
                    //  insert processE;
                    listPEsToInsert.add(processE);

                    Nebula.Logger.error('Issue with Document Generation.');
                }
            } catch (Exception e) {
                // Update Document with ERROR
                docsToUpdate.add(updateDocumentError(document, e.getMessage()));

                ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
                    CEL_OMS_Constants.TALEND_GENERATE_DOCUMENT_PE_TYPE,
                    e.getMessage() + ' ' + document.Name,
                    e.getStackTraceString(),
                    document.Id,
                    document.cel_parent_email_tracking__r.cel_order_summary__c
                );
                listPEsToInsert.add(processE);

                Nebula.Logger.error('Issue with Document Generation.');
            }

            Nebula.Logger.saveLog();
        }

        if (!listPEsToUpdate.isEmpty()) {
            update listPEsToUpdate;
        }
        if (!listPEsToInsert.isEmpty()) {
            insert listPEsToInsert;
        }
        return docsToUpdate;
    }

    /**
     * @description
     * @author Ismail Mallek | 07-03-2024
     * @param cel_document__c document
     * @return HttpResponse
     **/
    public static HttpResponse talendGenerateDocument(cel_document__c document) {
        Map<String, CEL_WS_Parameter__mdt> wsParameters = CEL_HTTP_Utils.getWSParametersMap();
        Map<String, String> headers = new Map<String, String>();

        // ws params
        CEL_WS_Parameter__mdt hdParam = wsParameters.get(CEL_OMS_Constants.TALEND_GENERATE_DOCUMENT);
        // header
        headers.put('AppId', hdParam.CEL_Application_Id__c);
        if (!Test.isRunningTest()) {
            headers.put('apiKey', hdParam.CEL_Application_Key__c);
        }
        headers.put('Content-Type', hdParam.CEL_Content_Type__c);

        // Request Body
        CEL_WRP014_TalendGenerateDocumentReq generateDocumentRequestWR = CEL_EM007_Document.buildGenerationDocumentRequest(document);

        String jsonBody = CEL_WRP014_TalendGenerateDocumentReq.parseSerialize(generateDocumentRequestWR);

        // Call
        HttpResponse httpResponse = CEL_HTTP_Utils.calloutPost(
            hdParam.CEL_Endpoint__c,
            headers,
            jsonBody,
            (Integer) hdParam.CEL_TimeOut__c,
            hdParam.CEL_is_Save_Log_Mode__c
        );
        return httpResponse;
    }

    /**
     * @description update document with ERROR
     * @author Foued ELGUENBRI | 25-03-2024
     * @last modified by  : Quentin Debauaudringhien
     * @param cel_document__c document
     * @param String errorDescription
     **/
    public static cel_document__c updateDocumentError(cel_document__c document, String errorDescription) {
        return new cel_document__c(
            Id = document.Id,
            cel_status__c = CEL_OMS_Constants.DOCUMENT_ERROR,
            cel_error_description__c = errorDescription,
            cel_retry_number__c = document.cel_retry_number__c
        );
    }
}