/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 29-02-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   29-02-2024   Ismail Mallek   Initial Version
 **/
public with sharing class CEL_WRP014_TalendGenerateDocumentReq {
    public String documentId;

    public static CEL_WRP014_TalendGenerateDocumentReq parse(String json) {
        return (CEL_WRP014_TalendGenerateDocumentReq) System.JSON.deserialize(json, CEL_WRP014_TalendGenerateDocumentReq.class);
    }

    public static String parseSerialize(CEL_WRP014_TalendGenerateDocumentReq generateDocumentRequestWR) {
        return JSON.serialize(generateDocumentRequestWR, true);
    }
}