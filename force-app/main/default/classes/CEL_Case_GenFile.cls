public with sharing class CEL_Case_GenFile {
    @future(callout=true)
    public static void save(Id caseId) {
        PageReference pdf = new PageReference('/apex/CaseGenFile?language=en&id='+caseId);
        pdf.setRedirect(true);
        Attachment attach = new Attachment();
        Case cs = [SELECT CaseNumber FROM Case WHERE Id = :caseId];
        pdf.getParameters().put('CaseNumber', cs.CaseNumber);
        Blob bodyData;
        try {
            bodyData = pdf.getContentAsPDF();
        } catch (VisualforceException e) {
            bodyData = Blob.valueOf('Can not generate file for Case=' + caseId);
        }
        String fileNumber = cs.CaseNumber;
        attach.Body = bodyData;
        attach.Name = 'CCARE_FileGen' + fileNumber + '.pdf';
        attach.IsPrivate = false;
        attach.contentType = 'application/pdf';
        attach.ParentId = caseId;
        insert attach;
    }
}