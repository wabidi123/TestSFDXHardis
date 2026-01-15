/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 18-09-2024
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   16-09-2024   Ahmed JOUINI   Initial Version
 **/
public with sharing class CEL_OMS_GetFieldValue {
    public CEL_OMS_GetFieldValue() {
    }
    @AuraEnabled
    public static String getFieldValue(String objectName, String apiName, String recordId) {
        try {
            String query = 'SELECT ' + apiName + ' FROM ' + objectName + ' WHERE Id = :recordId';
            List<SObject> result = Database.query(query);
            if (result.isEmpty()) {
                throw new AuraHandledException('Record not found');
            }
            SObject record = result[0];
            Object fieldValue = getValueField(record, apiName);
            return fieldValue != null ? String.valueOf(fieldValue) : 'No Value';
        } catch (Exception ex) {
            throw new AuraHandledException('Error retrieving field value: ' + ex.getMessage());
        }
    }

    public static Object getValueField(SObject rootObject, String fieldName) {
        List<String> levels = fieldName.split('\\.');
        if (levels.size() > 1) {
            SObject field = rootObject;
            for (Integer i = 0; i < levels.size() - 1; i++) {
                String level = levels.get(i);
                if ((SObject) field.getSObject(level) == null) {
                    return null;
                } else {
                    field = (SObject) field.getSObject(level);
                }
            }
            return field.get(levels.get(levels.size() - 1));
        } else {
            return rootObject.get(fieldName);
        }
    }
}