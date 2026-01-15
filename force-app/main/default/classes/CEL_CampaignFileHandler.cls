/**
 * CEL_CampaignFileHandler class provides methods for managing campaign files for E-vites
 * Used in LWC : cel_RelatedListFile and cel_AddChildCampaign
 */
public with sharing class CEL_CampaignFileHandler {
    /**
     * Retrieves a list of files associated with a campaign and its parent campaign (if specified).
     *
     * @param campaignId The ID of the campaign to fetch files for.
     * @param includeParentFiles A flag to include files from the parent campaign or not .
     * @return A list of CEL_CampaignFileMapWrapper objects representing the files needed.
     */
    @AuraEnabled(cacheable=true)
    public static List<CEL_CampaignFileMapWrapper> getParentAndChildCampaignFiles(String campaignId, Boolean includeParentFiles) {
        // Query the campaign to get the parent ID if needed
        Id fileSourceId = campaignId;

        if (includeParentFiles) {
            List<Campaign> campaignList = [SELECT Id, ParentId FROM Campaign WHERE Id = :campaignId LIMIT 1];
            fileSourceId = (campaignList[0].ParentId != null) ? campaignList[0].ParentId : campaignList[0].Id;
        }

        // Fetch files for the provided entity ID
        List<ContentDocumentLink> currentLinks = [
            SELECT ContentDocumentId, ContentDocument.Title
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :campaignId
        ];

        // Fetch files from parent for the provided entity ID

        List<ContentDocumentLink> parentLinks = new List<ContentDocumentLink>();
        if (includeParentFiles && fileSourceId != campaignId) {
            parentLinks = [
                SELECT ContentDocumentId, ContentDocument.Title
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :fileSourceId
            ];
        }


        Set<Id> childFileIds = new Set<Id>();
        Set<Id> parentsIds = new Set<Id>();
        for (ContentDocumentLink link : currentLinks) {
            childFileIds.add(link.ContentDocumentId);
        }

        // return the files in the child selected from the parent and also the files not selected to display them in multi-picklist LWC
        List<CEL_CampaignFileMapWrapper> combinedFiles = new List<CEL_CampaignFileMapWrapper>();
        for (ContentDocumentLink link : parentLinks) {
            parentsIds.add(link.ContentDocumentId);
            Boolean isSelected = childFileIds.contains(link.ContentDocumentId);
            combinedFiles.add(new CEL_CampaignFileMapWrapper(link.ContentDocumentId, link.ContentDocument.Title, isSelected));
        }

        for (ContentDocumentLink link : currentLinks) {
            if (!parentsIds.contains(link.ContentDocumentId)) {
                combinedFiles.add(new CEL_CampaignFileMapWrapper(link.ContentDocumentId, link.ContentDocument.Title, true));
            }
        }

        return combinedFiles;

    }

    /**
     * Adds or removes files from a specific campaign Used in cel_RelatedListFile LWC.
     *
     * @param campaignId The ID of the campaign to modify.
     * @param filesToAdd A list of file IDs to be added to the campaign.
     * @param filesToRemove A list of file IDs to be removed from the campaign.
     */
    @AuraEnabled
    public static void addFilesToCampaign(String campaignId, List<String> filesToAdd, List<String> filesToRemove) {
        if (!filesToAdd.isEmpty()) {
            List<ContentDocumentLink> linksToAdd = new List<ContentDocumentLink>();
            for (String fileId : filesToAdd) {
                linksToAdd.add(
                    new ContentDocumentLink(LinkedEntityId = campaignId, ContentDocumentId = fileId, ShareType = 'V', Visibility = 'AllUsers')
                );
            }
            insert linksToAdd;
        }

        if (!filesToRemove.isEmpty()) {
            List<ContentDocumentLink> linksToDelete = [
                SELECT Id
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :campaignId AND ContentDocumentId IN :filesToRemove
            ];
            delete linksToDelete;
        }
    }

    //Creates a child campaign under a given parent campaign and associates files with the child campaign.

    @AuraEnabled
    public static Id createChildCampaign(
        String parentCampaignId,
        String nameCampaign,
        Date startDate,
        Date endDate,
        Date taskEndDate,
        Date taskDueDate,
        String type,
        String menWomen,
        List<String> objectives,
        List<String> fileIds,
        Date conversionStartDate,
        Date conversionEndDate,
        String eventStartTime,
        String eventEndTime,
        String eventScript,
        String eventLocation,
        List<String> stores,
        Decimal eventBudget
        ) {
        
        Campaign newChildCampaign = new Campaign(
            Name = nameCampaign,
            StartDate = startDate,
            EndDate = endDate,
            Type = type,
            cel_MenWomen__c = menWomen,
            cel_Task_Due_Date__c = taskDueDate,
            cel_Task_End_Date__c = taskEndDate,
            ParentId = parentCampaignId,
            IsActive = false,
            RecordTypeId = CEL_Constants.campaignEnfantRecordType,
            cel_stores__c = (stores != null && !stores.isEmpty()) ? String.join(stores, ';') : null,
            cel_TotalBudgetedCost__c = eventBudget
        );

        if (objectives != null && !objectives.isEmpty()) {
            newChildCampaign.cel_Reason__c = String.join(objectives, ';');
        }
        if (type =='Event') {
            newChildCampaign.cel_conversion_start_date__c = conversionStartDate ;
            newChildCampaign.cel_conversion_end_date__c = conversionEndDate  ;
            newChildCampaign.cel_event_start_time__c = parseTime(eventStartTime) ;
            newChildCampaign.cel_event_end_time__c = parseTime(eventEndTime) ;
            newChildCampaign.cel_event_script__c = eventScript ;
            newChildCampaign.cel_event_location__c = eventLocation ;
        }

        insert newChildCampaign;

        if (fileIds != null && !fileIds.isEmpty()) {
            List<ContentDocumentLink> contentLinks = new List<ContentDocumentLink>();
            for (String fileId : fileIds) {
                contentLinks.add(new ContentDocumentLink(ContentDocumentId = fileId, LinkedEntityId = newChildCampaign.Id, ShareType = 'V'));
            }
            insert contentLinks;
        }
        return newChildCampaign.Id;
    }

    /**
     * Fetches details of a parent campaign based on the provided campaign ID.
     *
     * @param campaignId The ID of the child campaign.
     * @return The parent campaign's details, including its name, start date, end date, type, and custom fields.
     */
    @AuraEnabled
    public static Campaign getParentCampaign(String campaignId) {
        return [
            SELECT Id, Name, StartDate, EndDate, Type, cel_MenWomen__c, cel_Reason__c,cel_conversion_start_date__c,cel_conversion_end_date__c,
            cel_event_start_time__c,cel_event_end_time__c,cel_event_script__c,cel_event_location__c,cel_TotalBudgetedCost__c
            FROM Campaign
            WHERE Id = :campaignId
        ];
    }

    /**
     * Retrieves metadata of files based on their IDs to display them in the related list cel_RelatedListFile .
     *
     * @param filesIds A list of file IDs to fetch details for.
     * @return A list of files.
     */
    @AuraEnabled(cacheable=true)
    public static List<ContentVersion> getRelatedFiles(List<String> filesIds) {
        if (!filesIds.isEmpty()) {
            return [
                SELECT Id, Title, ContentDocumentId, FileType, ContentSize, FileExtension, CreatedDate
                FROM ContentVersion
                WHERE ContentDocumentId IN :filesIds
                ORDER BY CreatedDate DESC
            ];
        } else {
            return new List<ContentVersion>();
        }
    }
    public static Time parseTime(String timeString) {

    
        List<String> timeParts = timeString.split(':'); // Split "HH:mm" or "HH:mm:ss"
        
        Integer hours = Integer.valueOf(timeParts[0]);
        Integer minutes = Integer.valueOf(timeParts[1]);
        Integer seconds = (timeParts.size() > 2) ? Integer.valueOf(timeParts[2]) : 0;
    
        return Time.newInstance(hours, minutes, seconds, 0); // No milliseconds
    }

    // Fetches store field picklist values 
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getStorePicklistValues() {
        List<Map<String, String>> options = new List<Map<String, String>>();
        Schema.DescribeFieldResult fieldResult = Campaign.cel_Stores__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
    
        for (Schema.PicklistEntry entry : values) {
            options.add(new Map<String, String>{
                'label' => entry.getLabel(),
                'value' => entry.getValue()
            });
        }
        return options;
    }

    // Fetches multipicklist values (stores and objectives) of a parent campaign based on the provided campaign ID 
    @AuraEnabled(cacheable=true)
    public static Map<String, List<Map<String, String>>> getSelectedPicklistValues(Id campaignId) {
    Map<String, List<Map<String, String>>> result = new Map<String, List<Map<String, String>>>();

    campaign camp = [SELECT cel_stores__c,cel_Reason__c FROM campaign WHERE Id = :campaignId LIMIT 1];

    if (String.isNotBlank(camp.cel_stores__c)) {
        List<String> storeValues = camp.cel_stores__c.split(';');
        List<Map<String, String>> storeOptions = new List<Map<String, String>>();
        Map<String, String> storeLabelMap = new Map<String, String>();

        Schema.DescribeFieldResult fieldResult = campaign.cel_stores__c.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            storeLabelMap.put(entry.getValue(), entry.getLabel());
        }

        for (String val : storeValues) {
            storeOptions.add(new Map<String, String>{
                'label' => storeLabelMap.get(val),
                'value' => val
            });
        }
        result.put('cel_stores__c', storeOptions);
    }

    if (String.isNotBlank(camp.cel_Reason__c)) {
        List<String> reasonValues = camp.cel_Reason__c.split(';');
        List<Map<String, String>> reasonOptions = new List<Map<String, String>>();
        Schema.DescribeFieldResult reasonDescribe = campaign.cel_Reason__c.getDescribe();
        Map<String, String> reasonLabelMap = new Map<String, String>();
        for (Schema.PicklistEntry entry : reasonDescribe.getPicklistValues()) {
            reasonLabelMap.put(entry.getValue(), entry.getLabel());
        }
        for (String val : reasonValues) {
            reasonOptions.add(new Map<String, String>{
                'label' => reasonLabelMap.get(val),
                'value' => val
            });
        }
        result.put('cel_Reason__c', reasonOptions);
    }

    return result;

}
}