public with sharing class CEL_INV030_EnqueueAuthEvent {
    @InvocableMethod(label='Payment Utils : Enqueue AuthEvent' description='Enqueue AuthEvent')
    public static List<String> enqueueAuthEvent_Invocable(List<EnqueueAuthEventInput> params) {
        Nebula.Logger.setScenario('CEL_INV030_EnqueueAuthEvent - enqueueAuthEvent_Invocable');
        List<String> response = new List<String>();
        try {
            for (EnqueueAuthEventInput param : params) {
                ID jobID = System.enqueueJob(new AdyenAuthorizationQueuable(param.event), 1);
                Nebula.Logger.info('Enqueued Adyen Authorization Job with ID: ' + jobID);
                response.add(jobID);
            }
        } catch (Exception e) {
            Nebula.Logger.error('Error Message : ', e);
            Nebula.Logger.error('Error StackTrace : ' + e.getStackTraceString());
        }
        Nebula.Logger.saveLog();
        return response;
    }

    public class EnqueueAuthEventInput {
        @InvocableVariable
        public cel_Payment_Result__e event;
    }
}