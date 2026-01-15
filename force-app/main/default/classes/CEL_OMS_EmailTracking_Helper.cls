/**
 * @description       :
 * @author            : Ahmed JOUINI
 * @group             :
 * @last modified on  : 18-09-2025
 * @last modified by  : Ahmed JOUINI
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   18-09-2025   Ahmed JOUINI   Initial Version
 **/
public with sharing class CEL_OMS_EmailTracking_Helper {
    @future
    public static void createIceTask(Set<Id> osIds) {
        List<OrderSummary> osList = CEL_DM001_OrderSummary.getByIds(osIds);
        Map<Id, OrderSummary> osMap = new Map<Id, OrderSummary>(osList);

        List<Task> listTaskToCreate = new List<Task>();
        Map<Id, Contact> osContactMap = buildOrderSummaryContactMap(osMap);
        Map<Id, Group> osGroupMap = buildOrderSummaryGroupMap(osMap);

        for (Id osId : osMap.keySet()) {
            OrderSummary aOrderSummary = osMap.get(osId);
            Contact aContact = osContactMap.get(osId);
            Group aGroup = osGroupMap.get(osId);
            // CREATE ICE TASK (Incorrect client email address)
            listTaskToCreate.add(createIceTask(aOrderSummary, aContact, aGroup));
        }
        if (!listTaskToCreate.isEmpty()) {
            insert listTaskToCreate;
        }
    }
    /**
     * @description
     * @author Ahmed JOUINI | 10-09-2025
     * @param List<cel_email_tracking__c> newList
     * @return Map<Id, OrderSummary>
     **/
    public static Set<Id> buildOrderSummaryIdSet(List<cel_email_tracking__c> newList) {
        Set<Id> orderSummaryIds = new Set<Id>();

        for (cel_email_tracking__c et : newList) {
            if (et.cel_order_summary__c != null) {
                orderSummaryIds.add(et.cel_order_summary__c);
            }
        }

        return orderSummaryIds;
    }
    /**
     * @description
     * @author Ahmed JOUINI | 12-09-2025
     * @param Map<Id OrderSummary> osMap
     * @return Map<Id, Contact>
     **/
    public static Map<Id, Contact> buildOrderSummaryContactMap(Map<Id, OrderSummary> osMap) {
        Map<Id, Contact> osContactMap = new Map<Id, Contact>();

        if (osMap == null || osMap.isEmpty()) {
            return osContactMap;
        }

        Set<String> saCodes = new Set<String>();
        Map<String, Id> osIdBySaCode = new Map<String, Id>();

        for (OrderSummary os : osMap.values()) {
            if (os.cel_purchase_sa__c != null) {
                saCodes.add(os.cel_purchase_sa__c);
                osIdBySaCode.put(os.cel_purchase_sa__c, os.Id);
            }
        }

        if (!saCodes.isEmpty()) {
            List<Contact> contactList = [
                SELECT Id, Name, cel_ext_sale_associate_code__c
                FROM Contact
                WHERE cel_ext_sale_associate_code__c IN :saCodes
            ];

            for (Contact c : contactList) {
                Id osId = osIdBySaCode.get(c.cel_ext_sale_associate_code__c);
                if (osId != null) {
                    osContactMap.put(osId, c);
                }
            }
        }

        return osContactMap;
    }

    /**
     * @description
     * @author Ahmed JOUINI | 17-09-2025
     * @param Map<Id OrderSummary> osMap
     * @return Map<Id, Group>
     **/
    public static Map<Id, Group> buildOrderSummaryGroupMap(Map<Id, OrderSummary> osMap) {
        Map<Id, Group> osGroupMap = new Map<Id, Group>();

        if (osMap == null || osMap.isEmpty()) {
            return osGroupMap;
        }

        // Load the map: CountryCode → QueueId
        Map<String, Id> countryQueueMap = CEL_OMS_Utils.getMapCountryCodesQueues();

        // Collect all QueueIds related to the provided OrderSummaries
        Set<Id> queueIds = new Set<Id>();
        for (OrderSummary os : osMap.values()) {
            if (String.isNotBlank(os.cel_country_code__c)) {
                Id queueId = countryQueueMap.get(os.cel_country_code__c);
                if (queueId != null) {
                    queueIds.add(queueId);
                }
            }
        }

        // Load the Group records for the collected QueueIds
        Map<Id, Group> groupsById = queueIds.isEmpty()
            ? new Map<Id, Group>()
            : new Map<Id, Group>(
                  [
                      SELECT Id, DeveloperName, Name
                      FROM Group
                      WHERE Id IN :queueIds
                  ]
              );

        // Build the final mapping: OrderSummary.Id → Group
        for (OrderSummary os : osMap.values()) {
            Id queueId = countryQueueMap.get(os.cel_country_code__c);
            if (queueId != null && groupsById.containsKey(queueId)) {
                osGroupMap.put(os.Id, groupsById.get(queueId));
            }
        }

        return osGroupMap;
    }

    /**
     * @description
     * @author Ahmed JOUINI | 17-09-2025
     * @param OrderSummary os
     * @param Contact c
     * @param Group g
     * @return Task
     **/
    public static Task createIceTask(OrderSummary orderSummary, Contact contact, Group grp) {
        if (orderSummary == null || grp == null) {
            return null;
        }

        Task newTask = CEL_OMS_Task_Helper.createTask(
            orderSummary,
            null,
            orderSummary.AccountId,
            contact != null ? contact.Id : null,
            grp != null ? grp.Id : null,
            orderSummary.cel_country_code__c,
            'ICE',
            'cel_clienteling_task',
            null
        );

        return newTask;
    }
}