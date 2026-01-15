public class CEL_CampaignFileMapWrapper {
    @AuraEnabled
    public String fileId;
    @AuraEnabled
    public String fileName;
    @AuraEnabled
    public Boolean isSelected;

    public CEL_CampaignFileMapWrapper(String fileId, String fileName, Boolean isSelected) {
        this.fileId = fileId;
        this.fileName = fileName;
        this.isSelected = isSelected;
    }
}