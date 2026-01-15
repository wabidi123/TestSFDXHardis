@isTest
public class CEL_Batch_ASQ_CreateShipmentTask_Test {
    @testSetup
    public static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Case> cases = new List<Case>();
            Product2 p2 = new Product2(Name = 'Product 02', cel_product_category__c = 'SHOES', cel_id_sku__c = 'M01363360.XXXX');
            insert p2;
            Case aCase = new Case (cel_FirstName__c = 'Case A', recordtypeid = CEL_Constants.caseCCareID,cel_ccare_claim_status__c='CLRCAT', description='Case with ASQ Shipment Decision Task', cel_product__c = p2.Id);
            insert aCase;
            Case aCaseB = new Case (cel_FirstName__c = 'Case B',recordtypeid = CEL_Constants.caseCCareID,cel_ccare_claim_status__c='CLRCAT', description='Case without ASQ Shipment Decision Task', cel_product__c = p2.Id);
            insert aCaseB;
            aCase.cel_ccare_repair_start_date__c=Date.today();
            aCase.cel_ccare_repair_decision__c='NRE';
            update aCase;
            aCaseB.cel_ccare_claim_status__c ='CLASD';
            update aCaseB;
            Task aTask = new Task(RecordTypeID = CEL_Constants.TaskCCareID, cel_Customer_Task_Type__c = 'CCR', Subject = 'Not Repairable', cel_ccare_case__c = aCaseB.Id, WhatId = aCase.Id);
            insert aTask;
        }
    }
    @isTest
    public static void testBatch() {
        Case aCaseA = [SELECT Id, cel_ccare_claim_status__c FROM Case where cel_FirstName__c = 'Case A'];
        Case aCaseB = [SELECT Id, cel_ccare_claim_status__c FROM Case where cel_FirstName__c = 'Case B'];
        Test.startTest();
        List<Task> aTask1 = [SELECT Id, Status, Subject, cel_Activity_Status__c,cel_claim_status__c FROM Task WHERE cel_claim_status__c = 'CLASD' and cel_ccare_case__c =: aCaseA.Id];
        List<Task> aTask2 = [SELECT Id, Status, Subject, cel_Activity_Status__c,cel_Customer_Task_Type__c FROM Task WHERE cel_Customer_Task_Type__c = 'CCR' and cel_ccare_case__c =: aCaseB.Id];
        List<Task> aTask3 = [SELECT Id, Status, Subject, cel_Activity_Status__c,cel_claim_status__c FROM Task WHERE cel_claim_status__c = 'CLASD' and cel_ccare_case__c =: aCaseB.Id];

        System.assertEquals(1, aTask1.size(),'Case A should have one ASQ Shipment Decision task!');
        System.assertEquals(1,aTask2.size(),'Case B should have one Not Repairable task!');
        System.assertEquals('TODO',aTask1.get(0).cel_Activity_Status__c,'Not Reparable task should Have cel_Activity_Status__c = TODO!');
        System.assertEquals(0,aTask3.size(),'Case B should have no ASQ Shipment Decision task!');

        DataBase.executeBatch(new CEL_Batch_ASQ_CreateShipmentTask());
        Test.stopTest();

        aTask1 = [SELECT Id, Status, Subject, cel_Activity_Status__c,cel_claim_status__c FROM Task WHERE cel_claim_status__c = 'CLASD' and cel_ccare_case__c =: aCaseA.Id];
        aTask2 = [SELECT Id, Status, Subject, cel_Activity_Status__c,cel_Customer_Task_Type__c FROM Task WHERE cel_Customer_Task_Type__c = 'CCR' and cel_ccare_case__c =: aCaseB.Id];
        aTask3 = [SELECT Id, Status, Subject, cel_Activity_Status__c,cel_claim_status__c FROM Task WHERE cel_claim_status__c = 'CLASD' and cel_ccare_case__c =: aCaseB.Id];
        System.assertEquals(1, aTask1.size(),'Case A should have one ASQ Shipment Decision task!');
        System.assertEquals(1,aTask2.size(),'Case B should have one Not Repairable task!');
        System.assertEquals('DONE',aTask2.get(0).cel_Activity_Status__c,'Not Reparable task should Have cel_Activity_Status__c = DONE!');
        System.assertEquals(1,aTask3.size(),'Case B should have no ASQ Shipment Decision task!');
        System.assertEquals('TODO',aTask3.get(0).cel_Activity_Status__c,'Not Reparable task should Have cel_Activity_Status__c = TODO!');
    }
}