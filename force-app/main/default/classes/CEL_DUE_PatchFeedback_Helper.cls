public class CEL_DUE_PatchFeedback_Helper {
    static List<due__Tag__c> listTags = [
        SELECT Id, Name, due__InternalId__c, due__Kind__c
        FROM due__Tag__c
        WHERE due__Kind__c IN ('action_taken', 'root_cause')
    ];

    @Future(callout=true)
    public static void getFeedbacksFromTasks(String taskList) {
        List<Task> tasks = (List<Task>) JSON.deserialize(taskList, List<Task>.class);
        Set<Id> ids = new Set<Id>();
        for (Task aTask : tasks) {
            ids.add(aTask.cel_diduenjoy_feedback__c);
        }
        Map<Id, due__Diduenjoy_Feedback__c> mapFeedbacks = new Map<Id, due__Diduenjoy_Feedback__c>(
            [SELECT Id, due__InternalId__c FROM due__Diduenjoy_Feedback__c WHERE Id IN :ids AND due__InternalId__c != null]
        );
        callDueExternalAPI(mapFeedbacks, tasks);
    }
    public static HttpResponse callDueExternalAPI(Map <Id, due__Diduenjoy_Feedback__c> mapFeedbacks, List<Task> tasks){
        if (!FeatureManagement.checkPermission('bypassPatchFeedback') ) {
            for (Task aTask : tasks) {
                if (mapFeedbacks.containsKey(aTask.cel_diduenjoy_feedback__c)) {
                    try {
                        Http http = new Http();
                        HttpRequest request = new HttpRequest();
                        request.setEndpoint(CEL_Constants.patchFeedbackNamedCredentiel +'/'+ mapFeedbacks.get(aTask.cel_diduenjoy_feedback__c)?.due__InternalId__c);
                        request.setMethod('PATCH');
                        request.setTimeout(50000);
                        request.setBody(getWSBodyPatchFeedback(aTask));
                        return http.send(request);
                    } catch (System.CalloutException e) {
                        HttpResponse aResponse = new HttpResponse();
                        aResponse.setStatusCode(408);
                        aResponse.setBody(e.getMessage());
                        return aResponse;
                    }
                }
            }
        }
        return null;
    }

    /**Exemple of body
     * {
        "data": {
            "type": "answer_sets",
            "attributes": {
                "resolved": true, --> optional and will be true by default
                "resolver": "john.doe@example.com", --> optional
                "root_causes": ["ROOT-CAUSE-1-UUID", "ROOT-CAUSE-2-UUID"],
                "action_taken": ["ACTION-TAKEN-1-UUID", "ACTION-TAKEN-2-UUID"]
            }
        }
        }
     */
    public static String getWSBodyPatchFeedback(Task aTask) {
        // Create a JSON object representing your data
        List<String> rootCauses = new List<String>();
        List<String> actions = new List<String>();
        Map<String, String> RootCauseActionDueUID = new Map<String, String>();
        Map<String, Object> requestData = new Map<String, Object>();
        Map<String, Object> data = new Map<String, Object>();
        Map<String, Object> attributes = new Map<String, Object>();
        for (due__Tag__c aTag : listTags) {
            RootCauseActionDueUID.put(aTag.Name, aTag.due__InternalId__c);
        }
        if (!String.isEmpty(aTask.cel_root_cause__c) && System.Label.cel_task_type_bad_grade.contains(aTask.cel_customer_Task_Type__c)) {
            for (String aRootCause : aTask.cel_root_cause__c.split(';')) {
                if (RootCauseActionDueUID.containsKey(aRootCause)) {
                    rootCauses.add(RootCauseActionDueUID.get(aRootCause));
                }
            }
        }
        if (!String.isEmpty(aTask.cel_action_taken__c) && System.Label.cel_task_type_bad_grade.contains(aTask.cel_customer_Task_Type__c)) {
            for (String anAction : aTask.cel_action_taken__c.split(';')) {
                if (RootCauseActionDueUID.containsKey(anAction)) {
                    actions.add(RootCauseActionDueUID.get(anAction));
                }
            }
        }
        attributes.put('resolved', true);
        if (rootCauses.size() > 0) {
            attributes.put('root_causes', rootCauses);
        }
        if (actions.size() > 0) {
            attributes.put('action_taken', actions);
        }
        data.put('type', 'answer_sets');
        data.put('attributes', attributes);
        requestData.put('data', data);
        return json.serialize(requestData);
    }
}