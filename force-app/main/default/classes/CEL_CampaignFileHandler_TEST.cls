@isTest
public with sharing class CEL_CampaignFileHandler_TEST {
    @isTest
    static void testGetParentAndChildCampaignFiles() {
        Campaign parentCampaign = new Campaign(Name = 'Parent Campaign');
        insert parentCampaign;

        Campaign childCampaign = new Campaign(Name = 'Child Campaign', ParentId = parentCampaign.Id);
        insert childCampaign;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'Test.pdf',
            VersionData = Blob.valueOf('Test Data')
        );
        insert contentVersion;

        ContentVersion contentVersion_2 = [
            SELECT Id, ContentDocumentId 
            FROM ContentVersion 
            WHERE Id = :contentVersion.Id 
            LIMIT 1
        ];

        ContentDocumentLink parentLink = new ContentDocumentLink(
            LinkedEntityId = parentCampaign.Id,
            ContentDocumentId = contentVersion_2.ContentDocumentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert parentLink;

        Test.startTest();
        List<CEL_CampaignFileMapWrapper> result = CEL_CampaignFileHandler.getParentAndChildCampaignFiles(childCampaign.Id, true);
        List<CEL_CampaignFileMapWrapper> campaigns = CEL_CampaignFileHandler.getParentAndChildCampaignFiles(childCampaign.Id, false);

        Test.stopTest();

        System.assertEquals(1, result.size(), 'There should be 1 file returned.');
    }    
        @isTest
        static void testAddFilesToCampaign() {
            Campaign campaign = new Campaign(Name = 'Test Campaign');
            insert campaign;
    
            ContentVersion contentVersion = new ContentVersion(
                Title = 'Test File',
                PathOnClient = 'Test.pdf',
                VersionData = Blob.valueOf('Test Data')
            );
            insert contentVersion;
    
            ContentVersion contentVersion2 = new ContentVersion(
                Title = 'Test File2',
                PathOnClient = 'Test2.pdf',
                VersionData = Blob.valueOf('Test Data')
            );
            insert contentVersion2;

            ContentVersion contentVersion_1 = [
                SELECT Id, ContentDocumentId 
                FROM ContentVersion 
                WHERE Id = :contentVersion.Id 
                LIMIT 1
            ];
            ContentVersion contentVersion_2 = [
                SELECT Id, ContentDocumentId 
                FROM ContentVersion 
                WHERE Id = :contentVersion2.Id 
                LIMIT 1
            ];
            
            Test.startTest();

            CEL_CampaignFileHandler.addFilesToCampaign(campaign.Id, new List<String>{contentVersion_1.ContentDocumentId}, new List<String>());

            CEL_CampaignFileHandler.addFilesToCampaign(campaign.Id, new List<String>{contentVersion_2.ContentDocumentId}, new List<String>());
    
            CEL_CampaignFileHandler.addFilesToCampaign(campaign.Id, new List<String>(), new List<String>{contentVersion_2.ContentDocumentId});
    
            Test.stopTest();
    
            List<ContentDocumentLink> addedLinks = [
                SELECT ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :campaign.Id
            ];
            System.assertEquals(1, addedLinks.size(), 'One file should have been added.');
    
            // Validate removal
            List<ContentDocumentLink> remainingLinks = [
                SELECT ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :campaign.Id
                and ContentDocumentId =:contentVersion_2.ContentDocumentId
            ];
            System.assertEquals(0, remainingLinks.size(), 'The file should have been removed.');
        }

    @IsTest
    static void testCreateChildCampaign() {
        Campaign parentCampaign = new Campaign(
            Name = 'Parent Campaign',
            StartDate = Date.today(),
            EndDate = Date.today().addDays(30),
            Type = 'B2B',
            IsActive = true
        );
        insert parentCampaign;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'Test.pdf',
            VersionData = Blob.valueOf('Test Data')
        );
        insert contentVersion;

        ContentVersion contentVersion_2 = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];

        List<String> objectives = new List<String>{ 'Retention', 'Reactivation' };
        List<Id> fileIds = new List<Id>{ contentVersion_2.ContentDocumentId };

        Test.startTest();
        Id childCampaignId = CEL_CampaignFileHandler.createChildCampaign(
            parentCampaign.Id,
            'Child Campaign 1',
            Date.today(),
            Date.today().addDays(15),
            null,
            null,
            'Commercial',
            'Men',
            objectives,
            fileIds,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            540
        );
        Test.stopTest();

        Campaign childCampaign = [SELECT Id, Name, ParentId, cel_Reason__c FROM Campaign WHERE Id = :childCampaignId LIMIT 1];
        System.assertNotEquals(null, childCampaign, 'Child campaign should be created.');
    }
}