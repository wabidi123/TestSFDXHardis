/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 13-09-2024
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   13-09-2024   Ahmed JOUINI   Initial Version
 **/
global class CEL_OMS_GetAllFieldObject extends VisualEditor.DynamicPickList {
    VisualEditor.DesignTimePageContext context;

    global CEL_OMS_GetAllFieldObject(VisualEditor.DesignTimePageContext context) {
        this.context = context;
    }

    global override VisualEditor.DataRow getDefaultValue() {
        VisualEditor.DataRow defaultValue = new VisualEditor.DataRow('no_value', 'NO_VALUE');
        return defaultValue;
    }

    global override VisualEditor.DynamicPickListRows getValues() {
        String objectName = context.entityName;
        VisualEditor.DynamicPickListRows myValues = new VisualEditor.DynamicPickListRows();

        try {
            Schema.SObjectType objectType = Schema.getGlobalDescribe().get(objectName);
            if (objectType != null) {
                Map<String, Schema.SObjectField> fieldsMap = objectType.getDescribe().fields.getMap();
                for (Schema.SObjectField field : fieldsMap.values()) {
                    String fieldApiName = field.getDescribe().getName();
                    String fieldName = field.getDescribe().getLabel();

                    VisualEditor.DataRow fieldValue = new VisualEditor.DataRow(fieldName, fieldApiName);
                    myValues.addRow(fieldValue);
                }
            } else {
                VisualEditor.DataRow noObject = new VisualEditor.DataRow('Error', 'Object Not Found');
                myValues.addRow(noObject);
            }
        } catch (Exception e) {
            VisualEditor.DataRow errorRow = new VisualEditor.DataRow('Error', e.getMessage());
            myValues.addRow(errorRow);
        }

        return myValues;
    }
}