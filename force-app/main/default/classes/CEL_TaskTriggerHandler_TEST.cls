@isTest
public class CEL_TaskTriggerHandler_TEST {
    static Map<String, cel_email_task__mdt> taskCustomMetadata = CEL_CustomMetadataMgr.getMapMetadatas();
    static Map<String, cel_content_omni_task__mdt> TaskOmniContent = CEL_CustomMetadataMgr.getMapOmniMetadata();

    @testSetup
    static void testSetup() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User userKor = new User(
            alias = 'testkor',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test02',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            IsActive = true
        );
        insert userKor;
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Task> tasks = new List<Task>();
            List<Account> Accounts = new List<Account>();

            //InserAccountwhithTask
            Account sourceWH = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'accTest', cel_store_code_Y2__c = 'MR02');
            Account a = new Account(FirstName = 'Test', LastName = 'Account');
            Account aDone = new Account(FirstName = 'TestDone', LastName = 'AccountDone');
            Account sourceStore = new Account(recordtypeid = CEL_Constants.storeRecordType, name = 'Test', cel_store_code_Y2__c = 'MR01');

            Accounts.add(sourceWH);
            Accounts.add(a);
            Accounts.add(aDone);
            Accounts.add(sourceStore);

            insert Accounts;
            Product2 product = new Product2(Name = 'Jeans');
            insert product;

            Task t = new Task(ActivityDate = Date.today().addDays(+5), cel_Activity_Status__c = 'TODO', Subject = 'email', whatid = a.id);
            Task tDone = new Task(
                ActivityDate = Date.today(),
                cel_task_completion_date__c = Date.today(),
                cel_Activity_Status__c = 'DONE',
                Subject = 'email_done',
                whatid = aDone.id
            );
            tasks.add(t);
            tasks.add(tDone);
            List<Case> listCases = new List<Case>();
            Case claim1 = new Case(recordtypeid = CEL_Constants.caseCCareID, cel_ccare_claim_status__c = 'CLDTC', AccountId = sourceWH.Id);
            Case claim2 = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_product__c = product.id,
                cel_ccare_request_type__c = 'RFD',
                cel_ccare_claim_source__c = sourceStore.Id,
                Origin = 'STK',
                cel_ccare_refusal_reason__c = 'SSD'
            );
            listCases.add(claim1);
            listCases.add(claim2);
            insert listCases;
            Campaign g = new Campaign(name = 'Test');
            insert g;
            cel_Campaign_Member_Status__c cp = new cel_Campaign_Member_Status__c(cel_Member_Name__c = a.id, cel_Campaign__c = g.id);
            insert cp;
            Task t2 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                whatid = a.id,
                cel_CAM_ID__c = cp.id,
                cel_CAM__c = true
            );
            tasks.add(t2);
            //Add Omni Task IT specific description suborder true
            Task omniTaskITT = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_omni_order_id__c = 'ITO139932',
                cel_is_suborder__c = true,
                whatid = a.id,
                cel_order_status__c = 'shipped',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskITT);
            //Add Omni Task IT specific description suborder false
            Task omniTaskITF = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_omni_order_id__c = 'ITO139933',
                whatid = a.id,
                cel_order_status__c = 'shipped',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskITF);
            //Add Omni Task Not for IT specific description suborder false
            Task omniTaskNITF = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_omni_order_id__c = 'ENG139933',
                whatid = a.id,
                cel_order_status__c = 'shipped',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskNITF);
            //Add Omni Task
            Task omniTask = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                whatid = a.id,
                cel_order_status__c = 'available-in-store',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTask);
            //ADD OMNI Task FOR suborder true
            Task omniTaskdepT1 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                whatid = a.id,
                cel_omni_order_id__c = 'ITO239933',
                cel_is_suborder__c = true,
                cel_order_status__c = 'waiting-deposit-reminder-1',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepT1);
            Task omniTaskdepT2 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                whatid = a.id,
                cel_omni_order_id__c = 'ITO239930',
                cel_is_suborder__c = true,
                cel_order_status__c = 'waiting-deposit-reminder-2',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepT2);
            Task omniTaskdepT3 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                whatid = a.id,
                cel_omni_order_id__c = 'ITO2399300',
                cel_is_suborder__c = true,
                cel_order_status__c = 'canceled-without-deposit',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepT3);
            Task omniTaskdepT4 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                whatid = a.id,
                cel_omni_order_id__c = 'ITO2399301',
                cel_is_suborder__c = true,
                cel_order_status__c = 'canceled-definitly-manually',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepT4);

            //ADD OMNI Task FOR suborder false
            Task omniTaskdepF1 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_omni_order_id__c = 'ITO33993',
                whatid = a.id,
                cel_order_status__c = 'waiting-deposit-reminder-1',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepF1);
            Task omniTaskdepF2 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_omni_order_id__c = 'ITO339931',
                whatid = a.id,
                cel_order_status__c = 'waiting-deposit-reminder-2',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepF2);
            Task omniTaskdepF3 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_omni_order_id__c = 'ITO3399310',
                whatid = a.id,
                cel_order_status__c = 'canceled-without-deposit',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepF3);
            Task omniTaskdepF4 = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_omni_order_id__c = 'ITO33993101',
                whatid = a.id,
                cel_order_status__c = 'canceled-definitly-manually',
                cel_customer_task_type__c = 'OMN'
            );
            tasks.add(omniTaskdepF4);

            //Add CAMP Task
            Task CMPTask = new Task(ActivityDate = Date.today().addDays(+5), cel_Activity_Status__c = 'TODO', whatid = a.id, cel_CAM__c = true);
            tasks.add(CMPTask);
            // ADD PAM Task
            Task TaskPAM = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                cel_Customer_Task_Type__c = 'PAM',
                subject = 'PAMPERING'
            );
            tasks.add(TaskPAM);
            insert tasks;
            //Add Recommended Main
            Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
            insert aContact;
            Contact bContact = new Contact(FirstName = 'Fname2', LastName = 'Lname2');
            insert bContact;
			Contact cContact = new Contact(FirstName = 'Fname3', LastName = 'Lname3', cel_ext_sale_associate_code__c = 'CoNTACT.C');
            insert cContact;
            Account aAccount = new Account(
                FirstName = 'Fname',
                LastName = 'Lname',
                cel_customer_main_store__c = 'FR001',
                cel_segmentation__c = 'VIC'
            );
            insert aAccount;
            User u = new User(
                alias = 'test123',
                email = 'test1234@celine.fr',
                cel_UserCube_ID__c = 'test2',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                IsActive = true,
                cel_user_employee_status__c = 'ATE',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'FR001',
                cel_CEGID_Retail_User_Code__c = 'AUSER.ID',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = aContact.id,
                cel_Retail_User_Spoken_Language__c = 'ENG',
                cel_Entry_Date__c = Date.today().addDays(-2)
            );
            insert u;
        }
        // Data for korean omni task translation
        System.runAs(userKor) {
            Account accountKor = new Account(FirstName = 'Kor', LastName = 'ean');
            Account accountKor2 = new Account(FirstName = 'Kor2', LastName = 'ean2');
            insert accountKor;
            insert accountKor2;
            List<Task> tasks = new List<Task>();
            Task omniKorTaskAIS = new Task(
                ActivityDate = Date.today().addDays(+5),
                cel_Activity_Status__c = 'TODO',
                whatid = accountKor.id,
                cel_order_status__c = 'available-in-store',
                cel_customer_task_type__c = 'OMN',
                cel_omni_order_id__c = 'KOR001',
                cel_is_suborder__c = true
            );
            tasks.add(omniKorTaskAIS);
            Task omniKorTaskOSRPU = new Task(
                ActivityDate = Date.today().addDays(+5),
                whatid = accountKor2.id,
                cel_order_status__c = 'order-still-ready-pick-up',
                cel_customer_task_type__c = 'OMN',
                cel_omni_order_id__c = 'KOR002'
            );
            tasks.add(omniKorTaskOSRPU);
            insert tasks;
        }
    }

    @isTest
    static void testOMNITaskDescriptionForIT_DE_CZ() {
        Task t1 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO239933'
            LIMIT 1
        ];
        Task t2 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO33993'
            LIMIT 1
        ];
        Task t3 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO239930'
            LIMIT 1
        ];
        Task t4 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO339931'
            LIMIT 1
        ];
        Task t5 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO2399300'
            LIMIT 1
        ];
        Task t6 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO3399310'
            LIMIT 1
        ];
        Task t7 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO2399301'
            LIMIT 1
        ];
        Task t8 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO33993101'
            LIMIT 1
        ];

        String aTaskStatus1 = t1.cel_order_status__c.tolowercase() + '_' + string.valueOf(t1.cel_is_suborder__c);
        String DescriptionCMT1 = TaskOmniContent.get(aTaskStatus1).cel_description_EN__c;
        String Description1 = DescriptionCMT1.replaceAll('\\[' + '.*' + '\\]', t1.cel_omni_order_id__c);

        String aTaskStatus2 = t2.cel_order_status__c.tolowercase() + '_' + string.valueOf(t2.cel_is_suborder__c);
        String DescriptionCMT2 = TaskOmniContent.get(aTaskStatus2).cel_description_EN__c;
        String Description2 = DescriptionCMT2.replaceAll('\\[' + '.*' + '\\]', t2.cel_omni_order_id__c);

        String aTaskStatus3 = t3.cel_order_status__c.tolowercase() + '_' + string.valueOf(t3.cel_is_suborder__c);
        String DescriptionCMT3 = TaskOmniContent.get(aTaskStatus3).cel_description_EN__c;
        String Description3 = DescriptionCMT3.replaceAll('\\[' + '.*' + '\\]', t3.cel_omni_order_id__c);

        String aTaskStatus4 = t4.cel_order_status__c.tolowercase() + '_' + string.valueOf(t4.cel_is_suborder__c);
        String DescriptionCMT4 = TaskOmniContent.get(aTaskStatus4).cel_description_EN__c;
        String Description4 = DescriptionCMT4.replaceAll('\\[' + '.*' + '\\]', t4.cel_omni_order_id__c);

        String aTaskStatus5 = t5.cel_order_status__c.tolowercase() + '_' + string.valueOf(t5.cel_is_suborder__c);
        String DescriptionCMT5 = TaskOmniContent.get(aTaskStatus5).cel_description_EN__c;
        String Description5 = DescriptionCMT5.replaceAll('\\[' + '.*' + '\\]', t5.cel_omni_order_id__c);

        String aTaskStatus6 = t6.cel_order_status__c.tolowercase() + '_' + string.valueOf(t6.cel_is_suborder__c);
        String DescriptionCMT6 = TaskOmniContent.get(aTaskStatus6).cel_description_EN__c;
        String Description6 = DescriptionCMT6.replaceAll('\\[' + '.*' + '\\]', t6.cel_omni_order_id__c);

        String aTaskStatus7 = t7.cel_order_status__c.tolowercase() + '_' + string.valueOf(t7.cel_is_suborder__c);
        String DescriptionCMT7 = TaskOmniContent.get(aTaskStatus7).cel_description_EN__c;
        String Description7 = DescriptionCMT7.replaceAll('\\[' + '.*' + '\\]', t7.cel_omni_order_id__c);

        String aTaskStatus8 = t8.cel_order_status__c.tolowercase() + '_' + string.valueOf(t8.cel_is_suborder__c);
        String DescriptionCMT8 = TaskOmniContent.get(aTaskStatus8).cel_description_EN__c;
        String Description8 = DescriptionCMT8.replaceAll('\\[' + '.*' + '\\]', t8.cel_omni_order_id__c);

        //Test description for suborder = true
        System.assertEquals(Description1, t1.description, 'Both descriptions should be equals for OMN tasks with suborder true !!!');
        System.assertEquals(Description3, t3.description, 'Both descriptions should be equals for OMN tasks with suborder true !!!');
        System.assertEquals(Description5, t5.description, 'Both descriptions should be equals for OMN tasks with suborder true !!!');
        System.assertEquals(Description7, t7.description, 'Both descriptions should be equals for OMN tasks with suborder true !!!');

        //Test description for suborder = false
        System.assertEquals(Description2, t2.description, 'Both descriptions should be equals for OMN tasks with suborder false !!!');
        System.assertEquals(Description4, t4.description, 'Both descriptions should be equals for OMN tasks with suborder false !!!');
        System.assertEquals(Description6, t6.description, 'Both descriptions should be equals for OMN tasks with suborder false !!!');
        System.assertEquals(Description8, t8.description, 'Both descriptions should be equals for OMN tasks with suborder false !!!');
    }

    @isTest
    static void testSpecificDescsriptionIT() {
        Task t1 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO139932'
            LIMIT 1
        ];
        Task t2 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ITO139933'
            LIMIT 1
        ];
        Task t3 = [
            SELECT Id, description, cel_is_suborder__c, cel_order_status__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'ENG139933'
            LIMIT 1
        ];

        String aTaskStatus1 = t1.cel_order_status__c.tolowercase() + '_' + string.valueOf(t1.cel_is_suborder__c) + '_ITO';
        String DescriptionCMT1 = TaskOmniContent.get(aTaskStatus1).cel_description_EN__c;
        String Description1 = DescriptionCMT1.substringBefore('[') + t1.cel_omni_order_id__c + DescriptionCMT1.substringAfter(']');

        String aTaskStatus2 = t2.cel_order_status__c.tolowercase() + '_' + string.valueOf(t2.cel_is_suborder__c) + '_ITO';
        String DescriptionCMT2 = TaskOmniContent.get(aTaskStatus2).cel_description_EN__c;
        String Description2 = DescriptionCMT2.substringBefore('[') + t2.cel_omni_order_id__c + DescriptionCMT2.substringAfter(']');

        String aTaskStatus3 = t3.cel_order_status__c.tolowercase() + '_' + string.valueOf(t3.cel_is_suborder__c);
        String DescriptionCMT3 = TaskOmniContent.get(aTaskStatus3).cel_description_EN__c;
        String Description3 = DescriptionCMT3.substringBefore('[') + t3.cel_omni_order_id__c + DescriptionCMT3.substringAfter(']');

        //Test description for suborder = true
        System.assertEquals(Description1, t1.description, 'Both descriptions should be equals for OMN tasks with suborder true !!!');
        //Test description for suborder = false
        System.assertEquals(Description2, t2.description, 'Both descriptions should be equals for OMN tasks with suborder false !!!');
        //Test description for suborder = false and not specific IT
        System.assertEquals(Description3, t3.description, 'Both descriptions should be equals for OMN tasks with suborder false !!!');
    }

    @isTest
    static void testOnInsert() {
        Test.startTest();
        //TestOmniChannelTask
        Task t = [SELECT Id, subject, cel_priority__c, cel_duration__c FROM Task WHERE cel_order_status__c = 'available-in-store' LIMIT 1];
        System.assertEquals(TaskOmniContent.get('available-in-store_false').cel_subject_EN__c, t.Subject, 'Both subjects should be equal !!!');
        Account a = [SELECT Id, PersonContactId FROM Account WHERE name = 'accTest' LIMIT 1];
        Case aCase = [SELECT Id, cel_ccare_claim_status__c FROM Case WHERE cel_ccare_claim_status__c = 'CLDTC' LIMIT 1];
        Task aCcareTask = [
            SELECT Id, cel_Customer_Task_Type__c, ActivityDate, cel_End_Date__c, whoid, Description, cel_claim_status__c
            FROM Task
            WHERE whatId = :aCase.Id
            LIMIT 1
        ];
        Case DESCase = [SELECT Id, cel_ccare_claim_status__c, cel_ccare_claim_source__c FROM Case WHERE cel_ccare_claim_status__c = 'CMTBI' LIMIT 1];
        Task aCcareTaskDES = [
            SELECT Id, cel_Customer_Task_Type__c, cel_ccare_claim_unit_assignment__c
            FROM Task
            WHERE whatid = :DESCase.Id AND cel_Activity_Status__c = 'TODO'
            LIMIT 1
        ];
        System.assertEquals(
            DESCase.cel_ccare_claim_source__c,
            aCcareTaskDES.cel_ccare_claim_unit_assignment__c,
            'Claim Unit Assignment of task should be equal to claim source for CMTBI Tasks!!!'
        );
        String key = String.join(new List<String>{ aCcareTask.cel_Customer_Task_Type__c, aCase.cel_ccare_claim_status__c }, '_');
        String DescriptionCMT = taskCustomMetadata.get(key).cel_description__c;
        System.assertEquals(DescriptionCMT, aCcareTask.Description, 'Both description should be equal !!!');
        System.assertEquals(a.PersonContactId, aCcareTask.whoid, ' task whoid must be aqual to Account PersonContactId !!!');
        System.assertEquals('CCR', aCcareTask.cel_Customer_Task_Type__c, 'Customer type for ccare tasks should be CCR !!!');
        System.assertEquals((date) date.today(), aCcareTask.ActivityDate, 'Both dates should be equals to today !!!');
        System.assertEquals(aCase.cel_ccare_claim_status__c, aCcareTask.cel_claim_status__c, 'Both status should be equals  !!!');
        System.assertEquals(
            aCcareTask.ActivityDate.addDays(Integer.valueOf(taskCustomMetadata.get(key).cel_end_date__c)),
            aCcareTask.cel_End_Date__c,
            'End date should be equal to activityDate + 7 days !!!'
        );
        Account b = [
            SELECT id, cel_Last_interaction_Date__c, cel_last_outreach_date__c, cel_creation_date__c, FirstName
            FROM account
            WHERE FirstName = 'TestDone' AND LastName = 'AccountDone'
            LIMIT 1
        ];
        Test.stopTest();

        //TestLastoutreachDate
        System.assertEquals(b.cel_last_outreach_date__c, Date.today(), 'Last outreach date must be equal to Today');
        //Duration and Priority
        System.assertEquals(t.cel_priority__c, 1, 'Priorities should be equal to 1 for OMN tasks !!!');
        System.assertEquals(t.cel_duration__c, 15, 'Duration should be equal to 15 for OMN tasks !!!');
        //TestCMPTask
        Task t2 = [SELECT Id, cel_priority__c, cel_duration__c FROM Task WHERE cel_CAM__c = TRUE LIMIT 1];
        //Duration and Priority
        System.assertEquals(t2.cel_priority__c, 6, 'Priorities should be equal to 6 for CAM tasks !!!');
        System.assertEquals(t2.cel_duration__c, 20, 'Duration should be equal to 20 for CAM tasks !!!');
        //TestPAMtASK
        Task TPAM = [SELECT Id, cel_priority__c, cel_duration__c FROM Task WHERE cel_Customer_Task_Type__c = 'PAM' LIMIT 1];
        //Duration and Priority
        System.assertEquals(TPAM.cel_priority__c, 21, 'Priorities should be equal to 20 for PAM tasks !!!');
        System.assertEquals(TPAM.cel_duration__c, 15, 'Duration should be equal to 15 for PAM tasks !!!');
    }

    @isTest
    static void testOnUpdate() {
        Task t = [SELECT Id, cel_task_completion_date__c FROM Task WHERE Subject = 'email' LIMIT 1];
        Task t2 = [SELECT Id FROM Task WHERE cel_CAM__c = TRUE LIMIT 1];
        Test.startTest();
        t.cel_Activity_Status__c = 'DONE';
        t2.cel_Activity_Status__c = 'DONE';
        update t;
        update t2;
        Test.stopTest();
        Account b = [
            SELECT id, cel_Last_interaction_Date__c, cel_last_outreach_date__c, cel_creation_date__c, FirstName
            FROM account
            WHERE FirstName = 'Test'
            LIMIT 1
        ];
        cel_Campaign_Member_Status__c cp = [SELECT Id, cel_Contacted__c, cel_date_of_contact__c FROM cel_Campaign_Member_Status__c LIMIT 1];
        t = [SELECT Id, cel_task_completion_date__c FROM Task WHERE Subject = 'email' LIMIT 1];
        //TestCompletionDate
        System.assertEquals(t.cel_task_completion_date__c, Date.today());
        //TestCAmpaignCamId
        System.assertEquals(cp.cel_Contacted__c, true);
        System.assertEquals(cp.cel_date_of_contact__c, Date.today());
        //TestLastoutreachDate
        System.assertEquals(b.cel_last_outreach_date__c, Date.today(), 'Last outreach date must be equal to Today');
    }

    @isTest
    static void testRecommendedMainSa() {
        Contact aContact = [SELECT id FROM contact WHERE firstname = 'Fname1' LIMIT 1];
        Contact bContact = [SELECT id FROM contact WHERE firstname = 'Fname2' LIMIT 1];
        Contact cContact = [SELECT Id FROM contact WHERE cel_ext_sale_associate_code__c = 'CoNTACT.C'];
        Account aAccount = [SELECT id FROM account WHERE firstname = 'Fname' LIMIT 1];
        Test.startTest();
        Account aAccountTotest = new Account(
                FirstName = 'Fname',
                LastName = 'Lname',
                cel_customer_main_store__c = 'FR001',
                cel_segmentation__c = 'VIC'
        );
        insert aAccountTotest ;
        cel_reassigned_SA__c rMain = new cel_reassigned_SA__c(cel_main_sa_recommended__c = 'USER.ID', cel_customer__c = aAccount.id);
        insert rMain;
        cel_reassigned_SA__c rMain2 = new cel_reassigned_SA__c(cel_main_sa_recommended__c = 'USER.ID1', cel_customer__c = aAccount.id, cel_main_sa_final__c = 'USER.ID2');
		insert rMain2;
        Task aTask = [
            SELECT Id, cel_reassigned_SA__c, owner.name, cel_Customer_Task_Type__c
            FROM Task
            WHERE cel_reassigned_SA__c = :rMain.Id
            LIMIT 1
        ];
        System.assertEquals('TCR', aTask.cel_Customer_Task_Type__c, 'Task type should be TCR !!!');
        aTask.cel_Activity_Status__c = 'NOTD';
        aTask.cel_Activity_Closure_Reason__c = 'CLSA';
        update aTask;
        cel_reassigned_SA__c reMain = [
            SELECT id, cel_main_sa_recommended__c, cel_main_sa_final__c
            FROM cel_reassigned_SA__c
            WHERE id = :aTask.cel_reassigned_SA__c
            LIMIT 1
        ];
        System.assertEquals(reMain.cel_main_sa_recommended__c, reMain.cel_main_sa_final__c, 'Recommended must be the same us final');
		Task aTask2 = [
            SELECT Id, cel_reassigned_SA__c, owner.name, cel_Customer_Task_Type__c
            FROM Task
            WHERE cel_reassigned_SA__c = :rMain2.Id
            LIMIT 1
        ];
        System.assertEquals('TCR', aTask2.cel_Customer_Task_Type__c, 'Task type should be TCR !!!');
		aAccountTotest.cel_main_SA__c = cContact.Id;
        update aAccountTotest ;
        cel_reassigned_SA__c reMain2 = [
            SELECT id, cel_main_sa_recommended__c, cel_main_sa_final__c
            FROM cel_reassigned_SA__c
            WHERE id = :aTask2.cel_reassigned_SA__c
            LIMIT 1
        ];
        System.assertEquals('USER.ID2', reMain2.cel_main_sa_final__c, 'Final main should be not the recommeneded when we update the main Sa in account !!!');
        Test.stopTest();
    }

    @isTest
    static void testKoreanOmniTranslation() {
        Test.startTest();
        Task aisTask = [
            SELECT Id, subject, description, cel_priority__c, cel_duration__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'KOR001'
            LIMIT 1
        ];
        Task osrtpuTask = [
            SELECT Id, subject, description, cel_priority__c, cel_duration__c, cel_omni_order_id__c
            FROM Task
            WHERE cel_omni_order_id__c = 'KOR002'
            LIMIT 1
        ];
        String osrtpuTaskTaskDesc =
            TaskOmniContent.get('order-still-ready-pick-up_false').cel_description_KOR__c.substringBefore('[') +
            osrtpuTask.cel_omni_order_id__c +
            TaskOmniContent.get('order-still-ready-pick-up_false').cel_description_KOR__c.substringAfter(']');
        String aisTaskDesc =
            TaskOmniContent.get('available-in-store_true').cel_description_KOR__c.substringBefore('[') +
            aisTask.cel_omni_order_id__c +
            TaskOmniContent.get('available-in-store_true').cel_description_KOR__c.substringAfter(']');
        System.assertEquals(TaskOmniContent.get('available-in-store_true').cel_subject_KOR__c, aisTask.subject, 'Both subject must be equal');
        System.assertEquals(
            TaskOmniContent.get('order-still-ready-pick-up_false').cel_subject_KOR__c,
            osrtpuTask.subject,
            'Both subject must be equal'
        );

        System.assertEquals(aisTaskDesc, aisTask.description, 'Both descriptions must be equal in korean language');
        System.assertEquals(osrtpuTaskTaskDesc, osrtpuTask.description, 'Both descriptions must be equal in korean language');
        Test.stopTest();
    }
    @isTest
    static void taskOwnerAssignation() {
        List<User> salesAssociates = new List<User>();
        List<Task> openTasks = new List<Task>();
        List<Task> doneTasks = new List<Task>();
        List<Task> tasks = new List<Task>();
        id ownerTaskID = [SELECT id FROM Group WHERE type = 'Queue' AND developerName = 'cel_ecom_task_assignation' LIMIT 1].id;
        Profile salesAssociate = [SELECT id, name FROM profile WHERE name = 'Sales Associate' LIMIT 1];
        Test.startTest();
        User salesAssociate1 = new User(
            alias = 'SA1',
            email = 'salesAssociate1@celine.fr',
            cel_UserCube_ID__c = 'SA01',
            emailencodingkey = 'UTF-8',
            lastname = 'SA1',
            languagelocalekey = 'fr',
            cel_CEGID_Retail_User_Code__c = 'SA01',
            localesidkey = 'fr_FR_EURO',
            profileid = salesAssociate.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR004',
            cel_CEGID_Main_Store_Name__c = 'FR004',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            IsActive = true
        );
        User salesAssociate2 = new User(
            alias = 'SA2',
            email = 'salesAssociate2@celine.fr',
            cel_UserCube_ID__c = 'SA02',
            emailencodingkey = 'UTF-8',
            lastname = 'SA2',
            languagelocalekey = 'fr',
            cel_CEGID_Retail_User_Code__c = 'SA02',
            localesidkey = 'fr_FR_EURO',
            profileid = salesAssociate.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR004',
            cel_CEGID_Main_Store_Name__c = 'FR004',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            IsActive = true
        );
        User salesAssociate3 = new User(
            alias = 'SA3',
            email = 'salesAssociate3@celine.fr',
            cel_UserCube_ID__c = 'SA03',
            emailencodingkey = 'UTF-8',
            lastname = 'SA3',
            languagelocalekey = 'fr',
            cel_CEGID_Retail_User_Code__c = 'SA03',
            localesidkey = 'fr_FR_EURO',
            profileid = salesAssociate.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'CEL01',
            cel_CEGID_Main_Store_Name__c = 'CEL01',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            IsActive = true
        );
        User salesAssociate4 = new User(
            alias = 'SA4',
            email = 'salesAssociate4@celine.fr',
            cel_UserCube_ID__c = 'SA04',
            emailencodingkey = 'UTF-8',
            lastname = 'SA4',
            languagelocalekey = 'fr',
            cel_CEGID_Retail_User_Code__c = 'SA04',
            localesidkey = 'fr_FR_EURO',
            profileid = salesAssociate.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'FR001',
            cel_CEGID_Main_Store_Name__c = 'FR001',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP',
            IsActive = true
        );
        salesAssociates.add(salesAssociate1);
        salesAssociates.add(salesAssociate2);
        salesAssociates.add(salesAssociate3);
        salesAssociates.add(salesAssociate4);
        insert salesAssociates;
        // Create done tasks
        Task doneTask1 = new Task(
            Subject = 'Done Task 1',
            cel_Activity_Status__c = 'DONE',
            Status = 'CLOSED',
            cel_customer_task_type__c = 'WE',
            cel_task_completion_date__c = Date.today().addDays(-2),
            OwnerId = salesAssociate1.Id
        );
        Task doneTask2 = new Task(
            Subject = 'Done Task 2',
            cel_Activity_Status__c = 'DONE',
            Status = 'CLOSED',
            cel_customer_task_type__c = 'WE',
            cel_task_completion_date__c = Date.today().addDays(-2),
            OwnerId = salesAssociate2.Id
        );
        Task doneTask3 = new Task(
            Subject = 'Done Task 3',
            cel_Activity_Status__c = 'DONE',
            Status = 'CLOSED',
            cel_customer_task_type__c = 'WE',
            cel_task_completion_date__c = Date.today().addDays(-2),
            OwnerId = salesAssociate3.Id
        );
        Task doneTask4 = new Task(
            Subject = 'Done Task 3',
            cel_Activity_Status__c = 'DONE',
            Status = 'CLOSED',
            cel_customer_task_type__c = 'WE',
            cel_task_completion_date__c = Date.today().addDays(-14),
            OwnerId = salesAssociate4.Id
        );
        doneTasks.add(doneTask1);
        doneTasks.add(doneTask2);
        doneTasks.add(doneTask3);
        doneTasks.add(doneTask4);
        insert doneTasks;
        //Create Open Tasks
        Task openTask1 = new Task(
            Subject = 'Open Task 1',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            OwnerId = salesAssociate1.Id,
            cel_owner_store__c = 'FR004'
        );
        OpenTasks.add(openTask1);
        Task openTask2 = new Task(
            Subject = 'Open Task 2',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            OwnerId = salesAssociate1.Id,
            cel_owner_store__c = 'FR004'
        );
        OpenTasks.add(openTask2);
        Task openTask3 = new Task(
            Subject = 'Open Task 3',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            OwnerId = salesAssociate2.Id,
            cel_owner_store__c = 'FR004'
        );
        OpenTasks.add(openTask3);
        Task openTask4 = new Task(
            Subject = 'Open Task 4',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            OwnerId = salesAssociate4.Id,
            cel_owner_store__c = 'FR001'
        );
        OpenTasks.add(openTask4);
        insert OpenTasks;
        List<Task> taskOpenForSalesAssociate1 = [SELECT id FROM TASK WHERE cel_Activity_Status__c = 'TODO' AND OwnerId = :SalesAssociate1.id];
        List<Task> taskOpenForSalesAssociate2 = [SELECT id FROM TASK WHERE cel_Activity_Status__c = 'TODO' AND OwnerId = :SalesAssociate2.id];
        System.AssertEquals(2, taskOpenForSalesAssociate1.size(), 'Sales associate 1 must have 2 tasks open before assignation!!!!');
        System.AssertEquals(1, taskOpenForSalesAssociate2.size(), 'Sales associate 2 must have 1 tasks open before assignation!!!!');
        // Assignation Owner for TASK That have owner is a queue
        Task testTask1 = new Task(
            Subject = 'Test Task 1',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            cel_customer_task_type__c = 'WE',
            OwnerId = ownerTaskID,
            cel_owner_store__c = 'FR004'
        );
        tasks.add(testTask1);
        Task testTask2 = new Task(
            Subject = 'Test Task 2',
            cel_Activity_Status__c = 'DONE',
            Status = 'OPEN',
            cel_customer_task_type__c = 'WE',
            OwnerId = ownerTaskID,
            cel_owner_store__c = 'FR004'
        );
        tasks.add(testTask2);
        // Test use case where no sales associtate had an open task for a store : so wi will assign it randomly
        Task testTask3 = new Task(
            Subject = 'Test Task 3',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            cel_customer_task_type__c = 'WE',
            OwnerId = ownerTaskID,
            cel_owner_store__c = 'CEL01'
        );
        tasks.add(testTask3);
        Task testTask4 = new Task(
            Subject = 'Test Task 4',
            cel_Activity_Status__c = 'TODO',
            Status = 'OPEN',
            cel_customer_task_type__c = 'WE',
            OwnerId = ownerTaskID,
            cel_owner_store__c = 'FR001'
        );
        tasks.add(testTask4);
        insert tasks;
        Test.stopTest();
        TASK firstTaskToTest = [SELECT ID, OwnerId FROM TASK WHERE Subject = 'Test Task 1'];
        System.AssertEquals(salesAssociate2.id, firstTaskToTest.OwnerID, 'The task owner must be sales associate 2 !!!!');
        List<Task> taskOpenForSalesAssociate2AfterAssignation = [
            SELECT id, subject
            FROM TASK
            WHERE cel_Activity_Status__c = 'TODO' AND OwnerId = :SalesAssociate2.id
        ];
        System.AssertEquals(2, taskOpenForSalesAssociate2AfterAssignation.size(), 'Sales associate 2 must have 2 tasks open after assignation!!!!');
        TASK thirdTaskToTest = [SELECT ID, OwnerId FROM TASK WHERE Subject = 'Test Task 3'];
        System.AssertEquals(salesAssociate3.id, thirdTaskToTest.OwnerID, 'The task owner must be sales associate 3  !!!!');
        List<Task> taskOpenForSalesAssociate3AfterAssignation = [
            SELECT id, subject
            FROM TASK
            WHERE cel_Activity_Status__c = 'TODO' AND OwnerId = :SalesAssociate3.id
        ];
        System.AssertEquals(1, taskOpenForSalesAssociate3AfterAssignation.size(), 'Sales associate 3 must have 1 tasks open after assignation!!!!');
    }
}