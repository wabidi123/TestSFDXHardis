public class CEL_DUE_TaggingTriggerHandler extends TriggerHandler {
    private List<due__Tagging__c> newList;
    private Map<Id, due__Tagging__c> itemMap;
    public CEL_DUE_TaggingTriggerHandler() {
        this.newList = (List<due__Tagging__c>) Trigger.new;
        this.itemMap = (Map<Id, due__Tagging__c>) Trigger.newMap;
    }

    public override String getHandlerName() {
        return 'CEL_DUE_TaggingTriggerHandler';
    }

    /**
     * Trigger handle on after insert
     */
    public override void afterInsert() {
        Set<Task> taskToUpdate = new Set<Task>();
        Map<Id, Task> aMap = new Map<Id, Task>();
        Set<Id> idsFeedbacks = new Set<Id>();
        for (due__Tagging__c aTagging : newList) {
            idsFeedbacks.add(aTagging.due__Diduenjoy_Feedback__c);
        }
        List<Task> tasks = [
            SELECT Id, cel_Activity_Status__c, cel_action_taken__c, cel_root_cause__c, cel_diduenjoy_feedback__c
            FROM Task
            WHERE cel_diduenjoy_feedback__c IN :idsFeedbacks AND cel_Activity_Status__c = 'DONE' AND cel_customer_Task_Type__c IN ('VOC-BG-DUE-RET','VOC-BG-DUE-ASQ')
        ];
        for (Task aTask : tasks) {
            aMap.put(aTask.cel_diduenjoy_feedback__c, aTask);
        }
        for (due__Tagging__c aTagging : newList) {
            if (aMap.containsKey(aTagging.due__Diduenjoy_Feedback__c)) {
                Task aTask = aMap.get(aTagging.due__Diduenjoy_Feedback__c);
                Set<String> rootCauseSet = new Set<String>(aTask.cel_root_cause__c != null ? aTask.cel_root_cause__c.split(';') : new List<String>());
                Set<String> actionTakenSet = new Set<String>(aTask.cel_action_taken__c != null ? aTask.cel_action_taken__c.split(';') : new List<String>());
        
                if (aTagging.due__Kind__c == 'root_cause' && !rootCauseSet.contains(aTagging.Name)) {
                    aTask.cel_root_cause__c = aTask.cel_root_cause__c != null
                        ? String.join(new List<String>{ aTask.cel_root_cause__c, aTagging.Name }, ';')
                        : aTagging.Name;
                } else if (aTagging.due__Kind__c == 'action_taken' && !actionTakenSet.contains(aTagging.Name)) {
                    aTask.cel_action_taken__c = aTask.cel_action_taken__c != null
                        ? String.join(new List<String>{ aTask.cel_action_taken__c, aTagging.Name }, ';')
                        : aTagging.Name;
                }
                taskToUpdate.add(aTask);
            }
        }
        if (taskToUpdate.size() > 0) {
            closeBadGradeTasks(JSON.serialize(taskToUpdate));
        }
    }

    @Future
    public static void closeBadGradeTasks(String tasks) {
        List<Task> tasksToUpdate = (List<Task>) JSON.deserialize(tasks, List<Task>.class);
        update tasksToUpdate;
    }
}