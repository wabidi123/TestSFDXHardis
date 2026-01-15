/**
 * @File Name          : CEL_INV013_OMS_TaskCreation.cls
 * @Description        : Invocable Class to create Task on OMS events
 * @Author             : Quentin Debaudringhien
 * * @Created Date     : 15-09-2023
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 16-04-2025
 * Ver       Date            Author      		    Modification
 * 1.0   09-09-2024   Ahmed  Jouini   CELOMS-1290 : [TECH][TASK] Review Batch BAT007_FO_TASK_REMINDER
 **/
public with sharing class CEL_INV013_OMS_TaskCreation {
    @InvocableMethod(label='OMS_TASK_CREATION: Create Task' description='create task from flow')
    public static List<String> createTask_Invocable(List<CEL_FlowCreateTaskInput> params) {
        CEL_FlowCreateTaskInput param = params.get(0);
        List<String> response = new List<String>();
        List<String> listOfTaskOMNSeamlessNotif = System.Label.cel_OMN_Seamless_Tasks_Types.split(';');
        Nebula.Logger.info('#### OMS CREATE TASK - INVOCABLE ####  ');

        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(param.orderSummaryId);
        FulfillmentOrder fo;
        if (param.fulfillmentOrderId != null)
            fo = CEL_DM003_FulfillmentOrder.getById(param.fulfillmentOrderId);
        String whatId = param.whatId;
        String whoId = param.whoId;
        //IF owner id is a Group, do not look for owner
        Id someId;
        String objectAPIName;
        String ownerId;
        User owner;
        if (!String.isBlank(param.ownerId)) {
            someId = Id.valueOf(param.ownerId);
            objectAPIName = someId.getSObjectType().getDescribe().getName();
        }

        if (objectAPIName == 'Group') {
            ownerId = param.ownerId;
        } else {
            owner = CEL_OMS_Task_Helper.checkIfUserIsActive(param.ownerId, orderSum.cel_purchase_sa__c, orderSum);
            ownerId = owner?.Id;
        }
        String spokenLanguage = (String.isBlank(param.spokenLanguage)) ? owner?.cel_Retail_User_Spoken_Language__c : param.spokenLanguage;
        String actionType = param.actionType;
        String recordType = param.recordType;
        String orderDeliveryGroupSummaryId = param.orderDeliveryGroupSummaryId;
        Nebula.Logger.setScenario(
            'OMS CREATE TASK ' +
            actionType +
            '; OrderSummary : ' +
            orderSum.OrderNumber +
            '; FulfillmentOrder : ' +
            fo?.FulfillmentOrderNumber +
            '; ownerId : ' +
            ownerId +
            '; whatId : ' +
            whatId +
            '; whoId : ' +
            whoId
        );
        Nebula.Logger.info('params passed to invocable');
        Task taskToInsert = CEL_OMS_Task_Helper.createTask(
            orderSum,
            fo,
            whatId,
            whoId,
            ownerId,
            spokenLanguage,
            actionType,
            recordType,
            orderDeliveryGroupSummaryId
        );
        if (taskToInsert != null) {
            insert taskToInsert;
            response.add(taskToInsert.Id);
            if (listOfTaskOMNSeamlessNotif.contains(taskToInsert.cel_action_type__c)) {
                CEL_PlatformEvent_Helper.getTasksForSeamlessNotificationsSync(new Set<Id>{ taskToInsert.Id });

            }
            Nebula.Logger.info('Task created: ' + taskToInsert.Id);
        } else {
            Nebula.Logger.error('taskToInsert is null, no task created.');
        }
        Nebula.Logger.info('Finishing');
        Nebula.Logger.saveLog();
        return response;
    }

    //input details that comes to apex from flow
    public class CEL_FlowCreateTaskInput {
        @InvocableVariable
        public String orderSummaryId;

        @InvocableVariable
        public String fulfillmentOrderId;

        @InvocableVariable
        public String orderDeliveryGroupSummaryId;

        @InvocableVariable
        public String whatId;

        @InvocableVariable
        public String whoId;

        @InvocableVariable
        public String ownerId;

        @InvocableVariable
        public String actionType;

        @InvocableVariable
        public String recordType;

        @InvocableVariable
        public String spokenLanguage;
    }
}