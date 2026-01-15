/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 11-09-2024
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   16-02-2024   Ismail Mallek   Initial Version
 **/
global with sharing class CEL_OMS_BAT006_FO_Create_EmailTracking implements Database.Batchable<sObject>, Schedulable {
    Datetime daysAgo = System.now().addDays(-10);
    List<String> listTemplate = new List<String>{ '051_FULFILLMENT_STILL_READY_FOR_PICKUP', '051_FULFILLMENT_STILL_FOR_PICKUP_HARM' };
    // constructor
    public CEL_OMS_BAT006_FO_Create_EmailTracking() {
    }

    public CEL_OMS_BAT006_FO_Create_EmailTracking(Datetime endDate) {
        this.daysAgo = endDate;
    }

    // Batchable Methods :
    global Database.QueryLocator start(Database.BatchableContext BC) {
        // Query to retrieve records with Status equal to 'Ready for Pickup' for the past 15 days

        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    Status,
                    CreatedDate,
                    (SELECT id, cel_fulfillment_order__c FROM Emails_Trackings__r WHERE cel_template__c IN :listTemplate),
                    OrderSummaryId
                FROM FulfillmentOrder
                WHERE cel_delivery_type__c = 'CC' AND Status = 'Ready for Pickup' AND cel_date_last_status_changed_rollup__c <= :daysAgo
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<FulfillmentOrder> records) {
        // Processing records retrieved
        List<FulfillmentOrder> fOForEmailTrackCreation = new List<FulfillmentOrder>();
        Map<String, OrderSummary> orderSummaryMap = new Map<String, OrderSummary>();
        Set<Id> orderSummaryIds = new Set<Id>();
        List<cel_email_tracking__c> emailTrackToInsert = new List<cel_email_tracking__c>();
        Map<String, CEL_OMS_Transactional_Email__mdt> transEmailMetaMap = new Map<String, CEL_OMS_Transactional_Email__mdt>();

        for (CEL_OMS_Transactional_Email__mdt transEmailMeta : CEL_OMS_Utils.getMetaForTemplateAllCanal('FULFILLMENT_STILL_READY_FOR_PICKUP')) {
            transEmailMetaMap.put(transEmailMeta.cel_saleschannel__c, transEmailMeta);
        }

        for (FulfillmentOrder fo : records) {
            if (fo.Emails_Trackings__r.size() == 0) {
                fOForEmailTrackCreation.add(fo);
                orderSummaryIds.add(fo.OrderSummaryId);
            }
        }

        // Retrieve OrderSummary records
        for (OrderSummary os : CEL_DM001_OrderSummary.getByIds(orderSummaryIds)) {
            orderSummaryMap.put(os.Id, os);
        }
        for (FulfillmentOrder fo : fOForEmailTrackCreation) {
            OrderSummary os = orderSummaryMap.get(fo.OrderSummaryId);
            CEL_OMS_Transactional_Email__mdt emailData = transEmailMetaMap.get(os.cel_sales_channel__c);
            if (emailData.cel_email_enabled__c == true && os.cel_email_disable__c == false ) {
                String template = (CEL_INV022_GetMetadataEmailTracking.containsCountry(emailData, os.cel_country_code__c))
                    ? emailData.cel_harmonized_email_template__c
                    : emailData.cel_email_template__c;
                if (template != null) {
                    cel_email_tracking__c emailTracking = new cel_email_tracking__c(
                        cel_template__c = template,
                        cel_status__c = 'READY TO SEND',
                        RecordTypeId = Schema.SObjectType.cel_email_tracking__c.getRecordTypeInfosByDeveloperName()
                            .get('CEL_EMAIL_OMS')
                            .getRecordTypeId(),
                        cel_fulfillment_order__c = fo.Id,
                        cel_order_summary__c = fo.OrderSummaryId,
                        cel_contact__c = os.Account.PersonContactId,
                        cel_account__c = os.AccountId,
                        cel_order_delivery_group_summary__c = os.OrderDeliveryGroupSummaries[0].Id,
                        cel_external_id__c = String.join(new List<String>{ template, os.Id, fo.Id }, '_')
                    );
                    emailTrackToInsert.add(emailTracking);
                }
            }
        }

            if (emailTrackToInsert.size() > 0)
                insert emailTrackToInsert;
    }

    global void finish(Database.BatchableContext BC) {
    }

    // Schedulable Methods
    global void execute(SchedulableContext sc) {
        CEL_OMS_BAT006_FO_Create_EmailTracking b = new CEL_OMS_BAT006_FO_Create_EmailTracking();
        Database.executeBatch(b, 200);
    }

    global static void schedule() {
        CEL_OMS_BAT006_FO_Create_EmailTracking batchSch = new CEL_OMS_BAT006_FO_Create_EmailTracking();
        String cronExp = '0 0 9 * * ?';
        System.schedule('Batch OMS create EmailTracking for FO ready for pickup', cronExp, batchSch);
    }
}