/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 12-03-2024
 * @last modified by  : Ismail Mallek
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   28-02-2024   Ismail Mallek   Initial Version
 **/
public with sharing class CEL_INV018_Document_Generation {
    @InvocableMethod(label='CALLOUT_TALEND: Generate Document - ASYNC' description='Callout Talend and generate Document')
    public static void generteDocument_Invocable(List<String> documentIds) {
        try {
            CEL_SRV012_Document.generateDocument(documentIds.get(0));
        } catch (Exception e) {
            Nebula.Logger.error('Generate Document Exception - Message : ' + e.getMessage());
            Nebula.Logger.error('Generate Document Exception - StackTrace : ' + e.getStackTraceString());
        }
    }
}