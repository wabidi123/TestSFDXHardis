public class CEL_TransactionLineTriggerHandler extends TriggerHandler {
    private List<cel_Transaction_Line__c> newItems;
    public CEL_TransactionLineTriggerHandler() {
        this.newItems = (List<cel_Transaction_Line__c>) Trigger.new;
    }
    public override String getHandlerName() {
        return 'CEL_TransactionLineTriggerHandler';
    }
    public override void beforeInsert() {
        Set<id> AccountIds = new Set<id>();
        Map<String, cel_tracking_line__c> mapTrackLine = new Map<String, cel_tracking_line__c>();
        Set<String> transListSKU = new Set<String>();
        Set<id> transListIDS = new Set<id>();
        Map<String, user> mapContactUser = CEL_UserMgr.getMapContactsUsers();
        for (cel_Transaction_Line__c t : newItems) {
            if (t.cel_transaction_record_type__c != null && !t.cel_transaction_record_type__c.equals('Reservation')) {
                if (t.cel_customer_ID__c != null) {
                    AccountIds.add(t.cel_customer_ID__c);
                }
            }
            if (t.cel_transaction__c != null) {
                transListIDS.add(t.cel_transaction__c);
            }
            if (t.cel_id_sku__c != null) {
                transListSKU.add(t.cel_id_sku__c);
            }
        }
        //Event Turnover
        Map<id, List<Event>> MapAccountEvents = new Map<id, List<Event>>();
        List<Account> accountToProceed = [
            SELECT
                id,
                name,
                (
                    SELECT
                        id,
                        subject,
                        cel_appointment_turnover__c,
                        StartDateTime,
                        cel_local_date__c,
                        Location,
                        cel_Event_Store_Location__c,
                        createddate,
                        OwnerId,
                        type,
                        EndDateTime
                    FROM Events
                    WHERE cel_Activity_Status__c != 'NOTD' AND type != 'CIN'
                    ORDER BY StartDateTime DESC
                )
            FROM account
            WHERE id IN :AccountIds
        ];
        for (Account aAccount : accountToProceed) {
            if (aAccount.Events.size() > 0 && !aAccount.Events.isempty()) {
                MapAccountEvents.put(aAccount.id, aAccount.Events);
            }
        }

        Map<Event, Double> eventTurnover = new Map<Event, Double>();
        List<Event> eventToUpdate = new List<Event>();

        // Campaign Turnover

        Map<cel_Campaign_Member_Status__c, Double> CMScampaignDirectSales = new Map<cel_Campaign_Member_Status__c, Double>();
        Map<id, Double> campaignDirectSales = new Map<id, Double>();

        Map<cel_Campaign_Member_Status__c, Double> CMSeventDirectSales = new Map<cel_Campaign_Member_Status__c, Double>();
        Map<id, Double> eventDirectSales = new Map<id, Double>();

        Map<cel_Campaign_Member_Status__c, Double> CMSeventFullDirectSales = new Map<cel_Campaign_Member_Status__c, Double>();
        Map<id, Double> eventFullDirectSales = new Map<id, Double>();

        Map<Id, cel_Campaign_Member_Status__c> MapCampaignMembereStatustToProceed = new Map<Id, cel_Campaign_Member_Status__c>();
        List<cel_Campaign_Member_Status__c> CampaingMemberStatustToUpdate = new List<cel_Campaign_Member_Status__c>();
        List<Campaign> campaignToUpdate = new List<Campaign>();
        List<cel_Campaign_Member_Status__c> CampaignMembereStatustToProceed = [
            SELECT
                id,
                cel_Member_Name__c,
                cel_turnover__c,
                cel_Campaign__r.cel_TotalDirectSales__c,
                cel_Campaign__c,
                cel_Contacted__c,
                cel_show_up__c,
                cel_event_direct_sales__c,
                cel_event_full_direct_sales__c,
                cel_Campaign__r.StartDate,
                cel_Campaign__r.EndDate,
                cel_date_of_contact__c,
                cel_Campaign__r.cel_Task_Due_Date__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_Member_Name__c IN :AccountIds AND (cel_Contacted__c = TRUE OR cel_show_up__c = TRUE)
        ];

        for (cel_Campaign_Member_Status__c aCms : CampaignMembereStatustToProceed) {
            MapCampaignMembereStatustToProceed.put(aCms.cel_Member_Name__c, aCms);
        }

        for (cel_Transaction_Line__c t : newItems) {
            Event e;
            if (MapAccountEvents.get(t.cel_customer_ID__c) != null) {
                e = getTurnoverEvent(MapAccountEvents.get(t.cel_customer_ID__c), mapContactUser, t);
            }

            if (e != null) {
                if (eventTurnover.containsKey(e)) {
                    Double turnover = eventTurnover.get(e);
                    eventTurnover.put(e, t.cel_net_value_local_tax_inc_eur__c + turnover);
                } else {
                    eventTurnover.put(e, t.cel_net_value_local_tax_inc_eur__c);
                }
                t.cel_Appointment_ID__c = e.id;
            }

            if (CampaignMembereStatustToProceed.size() > 0) {
                for (cel_Campaign_Member_Status__c aCms : CampaignMembereStatustToProceed) {
                    if (aCms.cel_Member_Name__c.equals(t.cel_customer_ID__c)) {
                        // campaignDirectSales To Caclulate
                        if (
                            aCms.cel_Contacted__c &&
                            aCms.cel_date_of_contact__c != null &&
                            aCms.cel_date_of_contact__c < t.cel_transaction_real_date__c &&
                            aCms.cel_date_of_contact__c.adddays(30) > t.cel_transaction_real_date__c
                        ) {
                            double InitailTurnover;
                            InitailTurnover = aCms.cel_turnover__c != null ? aCms.cel_turnover__c : 0;
                            if (CMScampaignDirectSales.containsKey(aCms)) {
                                Double turnover = CMScampaignDirectSales.get(aCms);
                                CMScampaignDirectSales.put(aCms, t.cel_net_value_local_tax_inc_eur__c + turnover);
                            } else {
                                CMScampaignDirectSales.put(aCms, t.cel_net_value_local_tax_inc_eur__c + InitailTurnover);
                            }
                        }
                        // EventDirectSDales To Caclulate
                        if (aCms.cel_show_up__c) {
                            if (
                                aCms.cel_Campaign__r.StartDate < t.cel_transaction_real_date__c &&
                                t.cel_transaction_real_date__c < aCms.cel_Campaign__r.EndDate
                            ) {
                                double InitailEventDirectSales;
                                InitailEventDirectSales = aCms.cel_event_direct_sales__c != null ? aCms.cel_event_direct_sales__c : 0;
                                if (CMSeventDirectSales.containsKey(aCms)) {
                                    Double turnover = CMSeventDirectSales.get(aCms);
                                    CMSeventDirectSales.put(aCms, t.cel_net_value_local_tax_inc_eur__c + turnover);
                                } else {
                                    CMSeventDirectSales.put(aCms, t.cel_net_value_local_tax_inc_eur__c + InitailEventDirectSales);
                                }
                            }
                            // EventFullDirectSDales To Caclulate
                            if (
                                aCms.cel_Campaign__r.StartDate < t.cel_transaction_real_date__c &&
                                t.cel_transaction_real_date__c < aCms.cel_Campaign__r.EndDate.adddays(15)
                            ) {
                                double InitailEventFullDirectSales;
                                InitailEventFullDirectSales = aCms.cel_event_full_direct_sales__c != null ? aCms.cel_event_full_direct_sales__c : 0;
                                if (CMSeventFullDirectSales.containsKey(aCms)) {
                                    Double turnover = CMSeventFullDirectSales.get(aCms);
                                    CMSeventFullDirectSales.put(aCms, t.cel_net_value_local_tax_inc_eur__c + turnover);
                                } else {
                                    CMSeventFullDirectSales.put(aCms, t.cel_net_value_local_tax_inc_eur__c + InitailEventFullDirectSales);
                                }
                            }
                        }
                    }
                }
            }
        }

        Map<id, Campaign> mapCampaingtToUpdate = new Map<id, Campaign>();
        Map<id, cel_Campaign_Member_Status__c> mapCampaingMemberStatustToUpdate = new Map<id, cel_Campaign_Member_Status__c>();

        for (cel_Campaign_Member_Status__c CampId : CMScampaignDirectSales.keySet()) {
            cel_Campaign_Member_Status__c CampaignMemUpdate = new cel_Campaign_Member_Status__c(
                id = CampId.id,
                cel_Turnover__c = CMScampaignDirectSales.get(CampId)
            );
            mapCampaingMemberStatustToUpdate.put(CampId.id, CampaignMemUpdate);
        }

        for (cel_Campaign_Member_Status__c CampId : CMSeventDirectSales.keySet()) {
            cel_Campaign_Member_Status__c CampaignMemUpdate;
            if (mapCampaingMemberStatustToUpdate.containsKey(CampId.id)) {
                CampaignMemUpdate = mapCampaingMemberStatustToUpdate.get(CampId.id);
                CampaignMemUpdate.cel_event_direct_sales__c = CMSeventDirectSales.get(CampId);
            } else {
                CampaignMemUpdate = new cel_Campaign_Member_Status__c(id = CampId.id, cel_event_direct_sales__c = CMSeventDirectSales.get(CampId));
            }
            mapCampaingMemberStatustToUpdate.put(CampId.id, CampaignMemUpdate);
        }

        for (cel_Campaign_Member_Status__c CampId : CMSeventFullDirectSales.keySet()) {
            cel_Campaign_Member_Status__c CampaignMemUpdate;
            if (mapCampaingMemberStatustToUpdate.containsKey(CampId.id)) {
                CampaignMemUpdate = mapCampaingMemberStatustToUpdate.get(CampId.id);
                CampaignMemUpdate.cel_event_full_direct_sales__c = CMSeventFullDirectSales.get(CampId);
            } else {
                CampaignMemUpdate = new cel_Campaign_Member_Status__c(
                    id = CampId.id,
                    cel_event_direct_sales__c = CMSeventFullDirectSales.get(CampId)
                );
            }
            mapCampaingMemberStatustToUpdate.put(CampId.id, CampaignMemUpdate);
        }

        for (cel_Campaign_Member_Status__c cmp : mapCampaingMemberStatustToUpdate.values()) {
            CampaingMemberStatustToUpdate.add(cmp);
        }

        if (CampaingMemberStatustToUpdate.size() > 0) {
            update CampaingMemberStatustToUpdate;
        }

        for (Event bEvent : eventTurnover.keySet()) {
            if (bEvent.cel_appointment_turnover__c != null) {
                bEvent.cel_appointment_turnover__c = bEvent.cel_appointment_turnover__c + eventTurnover.get(bEvent);
            } else {
                bEvent.cel_appointment_turnover__c = eventTurnover.get(bEvent);
            }
            eventToUpdate.add(bEvent);
        }
        if (eventToUpdate.size() > 0) {
            update eventToUpdate;
        }
        Map<id, cel_transaction__c> mapTransId = new Map<id, cel_transaction__c>(
            [SELECT id, cel_AccountId__c FROM cel_transaction__c WHERE id IN :transListIDS]
        );
        List<cel_tracking_line__c> trackingLines = [
            SELECT
                id,
                createdDate,
                cel_tracking_status__c,
                cel_sku__c,
                cel_store_code__c,
                cel_customer__c,
                cel_tracking_line_turnover__c,
                cel_customer_creation_date__c
            FROM cel_tracking_line__c
            WHERE cel_sku__c IN :transListSKU AND cel_customer__c IN :AccountIds AND cel_tracking_line_turnover__c = NULL
        ];
        for (cel_tracking_line__c tl : trackingLines) {
            String key = String.join(new List<String>{ tl.cel_customer__c, tl.cel_sku__c, tl.cel_store_code__c }, '-');
            mapTrackLine.put(key, tl);
        }
        Map<id, cel_tracking_line__c> tlsToUpdate = new Map<id, cel_tracking_line__c>();
        for (cel_Transaction_Line__c wl : newItems) {
            String key = String.join(
                new List<String>{ mapTransId.get(wl.cel_transaction__c).cel_AccountId__c, wl.cel_id_sku__c, wl.cel_store_name__c },
                '-'
            );
            cel_tracking_line__c traLine = mapTrackLine.get(key);
            if (traLine != null && traLine.cel_sku__c == wl.cel_id_sku__c && traLine.cel_store_code__c == wl.cel_store_name__c) {
                Integer monthDiff;
                if (wl.cel_transaction_real_date__c > traLine.cel_customer_creation_date__c) {
                    monthDiff = traLine.cel_customer_creation_date__c.date().monthsBetween(wl.cel_transaction_real_date__c.date());
                    if (wl.cel_transaction_real_date__c.date().day() > traLine.cel_customer_creation_date__c.date().day()) {
                        monthDiff++;
                    }
                }
                if (monthDiff <= 3) {
                    if (traLine.cel_tracking_line_turnover__c != null) {
                        traLine.cel_tracking_line_turnover__c = traLine.cel_tracking_line_turnover__c + wl.cel_net_value_local_tax_inc_eur__c;
                    } else {
                        traLine.cel_tracking_line_turnover__c = wl.cel_net_value_local_tax_inc_eur__c;
                    }

                    tlsToUpdate.put(traLine.Id, traLine);
                }
            }
        }
        if (tlsToUpdate.size() > 0) {
            update tlsToUpdate.values();
        }
    }
    
    public override void afterInsert() {
        linkAbandProdToTranLine();
        setWishlistLineTurnover();   
    }
    public static Event getTurnoverEvent(list<Event> events, Map<String, User> mapContactUser, cel_Transaction_Line__c t) {
        Event SecondConditonEV;
        boolean FirstTime = false;

        for (Event aEvent : events) {
            if (
                t.cel_transaction_real_date__c != null &&
                aEvent.cel_local_date__c != null &&
                (aEvent.cel_local_date__c < t.cel_transaction_real_date__c ||
                aEvent.cel_local_date__c == t.cel_transaction_real_date__c) &&
                t.cel_transaction_real_date__c < aEvent.cel_local_date__c.addDays(6) &&
                mapContactUser.get(t.cel_sale_associate__c) != null &&
                mapContactUser.get(t.cel_sale_associate__c).id == aEvent.OwnerId
            ) {
                return SecondConditonEV = aEvent;
            }
            if (
                t.cel_transaction_real_date__c != null &&
                aEvent.cel_local_date__c != null &&
                (aEvent.cel_local_date__c < t.cel_transaction_real_date__c ||
                aEvent.cel_local_date__c == t.cel_transaction_real_date__c) &&
                t.cel_transaction_real_date__c < aEvent.cel_local_date__c.addDays(6) &&
                (t.cel_store_name__c != null &&
                aEvent.cel_Event_Store_Location__c != null &&
                t.cel_store_name__c.equals(aEvent.cel_Event_Store_Location__c)) &&
                FirstTime == false
            ) {
                SecondConditonEV = aEvent;
                FirstTime = true;
            }
        }
        return SecondConditonEV;
    }

    private void linkAbandProdToTranLine() {
        List<cel_abandoned_product__c> listAbanProdToUpdate = new List<cel_abandoned_product__c>();

        Set<id> accountIds = new Set<id>();
        Set<Id> productsIds = new Set<Id>();
        Set<String> stores = new Set<String>();
        Map<Id, String> productsColors = new Map<Id, String>();

        for (cel_Transaction_Line__c trLine : newItems) {
            if (trLine.cel_transaction_record_type__c != null && trLine.cel_transaction_record_type__c.equals('Sales Movement')) {
                if (trLine.cel_customer_ID__c != null) {
                    accountIds.add(trLine.cel_customer_ID__c);
                }
                if (trLine.cel_Product2Id__c != null) {
                    productsIds.add(trLine.cel_Product2Id__c);
                }
                if (trLine.cel_store_name__c != null) {
                    stores.add(trLine.cel_store_name__c);
                }
            }
        }

        List<Product2> products = [SELECT Id, cel_color_gen_code__c FROM Product2 WHERE Id IN :productsIds];
        for (Product2 aProduct : products) {
            productsColors.put(aProduct.Id, aProduct.cel_color_gen_code__c);
        }

        List<cel_abandoned_product__c> abandProducts = [
            SELECT
                Id,
                cel_customer_id__c,
                cel_transaction_line_id__c,
                cel_store_id__r.cel_store_code_Y2__c,
                cel_abandon_product_date__c,
                cel_product_id__c,
                cel_product_id__r.cel_color_gen_code__c
            FROM cel_abandoned_product__c
            WHERE
                cel_transaction_line_id__c = NULL
                AND cel_customer_id__c IN :accountIds
                AND cel_store_id__r.cel_store_code_Y2__c IN :stores
                AND cel_product_id__r.cel_color_gen_code__c IN :productsColors.values()
        ];

        for (cel_Transaction_Line__c wl : newItems) {
            if (wl.cel_transaction_record_type__c != null && wl.cel_transaction_record_type__c.equals('Sales Movement')) {
                for (cel_abandoned_product__c abandProduct : abandProducts) {
                    if (
                        abandProduct.cel_transaction_line_id__c == null &&
                        abandProduct.cel_customer_id__c == wl.cel_customer_ID__c &&
                        abandProduct.cel_store_id__r.cel_store_code_Y2__c == wl.cel_store_name__c &&
                        abandProduct.cel_product_id__r?.cel_color_gen_code__c == productsColors.get(wl.cel_Product2Id__c) &&
                        checkDateDiff(wl.cel_transaction_real_date__c, abandProduct.cel_abandon_product_date__c)
                    ) {
                        abandProduct.cel_transaction_line_id__c = wl.Id;
                        cel_abandoned_product__c abandonProduct = new cel_abandoned_product__c(
                            Id = abandProduct.Id,
                            cel_transaction_line_id__c = wl.Id
                        );
                        listAbanProdToUpdate.add(abandonProduct);
                    }
                }
            }
        }

        if (listAbanProdToUpdate.size() > 0) {
            updateAbandonedProduct(JSON.serialize(listAbanProdToUpdate));
        }
    }

    @Future
    public static void updateAbandonedProduct(String mapAbandProduct) {
        List<cel_abandoned_product__c> abandProdListToUpdate = (List<cel_abandoned_product__c>) JSON.deserialize(
            mapAbandProduct,
            List<cel_abandoned_product__c>.class
        );
        update abandProdListToUpdate;
    }

    public static boolean checkDateDiff(Datetime transDate, DateTime abandDate) {
        if (
            abandDate < transDate &&
            abandDate.Date().daysBetween(transDate.Date()) <= 90
        ) {
            return true;
        }
        return false;
    }

    private void setWishlistLineTurnover() {
        Set<String> transListSKU = new Set<String>();
        Set<id> accountIds = new Set<id>();
        Set<String> stores = new Set<String>();
        List<cel_wishlist_line__c> wishlistLinesToUpdate = new List<cel_wishlist_line__c>();
        Map<String, Decimal> turnovers = new Map<String, Decimal>();
        for (cel_Transaction_Line__c trLine : newItems) {
            if (
                trLine.cel_transaction_record_type__c != null &&
                trLine.cel_transaction_record_type__c.equals('Sales Movement') &&
                !String.isEmpty(trLine.cel_id_sku__c) &&
                !String.isEmpty(trLine.cel_customer_ID__c) &&
                !String.isEmpty(trLine.cel_store_name__c)
            ) {
                transListSKU.add(trLine.cel_id_sku__c);
                accountIds.add((Id) trLine.cel_customer_ID__c);
                stores.add(trLine.cel_store_name__c);
                String key = String.join(new List<String>{ (Id) trLine.cel_customer_ID__c, trLine.cel_id_sku__c, trLine.cel_store_name__c }, '_');
                turnovers.put(key, trLine.cel_net_value_local_tax_inc_eur__c);
            }
        }
        List<cel_wishlist_line__c> wishlistLines = [
            SELECT
                Id,
                cel_wishlist_line_turnover__c,
                cel_SKU_SEA__c,
                cel_related_wishlist__c,
                cel_related_wishlist__r.cel_ms_tracking__c,
                cel_related_wishlist__r.cel_customer__c
            FROM cel_wishlist_line__c
            WHERE
                cel_related_wishlist__r.cel_customer__c IN :accountIds
                AND cel_related_wishlist__r.cel_ms_tracking__c IN :stores
                AND cel_SKU_SEA__c IN :transListSKU
                AND createdDate = LAST_n_DAYS:30
        ];
        for (cel_wishlist_line__c aWishLine : wishlistLines) {
            String key = String.join(
                new List<String>{
                    aWishLine.cel_related_wishlist__r.cel_customer__c,
                    aWishLine.cel_SKU_SEA__c,
                    aWishLine.cel_related_wishlist__r.cel_ms_tracking__c
                },
                '_'
            );
            if (turnovers.containsKey(key)) {
                aWishLine.cel_wishlist_line_turnover__c = turnovers.get(key);
                wishlistLinesToUpdate.add(aWishLine);
            }
        }
        if (wishlistLinesToUpdate.size() > 0) {
            updateWishlistLineTurnover(JSON.serialize(wishlistLinesToUpdate));
        }
    }

    @Future
    public static void updateWishlistLineTurnover(String wishlistLinesToUpdate) {
        List<cel_wishlist_line__c> listToUpdate = (List<cel_wishlist_line__c>) JSON.deserialize(wishlistLinesToUpdate, List<cel_wishlist_line__c>.class);
        update listToUpdate;
    }
}