public class Cel_Task_Bundle {
    public static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();

    public static Map<String, Map<String, String>> getTranslation(String taskMeta) {
        return getTranslation(taskMetadataMap.get(taskMeta));
    }

    public static Map<String, Map<String, String>> getTranslation(cel_email_task__mdt metadata) {
        return new Map<String, Map<String, String>>{
            'JPN' => new Map<String, string>{ 'subject' => metadata.cel_task_JPN__c, 'description' => metadata.cel_description_JPN__c },
            'KOR' => new Map<String, string>{ 'subject' => metadata.cel_task_KOR__c, 'description' => metadata.cel_description_KOR__c },
            'ENG' => new Map<String, string>{ 'subject' => metadata.cel_task__c, 'description' => metadata.cel_description__c },
            'CHT' => new Map<String, string>{ 'subject' => metadata.cel_task_CHN_TR__c, 'description' => metadata.cel_description_CHN_TR__c },
            'ZHO' => new Map<String, string>{ 'subject' => metadata.cel_task_CHN__c, 'description' => metadata.cel_description_CHN__c }
        };
    }

    public static Map<String, Map<String, Map<String, String>>> taskTypes = new Map<String, Map<String, Map<String, String>>>{
        'SVA' => getTranslation('second_visit_meta'),
        'TCB' => getTranslation('birthday_vip_meta'),
        'SA' => getTranslation('sleepy_meta'),
        'DA' => getTranslation('downgrade_vic_meta'),
        'BB' => getTranslation('brand_meta'),
        'VOC-GG' => getTranslation('good_grade_meta'),
        'WE' => getTranslation('welcome_meta'),
        'RE' => getTranslation('Reservation_meta'),
        'PR' => getTranslation('prospect_meta'),
        'PC' => getTranslation('parfum_meta'),
        'WP' => getTranslation('welcome_parfum_meta'),
        'PRF' => getTranslation('parfum_refill_meta'),
        'DTS' => getTranslation('dts_meta'),
        'NTCR' => getTranslation('ntcr_meta'),
        'TCR' => getTranslation('tcr_meta'),
        'NCR' => getTranslation('ncr_meta'),
        'CLSAT' => getTranslation('CCR_CLSAT'),
        'CLDTC' => getTranslation('CCR_CLDTC'),
        'CLSRC' => getTranslation('CCR_CLSRC'),
        'CLDTR' => getTranslation('CCR_CLDTR'),
        'CLCCD' => getTranslation('CCR_CLCCD'),
        'CLCPD' => getTranslation('CCR_CLCPD'),
        'CLIDY' => getTranslation('CCR_CLIDY'),
        'PBL' => getTranslation('order_pbl'),
        'VOC-GG-DUE-ASQ' => getTranslation('VOC-GG-DUE-ASQ'),
        'VOC-BG-DUE-ASQ' => getTranslation('VOC-BG-DUE-ASQ'),
        'VOC-GG-DUE-RET' => getTranslation('VOC-GG-DUE-RET'),
        'VOC-BG-DUE-RET' => getTranslation('VOC-BG-DUE-RET'),
        'BIS' => getTranslation('bis_meta'),
        'BIS-PR' => getTranslation('bis_preorder_meta'),
        'GNO' => getTranslation('get_notified_meta'),
        'UPG' => getTranslation('almost_top_client_meta'),
        'TYN' => getTranslation('thank_you_note_csc_meta')
    };
}