public with sharing class CEL_INV029_GetInvoiceFromPaymentContext {
    @InvocableMethod(label='Payment Utils : Invoice Id' description='Get Invoice Id from Payment Context')
    public static List<String> getInvoiceIdFromPaymentContext_Invocable(List<String> params) {
        Nebula.Logger.setScenario('CEL_INV029_GetInvoiceFromPaymentContext - getInvoiceIdFromPaymentContext_Invocable');
        List<String> response = new List<String>();
        try {
            for (String param : params) {
                Nebula.Logger.info('Payment Context' + param);
                String invoiceId = PaymentUtils.getFieldFromClientContext(param, 'invoiceId');
                if (String.isNotBlank(invoiceId)) {
                    Nebula.Logger.info('Invoice Id' + invoiceId);
                    response.add(invoiceId);
                }
            }
        } catch (Exception e) {
            Nebula.Logger.error('Error Message : ', e);
            Nebula.Logger.error('Error StackTrace : ' + e.getStackTraceString());
        }
        Nebula.Logger.saveLog();
        return response;
    }
}