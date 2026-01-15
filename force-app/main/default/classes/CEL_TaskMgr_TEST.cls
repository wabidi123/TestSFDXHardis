@isTest
public class CEL_TaskMgr_TEST {
    static  Map <String, cel_email_task__mdt> taskCustomMetadata = CEL_CustomMetadataMgr.getMapMetadatas();

    @testSetup
    static void CreateTestData () {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
         ID storetRtID = CEL_Constants.storeRtID;
         Account accountStore = new Account (RecordTypeId = storetRtID, cel_Is_Seamless_Active__c = true, cel_Seamless_Task_Typology__c = 'Best Client Birthday', name ='storetest');
         insert accountStore;
         Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            User u1 = new User(
                alias = 'testkor',
                email = 'testkor@celine.fr',
                cel_UserCube_ID__c = 'testkr',
                emailencodingkey = 'UTF-8',
                lastname = 'TestingKOR',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'KOR',
                cel_CEGID_Retail_User_Code__c = 'M.Nouha',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'TestKor',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                CurrencyIsoCode = 'MOP'
            );
            insert u1;
            User u2 = new User(
                alias = 'test',
                email = 'testUS@celine.fr',
                cel_UserCube_ID__c = 'testUS',
                emailencodingkey = 'UTF-8',
                lastname = 'Testingtimezone',
                languagelocalekey = 'fr',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'Los_Angeles',
                cel_Code_CGID_of_store__c = 'TestUS',
                timezonesidkey = 'America/Los_Angeles',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                CurrencyIsoCode = 'MOP'
            );
            insert u2;
        List<Profile> profiles = ([SELECT Id from Profile WHERE Name = 'System Administrator']);
        User user = new User (Username = Cel_DataFactoryForTests.getTestUniqueUserName(),LastName = 'Test User PRD',Alias = 'utestPRD', email = 'taskMgrPRD@celine.fr', cel_Code_CGID_of_store__c = 'FR0003475993847',
                              CommunityNickname = 'utest', TimeZoneSidKey = 'Europe/Paris', LocaleSidKey = 'fr_FR_EURO', EmailEncodingKey = 'ISO-8859-1',
                              LanguageLocaleKey = 'fr', ProfileId = profiles.get(0).Id, cel_UserCube_ID__c = '7777');
        insert user;
         List<Account> accts = new List<Account> {new Account(FirstName = 'TestMaster1', LastName = 'TestName1')};
         insert accts;
        }
    }
    @isTest
    static void createTaskFromLayout() {
        List<Account> stores = ([SELECT Id FROM Account WHERE name = 'storetest' LIMIT 1]);
        List<User> users = ([SELECT Id FROM User LIMIT 1]);
        Task taskTestFromLayout = CEL_TaskMgr.createTaskFromLayout(
            stores.get(0).Id,
            users.get(0),
            'TestSubject',
            Date.today().addDays(2),
            'description Test'
        );
        System.assertEquals('TODO', taskTestFromLayout.cel_Activity_Status__c);
        System.assertEquals(users.get(0).Id, taskTestFromLayout.OwnerId);
        System.assertEquals(stores.get(0).Id, taskTestFromLayout.WhatId);
        System.assertEquals('TestSubject', taskTestFromLayout.Subject);
        System.assertEquals('description Test', taskTestFromLayout.Description);
        System.assertEquals('Open', taskTestFromLayout.Status);
    }

    @isTest
    static void testDtsTask() {
        test.startTest();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        List<cel_transaction__c> Transactions = new List<cel_transaction__c>();
        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'ENG',
            cel_CEGID_Retail_User_Code__c = 'W.Gary',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP'
        );

        insert u;
        Account accountTest = new Account(
            FirstName = 'accountCurrency',
            LastName = 'accountCurrency',
            cel_segmentation__c = 'FASHC',
            PersonEmail = 'TASource123@test.fr'
        );
        insert accountTest;
        cel_Transaction__c tr1 = new Cel_Transaction__c(cel_transaction_real_date__c = date.today(), cel_AccountId__c = accountTest.Id);
        cel_Transaction__c tr2 = new Cel_Transaction__c(cel_transaction_real_date__c = date.today(), cel_AccountId__c = accountTest.Id);
        Transactions.add(tr1);
        Transactions.add(tr2);
        insert Transactions;
        tr1.cel_sa_to_notify__c = 'W.Gary';
        tr1.cel_notify_sa__c = true;
        update tr1;
        tr2.cel_sa_to_notify__c = 'M.Nouha';
        tr2.cel_notify_sa__c = true;
        update tr2;
        test.stopTest();
        User us = [SELECT id, name FROM User WHERE cel_CEGID_Retail_User_Code__c = 'W.Gary'];
        Task aTask = [
            SELECT Id, OwnerId, ActivityDate, cel_end_date__c, Subject, cel_duration__c, cel_priority__c
            FROM Task
            WHERE cel_customer_task_type__c = 'DTS' AND OwnerId = :us.id
            ORDER BY createdDate DESC
            LIMIT 1
        ];
        User us1 =[ select id , name FROM User where cel_CEGID_Retail_User_Code__c = 'M.Nouha'];
        Task aTask1 = [
            SELECT Id, OwnerId, ActivityDate, cel_end_date__c, Subject,Description, cel_duration__c, cel_priority__c
            FROM Task
            WHERE cel_customer_task_type__c = 'DTS'
            and OwnerId= :us1.id
        ];
        Date actDate = Date.Today().adddays(Integer.valueOf(taskCustomMetadata.get('dts_meta').cel_due_date__c));
        Date endDate = Date.Today().adddays(Integer.valueOf(taskCustomMetadata.get('dts_meta').cel_end_date__c));
        String subject = Cel_Task_Bundle.taskTypes.get('DTS').get('ENG').get('subject');
        String subject1 = Cel_Task_Bundle.taskTypes.get('DTS').get('KOR').get('subject');
        String description = Cel_Task_Bundle.taskTypes.get('DTS').get('KOR').get('description');

        System.assertEquals(u.Id, aTask.OwnerId, 'user ID should be equal to task owner ID !!!');
        System.assertEquals(actDate, aTask.ActivityDate, 'Activity Dates should be equal !!!');
        System.assertEquals(endDate, CEL_Task_Helper.ConvertDateWhithinTimeZone(aTask.cel_end_date__c, aTask.OwnerId), 'End Dates should be equal !!!');
        System.assertEquals(subject, aTask.Subject, 'Subjects should be equal !!!');
        System.assertEquals(15, aTask.cel_duration__c, 'Durations should be equals !!!');
        System.assertEquals(19, aTask.cel_priority__c, 'Priorities should be equals !!!');
        System.assertEquals(subject1, aTask1.Subject, 'Subjects should be equals !!!');
        System.assertEquals(description, aTask1.description, 'description should be equals !!!');
    }

    @isTest
    static void testCCRTask(){  
        User aUser = [SELECT Id, cel_Retail_User_Spoken_Language__c FROM User WHERE cel_CEGID_Retail_User_Code__c = 'M.Nouha'];
      
        Account anAccount = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'account test', cel_ext_account_id__c = 'DIG3330005');
       insert anAccount;
         Case aCaseCLDTC = new Case(
           recordtypeid = CEL_Constants.caseCCareID,
           cel_ccare_claim_status__c = 'CLDTC',
           cel_ccare_claim_source__c = anAccount.Id,
           OwnerId = aUser.Id
       );
       insert aCaseCLDTC;
      List<Task> tasks = [
           SELECT Id, Description, cel_Customer_Task_Type__c, cel_ccare_case__c, cel_ccare_case__r.cel_ccare_claim_status__c, OwnerId
           FROM Task
           WHERE cel_Customer_Task_Type__c = 'CCR'
       ];
       Task aTaskKOR = [
           SELECT Id, cel_Customer_Task_Type__c,subject, Description, cel_ccare_case__c, cel_ccare_case__r.cel_ccare_claim_status__c
           FROM Task
           WHERE OwnerId = :aUser.Id
       ];
       String keyKOR = String.join(
           new List<String>{ aTaskKOR.cel_Customer_Task_Type__c, aTaskKOR.cel_ccare_case__r.cel_ccare_claim_status__c },
           '_'
       );
       String DescriptionKOR = taskCustomMetadata.get(keyKOR).cel_description_KOR__c;
       String SubjectKOR = taskCustomMetadata.get(keyKOR).cel_task_KOR__c;
       System.assertEquals(aTaskKOR.subject,SubjectKOR,'Both subject should be equals for ccr tasks');
       System.assertEquals(DescriptionKOR, aTaskKOR.Description, 'Both Descriptions should be equals for ccr tasks !!!');
    
    }
    @isTest
    static void testConvertedDate(){  
        User aUser = [SELECT Id FROM User WHERE  cel_UserCube_ID__c = 'testkr'];
        User aUser1 = [SELECT Id FROM User WHERE cel_UserCube_ID__c = 'testUS'];
         List<Task> tasks = new List<Task>{
         new Task(
                Status = 'Open',
                cel_customer_task_type__c = 'TCB',
                ActivityDate = Date.today().addDays(-3),
                cel_End_Date__c =  Date.today(),
                cel_Activity_Status__c = 'TODO',
                OwnerId=aUser.id
            ),
            new Task(
                RecordTypeID = CEL_Constants.TaskCCareID,
                Status = 'Open',
                Subject = 'Store Assessment',
                ActivityDate = Date.today().addDays(-3),
                cel_End_Date__c =  Date.today(),
                cel_claim_status__c = 'CLSAT',
                cel_Activity_Status__c = 'TODO',
                OwnerId=aUser1.id

            )};
            insert tasks;
        Task FRtask=[select cel_End_Date__c,OwnerId from Task where cel_customer_task_type__c = 'TCB'];
        Task UStask=[select cel_End_Date__c,OwnerId,cel_claim_status__c from Task where cel_claim_status__c = 'CLSAT'];
        UStask.cel_End_Date__c= CEL_Task_Helper.ConvertDateWhithinTimeZone(UStask.cel_End_Date__c,UStask.OwnerId);
        FRtask.cel_End_Date__c= CEL_Task_Helper.ConvertDateWhithinTimeZone(FRtask.cel_End_Date__c,FRtask.OwnerId);
        update UStask;
        update FRtask;

        Task FRtask1=[select cel_End_Date__c,OwnerId from Task where cel_customer_task_type__c = 'TCB'];
        Task UStask1=[select cel_End_Date__c,OwnerId,cel_claim_status__c from Task where cel_claim_status__c = 'CLSAT'];
        System.AssertEquals(FRtask1.cel_End_Date__c,Date.today());
        System.AssertEquals(UStask1.cel_End_Date__c,Date.today().adddays(-1));
        }
}