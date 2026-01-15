public with sharing class PaymentEventParams {
    public CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem event { get; set; }
    public Id relatedRecordId { get; set; }
    public String eventType { get; set; }
    public String processExceptionType { get; set; }
    public String result { get; set; }
    public Id invoiceId { get; set; }
    public Id orderPaymentSummaryId { get; set; }
    public Id orderSummaryId { get; set; }
    public String message { get; set; }

    // Private constructor (only builder can create)
    private PaymentEventParams() {
    }

    // Builder class
    public class Builder {
        private PaymentEventParams paramsInstance;

        public Builder() {
            paramsInstance = new PaymentEventParams();
        }

        public Builder withEvent(CEL_WRP007_PaymentNotificationResp.cls_NotificationRequestItem value) {
            paramsInstance.event = value;
            return this;
        }

        public Builder withRelatedRecordId(Id value) {
            paramsInstance.relatedRecordId = value;
            return this;
        }

        public Builder withEventType(String value) {
            paramsInstance.eventType = value;
            return this;
        }

        public Builder withResult(String result) {
            paramsInstance.result = result;
            return this;
        }

        public Builder withProcessExceptionType(String value) {
            paramsInstance.processExceptionType = value;
            return this;
        }

        public Builder withInvoiceId(Id value) {
            paramsInstance.invoiceId = value;
            return this;
        }

        public Builder withOrderPaymentSummaryId(Id value) {
            paramsInstance.orderPaymentSummaryId = value;
            return this;
        }

        public Builder withOrderSummaryId(Id value) {
            paramsInstance.orderSummaryId = value;
            return this;
        }

        public Builder withMessage(String value) {
            paramsInstance.message = value;
            return this;
        }

        public PaymentEventParams build() {
            return paramsInstance;
        }
    }
}