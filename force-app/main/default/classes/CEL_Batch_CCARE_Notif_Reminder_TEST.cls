@isTest
public with sharing class CEL_Batch_CCARE_Notif_Reminder_TEST {
    @TestSetup
    static void setup() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        Account sourceWH = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'accTest', cel_store_code_Y2__c = 'MR02');
        insert sourceWH;
        Product2 product = new Product2(Name = 'lunettes', cel_id_sku__c = 'M01363360.XXXX');
        insert product;
        User u = new User(
            alias = 'test',
            email = 'testtask@celine.fr',
            cel_UserCube_ID__c = 'testtask',
            emailencodingkey = 'UTF-8',
            lastname = 'testreminder',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP'
        );
        insert u;
        Account aStoreFR = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            name = 'France store',
            cel_addr_1_country__c = 'FRA',
            cel_store_code_Y2__c = 'FR006',
            cel_store_status__c = 'Open'
        );
        insert aStoreFR;
        List<Account> clients = new List<Account>();
        Account client1 = new Account(
            FirstName = 'Client',
            LastName = 'MONACO',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_addr_1_line_1__c = 'ADDR_1_LINE_1',
            cel_addr_1_zipcode__c = '75001',
            cel_addr_1_country__c = 'MCO',
            cel_main_store__c = aStoreFR.Id,
            cel_know_your_client__c = true,
            cel_know_your_client_SA_ID__c = 'test12223654',
            cel_ext_account_id__c = 'EXT001'
        );
        Account client2 = new Account(
            FirstName = 'Client2',
            LastName = 'MONACO2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_addr_1_line_1__c = 'ADDR_1_LINE_2',
            cel_addr_1_zipcode__c = '75001',
            cel_addr_1_country__c = 'MCO',
            cel_main_store__c = aStoreFR.Id,
            cel_know_your_client__c = true,
            cel_know_your_client_SA_ID__c = 'test12223655',
            cel_ext_account_id__c = 'EXT002'
        );
        Account client3 = new Account(
            FirstName = 'Client3',
            LastName = 'MONACO3',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_addr_1_line_1__c = 'ADDR_1_LINE_3',
            cel_addr_1_zipcode__c = '75001',
            cel_addr_1_country__c = 'MCO',
            cel_main_store__c = aStoreFR.Id,
            cel_know_your_client__c = true,
            cel_know_your_client_SA_ID__c = 'test12223656',
            cel_ext_account_id__c = 'EXT003'
        );
        clients.add(client1);
        clients.add(client2);
        clients.add(client3);
        insert clients;
        List<Case> cases = new List<Case>();
        Case aCaseCLDTC = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_claim_status__c = 'CLDTC',
            cel_ccare_claim_source__c = sourceWH.Id,
            Ownerid = u.id,
            AccountId = client1.Id
        );
        cases.add(aCaseCLDTC);
        Case aCaseCLCPD = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLCPD', AccountId = client1.Id);
        cases.add(aCaseCLCPD);
        Case aCaseCLCCD = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLCCD', AccountId = client2.Id);
        cases.add(aCaseCLCCD);
        Case aCaseCLCCD2 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLCCD', AccountId = client3.Id);
        cases.add(aCaseCLCCD2);
        insert cases;
        List<Task> tasks = new List<Task>();
        Task taskCLCPD = new Task(
            recordtypeid = CEL_Constants.TaskCCareID,
            whatid = aCaseCLCPD.id,
            cel_ccare_case__c = aCaseCLCPD.Id,
            Subject = 'Client Pending Quotation Decision',
            cel_Activity_Status__c = 'TODO',
            cel_claim_status__c = 'CLCPD'
        );
        tasks.add(taskCLCPD);
        
        Task taskCLCCDok = new Task(
            recordtypeid = CEL_Constants.TaskCCareID,
            whatid = client2.Id,
            cel_ccare_case__c = aCaseCLCCD.Id,
            Subject = 'Client Contact ok',
            cel_Activity_Status__c = 'TODO',
            cel_claim_status__c = 'CLCCD'
        );
        tasks.add(taskCLCCDok);

        Task taskCLCCDno = new Task(
            recordtypeid = CEL_Constants.TaskCCareID,
            whatid = client3.Id,
            cel_ccare_case__c = aCaseCLCCD2.Id,
            Subject = 'Client Contact no',
            cel_Activity_Status__c = 'TODO',
            cel_claim_status__c = 'CLCCD'
        );
        tasks.add(taskCLCCDno);
        Task taskCLC = new Task(whatid = client2.Id, cel_Customer_Task_Type__c = 'CLC');
        tasks.add(taskCLC);
        Task taskCLCNO = new Task(whatid = client3.Id, cel_Customer_Task_Type__c = 'CLC');
        tasks.add(taskCLCNO);
        insert tasks;
        Test.setCreatedDate(taskCLCPD.Id, Date.today().addDays(-15));
        Test.setCreatedDate(taskCLCCDok.Id, Date.today().addDays(-18));
        Test.setCreatedDate(taskCLCCDno.Id, Date.today().addDays(-20));
        Test.setCreatedDate(taskCLC.Id, Date.today().addDays(-15));
        Test.setCreatedDate(taskCLCNO.Id, Date.today().addDays(-10));
    }

    @isTest
    static void Test_of_three_days_status() {
        List<Task> tasks = new List<Task>();
        Account client = [SELECT id FROM Account WHERE cel_ext_account_id__c = 'EXT001'];
        Task taskCLDTC = [SELECT id, cel_claim_status__c, ReminderDateTime FROM Task WHERE AccountId = :client.Id LIMIT 1];
        System.assertEquals(null, taskCLDTC.ReminderDateTime, 'ReminderDateTime should be null.');

        Test.setCreatedDate(taskCLDTC.Id, Date.today().addDays(-3));
        update taskCLDTC;
        Test.startTest();
        Database.executeBatch(new CEL_Batch_CCARE_Notif_Reminder());
        Test.stopTest();

        Task gettaskCLDTC = [SELECT id, ReminderDateTime, AccountId FROM Task WHERE AccountId = :client.Id LIMIT 1];
        System.assertNotEquals(null, gettaskCLDTC, 'task should not be null.');
        System.assertNotEquals(null, gettaskCLDTC.ReminderDateTime, 'task ReminderDateTime should not be null.');
        System.assertEquals(Datetime.now().date(), gettaskCLDTC.ReminderDateTime.date(), 'ReminderDateTime should not be null.');
    }

    @isTest
    static void Test_of_fifteen_days_status_no_clcTask() {
        List<Task> tasksCLC = [SELECT Id, AccountId, cel_ccare_case__c, CreatedDate FROM Task WHERE cel_Customer_Task_Type__c = 'CLC'];

        Test.startTest();
        Database.executeBatch(new CEL_Batch_CCARE_Notif_Reminder());
        Test.stopTest();
        Task taskCLCPD = [
            SELECT id, ReminderDateTime, cel_Customer_Task_Type__c, cel_claim_status__c, AccountId
            FROM Task
            WHERE cel_claim_status__c = 'CLCPD'
            LIMIT 1
        ];
        System.assertNotEquals(null, taskCLCPD, 'task should not be null.');
        System.assertNotEquals(null, taskCLCPD.ReminderDateTime, 'task ReminderDateTime should not be null.');
        System.assertEquals(Datetime.now().date(), taskCLCPD.ReminderDateTime.date(), 'ReminderDateTime should not be null.');
    }

    @isTest
    static void Test_of_fifteen_days_status_with_clcTask() {
        Account client02 = [SELECT id FROM Account WHERE cel_ext_account_id__c = 'EXT002'];
        Account client03 = [SELECT id FROM Account WHERE cel_ext_account_id__c = 'EXT003'];

        Task tasksCLC = [
            SELECT Id, AccountId, cel_ccare_case__c, CreatedDate
            FROM Task
            WHERE cel_Customer_Task_Type__c = 'CLC' AND whatid = :client02.Id
            LIMIT 1
        ];

        Task tasksCLCNO = [
            SELECT Id, AccountId, cel_ccare_case__c, CreatedDate
            FROM Task
            WHERE cel_Customer_Task_Type__c = 'CLC' AND whatid = :client03.Id
            LIMIT 1
        ];

        Test.startTest();
        Database.executeBatch(new CEL_Batch_CCARE_Notif_Reminder());
        Test.stopTest();
        Task taskCLCCDok = [
            SELECT id, ReminderDateTime, cel_Customer_Task_Type__c, cel_claim_status__c, AccountId
            FROM Task
            WHERE cel_claim_status__c = 'CLCCD' AND whatid = :client02.Id
            LIMIT 1
        ];
        Task taskCLCCDNO = [
            SELECT id, ReminderDateTime, cel_Customer_Task_Type__c, cel_claim_status__c, AccountId
            FROM Task
            WHERE cel_claim_status__c = 'CLCCD' AND whatid = :client03.Id
            LIMIT 1
        ];
        System.assertNotEquals(null, tasksCLC, 'task clc should be created');
        System.assertNotEquals(null, tasksCLC.AccountId, 'task clc AccountId should not be null');
        System.assertEquals(client02.Id, tasksCLC.AccountId, ' account ids should be the same');
        System.assertNotEquals(null, taskCLCCDok, 'task should not be null.');
        System.assertNotEquals(null, taskCLCCDok.ReminderDateTime, 'task ReminderDateTime should not be null.');
        System.assertEquals(Datetime.now().date(), taskCLCCDok.ReminderDateTime.date(), 'ReminderDateTime should not be null.');

        System.assertEquals(client03.Id, tasksCLCNO.AccountId, ' account ids should be the same');
        System.assertNotEquals(null, taskCLCCDNO, 'task should not be null.');
        System.assertEquals(null, taskCLCCDNO.ReminderDateTime, 'task ReminderDateTime should not null. no notification is sended ');
    }
}