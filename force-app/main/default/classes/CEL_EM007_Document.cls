/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 07-03-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   07-03-2024   Ismail Mallek   Initial Version
 **/
public with sharing class CEL_EM007_Document {
    public static CEL_WRP014_TalendGenerateDocumentReq buildGenerationDocumentRequest(cel_document__c document) {
        CEL_WRP014_TalendGenerateDocumentReq generateDocumentRequestWR = new CEL_WRP014_TalendGenerateDocumentReq();
        generateDocumentRequestWR.documentId = document.Id;

        return generateDocumentRequestWR;
    }
}