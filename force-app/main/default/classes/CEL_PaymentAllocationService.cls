public with sharing class CEL_PaymentAllocationService {

    public static void createPaymentAllocation(String orderSummaryId) {
        List<OrderPaymentSummary> orderPaymentSummaries = CEL_DM014_OrderPaymentSummary.getByOrderSumOrderedByBalanceAmount(orderSummaryId);
        List<FulfillmentOrder> fulfillmentOrders = CEL_DM003_FulfillmentOrder.getFOForPaymentAlloc(orderSummaryId);
                
        List<PaymentWrapper> summaries = new List<PaymentWrapper>();
        for (OrderPaymentSummary orderPaymentSummary : orderPaymentSummaries) {
            Double amountToAlloc = orderPaymentSummary.BalanceAmount - orderPaymentSummary.cel_allocated_amount__c;
            summaries.add(new PaymentWrapper(orderPaymentSummary.Id, amountToAlloc));
        }
        
        // FO Ids
        Set<String> foIds = new Set<String>();
        for (FulfillmentOrder fo : fulfillmentOrders) {
            foIds.add(fo.Id);
        }
        
        // Ids Of FO Allocated
        Set<String> allocatedFoIds = new Set<String>();
        for (cel_payment_alloc__c payAlloc : [
            SELECT Id, cel_fulfillment_order__c
            FROM cel_payment_alloc__c
            WHERE cel_fulfillment_order__c IN :foIds AND cel_status__c = 'Active'
        ]) {
            allocatedFoIds.add(payAlloc.cel_fulfillment_order__c);
        }

        Map<String, List<PaymentWrapper>> allocations = new Map<String, List<PaymentWrapper>>();
        
        for (FulfillmentOrder fo : fulfillmentOrders) {
            if (!allocatedFoIds.contains(fo.Id)) {
                List<PaymentWrapper> allocationWrappers = new List<PaymentWrapper>();
                allocations.put(fo.Id, allocationWrappers);
                
                allocatePayments(fo, summaries, allocationWrappers);
            }
        }
        saveAllocations(allocations);
    }

    public static void allocatePayments(FulfillmentOrder fulfillmentOrder, List<PaymentWrapper> summaryWrappers, List<PaymentWrapper> allocationWrappers) {
        Double amountToAllocate = fulfillmentOrder.GrandTotalAmount;

        for (PaymentWrapper summaryWrapper : summaryWrappers) {
            if (summaryWrapper.amount <= 0) {
                continue;
            }

            if (summaryWrapper.amount > amountToAllocate) {
                allocate(allocationWrappers, summaryWrapper, amountToAllocate);
                break; // we're done, nothing more to allocate
            }

            // now decrement and move to the next one
            amountToAllocate -= summaryWrapper.amount;

            // otherwise allocate as much as we can
            allocate(allocationWrappers, summaryWrapper, summaryWrapper.amount);
        }
    }

    public static void allocate(List<PaymentWrapper> allocationWrappers, PaymentWrapper summaryWrapper, Double amount) {
        allocationWrappers.add(new PaymentWrapper(summaryWrapper.paymentSummaryId, amount));
        summaryWrapper.amount -= amount;
    }
    
    public static void saveAllocations(Map<String, List<PaymentWrapper>> allocations) {
        List<cel_payment_alloc__c> paymentAllocations = new List<cel_payment_alloc__c>();
        for (String foId : allocations.keySet()) {
            for (PaymentWrapper wrapper : allocations.get(foId)) {
                paymentAllocations.add(new cel_payment_alloc__c(
                    cel_fulfillment_order__c = foId,
                    cel_order_payment_summary__c = wrapper.paymentSummaryId,
                    cel_allocated_amount__c = wrapper.amount,
                    cel_type__c = 'Fulfillment'
                ));
            }
        }
        
        insert paymentAllocations;
    }

    public class PaymentWrapper {
        Id paymentSummaryId;
        Double amount;

        public PaymentWrapper(Id paymentSummaryId, Double amount) {
            this.paymentSummaryId = paymentSummaryId;
            this.amount = amount;
        }
    }
}