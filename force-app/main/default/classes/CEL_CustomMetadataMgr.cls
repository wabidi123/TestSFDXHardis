public class CEL_CustomMetadataMgr {
    /**
     * getRelatedTaskCustomMetadata: get the related custom metadata of the task
     * @param  {String}  api name of the custom metadata
     * @return cel_email_task__mdt
     */
    public static cel_email_task__mdt getRelatedTaskCustomMetadata(String apiName) {
        cel_email_task__mdt[] taskCustomMetadataList = new List<cel_email_task__mdt>();
        cel_email_task__mdt taskCustomMetadata = new cel_email_task__mdt();
        taskCustomMetadataList = [
            SELECT
                Id,
                DeveloperName,
                cel_end_date__c,
                cel_marked_on_entry__c,
                cel_priority__c,
                cel_start_date__c,
                cel_task__c,
                cel_description__c,
                cel_description_JPN__c,
                cel_task_CHN_TR__c,
                cel_task_JPN__c,
                cel_type__c,
                cel_task_CHN__c,
                cel_description_CHN__c,
                cel_task_KOR__c,
                cel_description_KOR__c,
                cel_description_CHN_TR__c,
                cel_due_date__c
            FROM cel_email_task__mdt
            WHERE DeveloperName = :apiName
            LIMIT 1
        ];

        if (taskCustomMetadataList != null && taskCustomMetadataList.size() > 0) {
            taskCustomMetadata = taskCustomMetadataList.get(0);
        }

        return taskCustomMetadata;
    }

    /**
     * getConcernedSegmentSet: get the related segments set tp the tasl
     * @param  {Id}  id of the custom metadata email task
     * @return Set<String>
     */
    public static Set<String> getConcernedSegmentSet(Id metadataId) {
        Set<String> concernedSegmentList = new Set<String>();

        List<cel_metadata_segment_map__mdt> listOfMapRelatedToMetadata = new List<cel_metadata_segment_map__mdt>();

        listOfMapRelatedToMetadata = [
            SELECT Id, DeveloperName, cel_related_segment__c, cel_Email_Task__c
            FROM cel_metadata_segment_map__mdt
            WHERE cel_Email_Task__c = :metadataId
        ];

        if (listOfMapRelatedToMetadata != null && !listOfMapRelatedToMetadata.isEmpty()) {
            for (cel_metadata_segment_map__mdt metadataSegmentMap : listOfMapRelatedToMetadata) {
                concernedSegmentList.add(metadataSegmentMap.cel_related_segment__c);
            }
        }

        return concernedSegmentList;
    }

    public static Map<String, cel_email_task__mdt> getMapMetadatas() {
        Map<String, cel_email_task__mdt> taskMetadataMap = new Map<String, cel_email_task__mdt>();
        cel_email_task__mdt[] taskCustomMetadataList = new List<cel_email_task__mdt>();
        taskCustomMetadataList = [
            SELECT
                Id,
                DeveloperName,
                cel_end_date__c,
                cel_marked_on_entry__c,
                cel_priority__c,
                cel_start_date__c,
                cel_task__c,
                cel_description__c,
                cel_description_JPN__c,
                cel_task_CHN_TR__c,
                cel_task_JPN__c,
                cel_type__c,
                cel_task_CHN__c,
                cel_description_CHN__c,
                cel_task_KOR__c,
                cel_description_KOR__c,
                cel_description_CHN_TR__c,
                cel_due_date__c
            FROM cel_email_task__mdt
        ];

        for (cel_email_task__mdt customMetadata : taskCustomMetadataList) {
            if (customMetadata.DeveloperName.contains('cel_birthday_vip')) {
                taskMetadataMap.put('birthday_vip_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_brand_birthday')) {
                taskMetadataMap.put('brand_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_Downgrade_Alert_Premium_Repeater')) {
                taskMetadataMap.put('downgrade_prerep_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_Downgrade_Alert_VIC')) {
                taskMetadataMap.put('downgrade_vic_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_Downgrade_Alert_VVIC')) {
                taskMetadataMap.put('downgrade_vvic_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_Good_Grade_Alert')) {
                taskMetadataMap.put('good_grade_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_second_visit')) {
                taskMetadataMap.put('second_visit_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_sleepy_alert')) {
                taskMetadataMap.put('sleepy_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_welcome')) {
                taskMetadataMap.put('welcome_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_prospect')) {
                taskMetadataMap.put('prospect_meta', customMetadata);
            }

            if (customMetadata.DeveloperName.contains('Follow_up_Reservation')) {
                taskMetadataMap.put('Reservation_meta', customMetadata);
            }

            if (customMetadata.DeveloperName.contains('cel_perfume_conversion')) {
                taskMetadataMap.put('parfum_meta', customMetadata);
            }

            if (customMetadata.DeveloperName.contains('cel_welc_for_perfu')) {
                taskMetadataMap.put('welcome_parfum_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_perfume_Refill')) {
                taskMetadataMap.put('parfum_refill_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_dts_task')) {
                taskMetadataMap.put('dts_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_CCR_')) {
                taskMetadataMap.put(customMetadata.DeveloperName.substringAfter('cel_'), customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_new_client_reassigned')) {
                taskMetadataMap.put('ncr_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_new_top_client_reassigned')) {
                taskMetadataMap.put('ntcr_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_top_client_reassignation')) {
                taskMetadataMap.put('tcr_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_order_pbl_expiration')) {
                taskMetadataMap.put('order_pbl', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_voc_gg_due_asq')) {
                taskMetadataMap.put('VOC-GG-DUE-ASQ', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_voc_bg_due_asq')) {
                taskMetadataMap.put('VOC-BG-DUE-ASQ', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_voc_gg_due_retail')) {
                taskMetadataMap.put('VOC-GG-DUE-RET', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_voc_bg_due_retail')) {
                taskMetadataMap.put('VOC-BG-DUE-RET', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_bis_meta')) {
                taskMetadataMap.put('bis_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_bis_preorder_meta')) {
                taskMetadataMap.put('bis_preorder_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_get_notified')) {
                taskMetadataMap.put('get_notified_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_almost_top_client')) {
                taskMetadataMap.put('almost_top_client_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_thank_you_note_csc')) {
                taskMetadataMap.put('thank_you_note_csc_meta', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_enrich_conversion')) {
                taskMetadataMap.put('enrich_followup_meta', customMetadata);
            }
        }

        return taskMetadataMap;
    }

    public static Map<String, cel_content_omni_task__mdt> getMapOmniMetadata() {
        Map<String, cel_content_omni_task__mdt> TaskOmniContent = new Map<String, cel_content_omni_task__mdt>();
        cel_content_omni_task__mdt[] contentOmniTask = new List<cel_content_omni_task__mdt>();
        contentOmniTask = [
            SELECT
                Id,
                DeveloperName,
                cel_description_CHI_S__c,
                cel_description_CHI_TR__c,
                cel_description_EN__c,
                cel_description_JP__c,
                cel_subject_CHI_S__c,
                cel_subject_CHI_TR__c,
                cel_subject_EN__c,
                cel_subject_JP__c,
                cel_subject_KOR__c,
                cel_description_KOR__c
            FROM cel_content_omni_task__mdt
        ];

        for (cel_content_omni_task__mdt customMetadata : contentOmniTask) {
            if (customMetadata.DeveloperName.contains('cel_shipped')) {
                TaskOmniContent.put(customMetadata.DeveloperName.substringAfter('cel_'), customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_waiting_deposit_reminder_1_false')) {
                TaskOmniContent.put('waiting-deposit-reminder-1_false', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_waiting_deposit_reminder_1_true')) {
                TaskOmniContent.put('waiting-deposit-reminder-1_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_waiting_deposit_reminder_2_false')) {
                TaskOmniContent.put('waiting-deposit-reminder-2_false', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_waiting_deposit_reminder_2_true')) {
                TaskOmniContent.put('waiting-deposit-reminder-2_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_canceled_without_deposit_false')) {
                TaskOmniContent.put('canceled-without-deposit_false', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_canceled_without_deposit_true')) {
                TaskOmniContent.put('canceled-without-deposit_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_canceled_definitly_manually_false')) {
                TaskOmniContent.put('canceled-definitly-manually_false', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_canceled_definitly_manually_true')) {
                TaskOmniContent.put('canceled-definitly-manually_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_available_in_store_false')) {
                TaskOmniContent.put('available-in-store_false', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_available_in_store_true')) {
                TaskOmniContent.put('available-in-store_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_order_still_ready_pick_up_false')) {
                TaskOmniContent.put('order-still-ready-pick-up_false', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_order_still_ready_pick_up_true')) {
                TaskOmniContent.put('order-still-ready-pick-up_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_canceled_definitely')) {
                TaskOmniContent.put('canceled-definitely_false', customMetadata);
                TaskOmniContent.put('canceled-definitely_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_delayed_true')) {
                TaskOmniContent.put('delayed_true', customMetadata);
            }
            if (customMetadata.DeveloperName.contains('cel_delayed_false')) {
                TaskOmniContent.put('delayed_false', customMetadata);
            }
        }
        return TaskOmniContent;
    }

    public static Map<String, cel_event_platform_configuration__mdt> getPlatformEventMeta(String notifType) {
        Map<String, cel_event_platform_configuration__mdt> platformEventConf = new Map<String, cel_event_platform_configuration__mdt>();
        String query =
            'SELECT ' +
            'Id, ' +
            'DeveloperName, ' +
            'cel_description_CHI_S__c, ' +
            'cel_description_CHI_TR__c, ' +
            'cel_description_EN__c, ' +
            'cel_description_JP__c, ' +
            'cel_description_KOR__c, ' +
            'cel_page_name__c, ' +
            'cel_subject_CHI_S__c, ' +
            'cel_subject_CHI_TR__c, ' +
            'cel_type__c, ' +
            'cel_subject_EN__c, ' +
            'cel_subject_KOR__c, '+
            'cel_subject_JP__c ' +
            'FROM cel_event_platform_configuration__mdt ';

        if (notifType != null) {
            query = query + ' WHERE cel_type__c = \'' + notifType + '\' ';
        }
        cel_event_platform_configuration__mdt[] platEventCustomMetadataList = Database.Query(query);

        for (cel_event_platform_configuration__mdt customMetadata : platEventCustomMetadataList) {
            platformEventConf.put(customMetadata.DeveloperName, customMetadata);
        }
        return platformEventConf;
    }

    public static Map<String, cel_api_key_authentification__mdt> getAPIAuthentificationMeta(String source) {
        Map<String, cel_api_key_authentification__mdt> apiAuthentifConf = new Map<String, cel_api_key_authentification__mdt>();
        String query =
            'SELECT ' +
            'Id, ' +
            'DeveloperName, ' +
            'cel_api_key__c, ' +
            'cel_client_id__c, ' +
            'cel_endpoint_url__c, ' +
            'cel_source__c ' +
            'FROM cel_api_key_authentification__mdt ';

        if (!String.isEmpty(source)) {
            query = query + ' WHERE cel_source__c = \'' + source + '\' ';
        }

        cel_api_key_authentification__mdt[] ApiAuthentifList = Database.Query(query);

        for (cel_api_key_authentification__mdt customMetadata : apiAuthentifList) {
            ApiAuthentifConf.put(customMetadata.DeveloperName, customMetadata);
        }
        return ApiAuthentifConf;
    }

    public static Map<String, cel_due_survey__mdt> getDueMetaFromTemplate() {
        Map<String, cel_due_survey__mdt> mapMetas = new Map<String, cel_due_survey__mdt>();
        List <cel_due_survey__mdt> metas = [SELECT cel_due_template__c, cel_eligible_stores__c, cel_due_survey_id__c FROM cel_due_survey__mdt];
        for (cel_due_survey__mdt customMetadata : metas) {
            mapMetas.put(customMetadata.cel_due_template__c, customMetadata);
        }
        return mapMetas;
    }

    public static Map<String, cel_due_survey__mdt> getDUEMetadataFromSurveyId() {
        Map<String, cel_due_survey__mdt> mapMetas = new Map<String, cel_due_survey__mdt>();
        List <cel_due_survey__mdt> metas = [SELECT DeveloperName, cel_due_survey_id__c, cel_record_type__c FROM cel_due_survey__mdt];
        for (cel_due_survey__mdt customMetadata : metas) {
            mapMetas.put(customMetadata.cel_due_survey_id__c, customMetadata);
        }
        return mapMetas;
    }

    public static Map<String, String> getASQSPQueuesMeta() {
        Map<String, String> queuesMetadataMap = new Map<String, String>();
        List<cel_ASQ_SP_Queues__mdt> queuesMetadataList = [SELECT DeveloperName, cel_sub_activity_code__c from cel_ASQ_SP_Queues__mdt];
        for (cel_ASQ_SP_Queues__mdt queueMeta : queuesMetadataList) {
            queuesMetadataMap.put(queueMeta.DeveloperName, queueMeta.cel_sub_activity_code__c);
        }
        return queuesMetadataMap ;
    }
    
    public static String getAsqSpDefaultQueue() {
        return [SELECT cel_is_default_queue__c, cel_sub_activity_code__c FROM cel_ASQ_SP_Queues__mdt WHERE cel_is_default_queue__c = true LIMIT 1].cel_sub_activity_code__c;
    }

    public static Map<String, CEL_OMS_Task_information__mdt> getOmsTasksMetadatas() {
        Map<String, CEL_OMS_Task_information__mdt> taskMetadataMap = new Map<String, CEL_OMS_Task_information__mdt>();
        List<CEL_OMS_Task_information__mdt> taskCustomMetadataList = new List<CEL_OMS_Task_information__mdt>();
        taskCustomMetadataList = [
            SELECT
                Id,
                DeveloperName,
                cel_end_date__c,
                cel_due_date__c,
                cel_action_type__c,
                cel_subject_ENG__c,
                cel_description_ENG__c,
                cel_additional_description_ENG__c,
                cel_subject_CHT__c,
                cel_description_CHT__c,
                cel_additional_description_CHT__c,
                cel_subject_ZHO__c,
                cel_description_ZHO__c,
                cel_additional_description_ZHO__c,
                cel_subject_KOR__c,
                cel_description_KOR__c,
                cel_additional_description_KOR__c,
                cel_subject_JPN__c,
                cel_description_JPN__c,
                cel_additional_description_JPN__c
                
            FROM CEL_OMS_Task_information__mdt
        ];

        for (CEL_OMS_Task_information__mdt customMetadata : taskCustomMetadataList) {
            taskMetadataMap.put(customMetadata.cel_action_type__c, customMetadata);
        }

        return taskMetadataMap;
    }
}