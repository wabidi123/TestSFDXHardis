/**
 * @description       : 
 * @author            : Ahmed JOUINI
 * @group             : 
 * @last modified on  : 07-10-2025
 * @last modified by  : Ahmed JOUINI 
 * Modifications Log
 * Ver   Date         Author         Modification
 * 1.0   07-10-2025   Ahmed JOUINI   Initial Version
 * Ticket : CELRCU-3795: Add Browsing Data Trigger Handler with After Delete to Empty Recycle Bin
**/
@isTest
public class CEL_BrowsingDataTriggerHandler_Test {
    @testSetup
    static void setupData() {
        // Create test data for cel_browsing_data__c
        List<cel_browsing_data__c> browsingDataList = new List<cel_browsing_data__c>();
        for (Integer i = 0; i < 3; i++) {
            browsingDataList.add(new cel_browsing_data__c(Name = 'Test Data ' + i));
        }
        insert browsingDataList;
    }

    @isTest
    static void testAfterDeleteHandler() {
        List<cel_browsing_data__c> browsingDataList = [
            SELECT Id, Name
            FROM cel_browsing_data__c
        ];

        System.assert(!browsingDataList.isEmpty(), 'Data must exist before deletion');

        Test.startTest();
        delete browsingDataList;
        Test.stopTest();
        // check if query deleted browsing data? 
        List<cel_browsing_data__c> checkDeleted = [
            SELECT Id
            FROM cel_browsing_data__c
            WHERE Id IN :browsingDataList
        ];

        System.assertEquals(0, checkDeleted.size(), 'Records should be deleted');
    }
}