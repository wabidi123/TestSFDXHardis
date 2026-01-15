@istest
public class CEL_CampaignMStatusTriggerHandler_Test {
    @testSetup
    static void setup() {
        ID personAccountRtID = CEL_Constants.peronAccountRtID;
        List<Recordtype> listRec = [
            SELECT id, name
            FROM recordtype
            WHERE developerName = 'ParentAction' OR developerName = 'ChildAction'
            ORDER BY developerName
        ];
        Account martin = new Account(
            RecordTypeId = personAccountRtID,
            cel_email_2__c = 'Martin@test.com',
            cel_PersonEmail__c = 'Martin@test.com',
            cel_ext_account_id__c = 'DIG000124',
            FirstName = 'Martin',
            LastName = 'Rosso',
            PersonHomePhone = '123456',
            PersonMobilePhone = '123456',
            PersonOtherPhone = '123456',
            cel_other_phone__c = '123456',
            cel_optin_sms__c = false,
            cel_second_email_validity__c = false,
            cel_id_check__c = false,
            cel_MTO__c = false,
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '123456'
        );
        insert martin;

        Contact aContact = new Contact(FirstName = 'TestSA', LastName = 'TestSA');
        insert aContact;

        Account accountStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Best Client Birthday',
            name = 'storetest',
            cel_store_code_Y2__c = 'FR001'
        );
        insert accountStore;

        account accountCm = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '147852369',
            FirstName = 'Testcm',
            LastName = 'Testcm',
            cel_local_customer__c = false,
            cel_main_SA__c = aContact.Id,
            cel_main_store__c = accountStore.Id
        );
        insert accountCm;

        Campaign c = new Campaign(
            recordtypeid = listRec.get(0).id,
            name = 'TEst',
            type = 'Clienteling',
            cel_Category__c = 'COLLECTION LAUNCH',
            startDate = System.Today().addDays(-1),
            enddate = System.Today().addDays(+2)
        );
        insert c;

        cel_Campaign_Member_Status__c cms = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = c.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000124',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = martin.Id
        );
        insert cms;

        cel_Campaign_Member_Status__c cms1 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = c.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = '147852369',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = accountCm.Id
        );
        insert cms1;
    }
    @isTest
    static void testInsertCampaignMembers() {
        List<cel_Campaign_Member_Status__c> ls = [SELECT Id FROM cel_Campaign_Member_Status__c];
        List<Campaign> lsCamp = [SELECT Id FROM Campaign];
        List<Account> lsAccount = [SELECT Id FROM Account];
        cel_Campaign_Member_Status__c cms = [
            SELECT cel_client_sa__c, cel_client_store__c
            FROM cel_Campaign_Member_Status__c
            WHERE cel_ext_account_id__c = '147852369'
        ];
        contact contactSA = [SELECT NAME FROM Contact WHERE FirstName = 'TestSA' LIMIT 1];
        System.assertEquals(2, ls.size(), 'Size of campaign member status list should be 1 !!!');
        System.assertEquals(3, lsAccount.size(), 'Size of accounts list should be 1 !!!');
        System.assertEquals(1, lsCamp.size(), 'Size of campaigns should be 1 !!!');
        System.assertEquals(contactSA.Name, cms.cel_client_sa__c, ' SA should be TestSA TestSA !!!');
        System.assertEquals('FR001', cms.cel_client_store__c, ' Store should be FR001 !!!');
    }
    @isTest
    static void testUpdateCampaignMembers() {
        cel_Campaign_Member_Status__c campStatu = [SELECT Id, cel_Purchasing__c, cel_show_up__c FROM cel_Campaign_Member_Status__c LIMIT 1];
        Test.startTest();
        campStatu.cel_Purchasing__c = true;
        campStatu.cel_show_up__c = true;
        update campStatu;
        Test.stopTest();
        cel_Campaign_Member_Status__c campStatuRe = [SELECT Id, cel_Purchasing__c, cel_show_up__c FROM cel_Campaign_Member_Status__c LIMIT 1];
        Campaign aCamp = [SELECT Id, startDate FROM Campaign];
        System.assertEquals(true, campStatuRe.cel_Purchasing__c, 'Purchasing should be true !!!');
        System.assertEquals(true, campStatuRe.cel_show_up__c, 'Show up should be true !!!');
    }
    @isTest
    static void createEventTaskFromCampaign() {
        List<Campaign> eventCampaigns = new List<Campaign>();
        List<Account> customers = new List<Account>();
        List<cel_Campaign_Member_Status__c> campMemberStatus = new List<cel_Campaign_Member_Status__c>();
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        Campaign camp1 = new Campaign(
            name = 'Event Campaign 1',
            description = 'Event Campaign to insert 1',
            cel_Category__c = 'Cocktail',
            startDate = System.Today(),
            enddate = System.Today().addDays(2),
            cel_event_script__c = 'This is script.',
            Type = 'Event',
            cel_conversion_start_date__c = System.Today(),
            cel_conversion_end_date__c = System.Today().addDays(2),
            cel_event_location__c = 'Fr'
        );
        eventCampaigns.add(camp1);
        Campaign camp2 = new Campaign(
            name = 'Event Campaign 2',
            cel_Category__c = 'Cocktail',
            startDate = System.Today().addDays(1),
            enddate = System.Today().addDays(3),
            cel_event_script__c = 'This is script.',
            Type = 'Event',
            cel_conversion_start_date__c = System.Today(),
            cel_conversion_end_date__c = System.Today().addDays(2),
            cel_event_location__c = 'Fr'
        );
        eventCampaigns.add(camp2);
        Campaign camp3 = new Campaign(
            name = 'NO Event Campaign 2',
            type = 'Clienteling',
            cel_Category__c = 'COLLECTION LAUNCH',
            startDate = System.Today().addDays(1),
            enddate = System.Today().addDays(3)
        );
        eventCampaigns.add(camp3);

        Campaign camp4 = new Campaign(
            name = 'Event Campaign 4',
            cel_Category__c = 'Cocktail',
            startDate = System.Today().addDays(1),
            enddate = System.Today().addDays(3),
            cel_event_script__c = 'make this check-in.',
            Type = 'Event',
            cel_conversion_start_date__c = System.Today(),
            cel_conversion_end_date__c = System.Today().addDays(2),
            cel_event_location__c = 'Fr'
        );
        insert camp4;

        insert eventCampaigns;
        Account customer1 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customer1@test.com',
            cel_PersonEmail__c = 'customer1@test.com',
            cel_ext_account_id__c = 'DIG000050',
            FirstName = 'customer1',
            LastName = 'Rosso',
            PersonHomePhone = '00001111',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00110022'
        );
        customers.add(customer1);
        Account customer2 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customer2@test.com',
            cel_PersonEmail__c = 'customer2@test.com',
            cel_ext_account_id__c = 'DIG000051',
            FirstName = 'customer2',
            LastName = 'Martin',
            PersonHomePhone = '00002222',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00330022'
        );
        customers.add(customer2);
        Account customer3 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customer3@test.com',
            cel_PersonEmail__c = 'customer3@test.com',
            cel_ext_account_id__c = 'DIG000055',
            FirstName = 'customer3',
            LastName = 'customer3',
            PersonHomePhone = '00003333',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00440033'
        );
        customers.add(customer3);
        Account customer4 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customer4@test.com',
            cel_PersonEmail__c = 'customer4@test.com',
            cel_ext_account_id__c = 'DIG000065',
            FirstName = 'customer4',
            LastName = 'customer4',
            PersonHomePhone = '00002233',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00445033'
        );
        customers.add(customer4);
        Account customerCheckin = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customerCheckin@test.com',
            cel_PersonEmail__c = 'customerCheckin@test.com',
            cel_ext_account_id__c = 'DIG000200',
            FirstName = 'customerCheckin',
            LastName = 'customerCheckin',
            PersonHomePhone = '12579782',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00445180'
        );
        customers.add(customerCheckin);
        insert customers;
        cel_Campaign_Member_Status__c cms1 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp1.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000050',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customer1.Id
        );
        campMemberStatus.add(cms1);
        cel_Campaign_Member_Status__c cms2 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp1.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000051',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customer2.Id
        );
        campMemberStatus.add(cms2);
        cel_Campaign_Member_Status__c cms3 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp2.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000055',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customer3.Id
        );
        campMemberStatus.add(cms3);
        cel_Campaign_Member_Status__c cms4 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp3.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000065',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customer4.Id
        );
        campMemberStatus.add(cms4);
        cel_Campaign_Member_Status__c cmscheck = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp4.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000065',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customerCheckin.Id
        );
        campMemberStatus.add(cmscheck);
        insert campMemberStatus;
        Test.startTest();
        for (Campaign c : eventCampaigns) {
            c.status = 'Active';
        }
        camp4.status = 'Check-In';
        update camp4;
        update eventCampaigns;
        List<Task> eventTasks = [SELECT Id FROM TASK WHERE cel_Customer_Task_Type__c = 'EVT'];
        System.assertEquals(4, eventTasks.size(), '4 Event Tasks must be created !!!');
        List<Task> eventTasksFromCampaign1 = [
            SELECT
                Id,
                ActivityDate,
                cel_End_Date__c,
                cel_CAM_ID__c,
                Subject,
                Description,
                cel_Customer_Task_Type__c,
                OwnerId,
                AccountId,
                cel_do_not_display__c
            FROM TASK
            WHERE cel_CAM_ID__c = :cms1.Id OR cel_CAM_ID__c = :cms2.Id
        ];
        System.assertEquals(2, eventTasksFromCampaign1.size(), '2 Event Tasks must be created for first campaign !!!');
        for (Task atask : eventTasksFromCampaign1) {
            System.assertEquals(camp1.StartDate, atask.ActivityDate, 'Task start date must be equal to the first campaign start date!!!');
            System.assertEquals(camp1.EndDate, atask.cel_End_Date__c, 'Task end must be equal to the first campaign end date!!!');
            System.assertEquals(camp1.Name, atask.Subject, 'Task subject must be equal to the first campaign name!!!');
            System.assertEquals(camp1.cel_event_script__c, atask.Description, 'Task description must be equal to the first campaign script!!!');
            System.assertEquals('EVT', atask.cel_Customer_Task_Type__c, 'Task type must be EVT');
            System.assertEquals(true, atask.cel_do_not_display__c, ' Do not display  must be true');
        }
        List<Task> eventTasksFromCampaign2 = [
            SELECT Id, ActivityDate, cel_End_Date__c, cel_CAM_ID__c, Subject, Description, cel_Customer_Task_Type__c, OwnerId, AccountId
            FROM TASK
            WHERE cel_CAM_ID__c = :cms3.Id AND cel_Customer_Task_Type__c = 'EVT'
        ];
        System.assertEquals(1, eventTasksFromCampaign2.size(), '1 Event Tasks must be created for second campaign !!!');
        Account acustomer = [SELECT id, OwnerId FROM Account WHERE cel_ext_account_id__c = 'DIG000050'];
        Task eventTask = [
            SELECT id, cel_CAM_ID__c, OwnerId, AccountId
            FROM TASK
            WHERE cel_CAM_ID__c = :cms1.Id AND cel_Customer_Task_Type__c = 'EVT'
        ];
        System.assertEquals(cms1.Id, eventTask.cel_CAM_ID__c, 'Campaign Member id must be equal in cel_CAM_ID__c !');
        System.assertEquals(acustomer.OwnerID, eventTask.OwnerId, 'Event task must be asssigned to the owner of the customer!');
        System.assertEquals(customer1.Id, eventTask.AccountId, 'Event task must be attached to the customer');
        List<Task> eventTasksFromCampaign3 = [
            SELECT Id, ActivityDate, cel_End_Date__c, cel_CAM_ID__c, Subject, Description, cel_Customer_Task_Type__c, OwnerId, AccountId
            FROM TASK
            WHERE cel_CAM_ID__c = :cms4.Id AND cel_Customer_Task_Type__c = 'EVT'
        ];
        System.assertEquals(
            0,
            eventTasksFromCampaign3.size(),
            '0 Event Tasks must be created for third campaign because is not an event campaign!!!'
        );
        List<Task> eventTasksFromCampaign4 = [
            SELECT Id, ActivityDate, cel_End_Date__c, cel_CAM_ID__c, Subject, Description, cel_Customer_Task_Type__c, OwnerId, AccountId
            FROM TASK
            WHERE cel_CAM_ID__c = :cmscheck.Id AND cel_Customer_Task_Type__c = 'EVT'
        ];
        System.assertEquals(1, eventTasksFromCampaign4.size(), '1 Event Tasks must be created for the campaign with status check-in !!');

        Account customer5 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customer5@test.com',
            cel_PersonEmail__c = 'customer5@test.com',
            cel_ext_account_id__c = 'DIG000075',
            FirstName = 'customer5',
            LastName = 'customer5',
            PersonHomePhone = '00002833',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00445533'
        );
        insert customer5;
        cel_Campaign_Member_Status__c cms5 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp2.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000075',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customer5.Id
        );
        insert cms5;
        Task eventTask2 = [SELECT id, cel_CAM_ID__c, cel_Customer_task_type__c, AccountId FROM TASK WHERE cel_CAM_ID__c = :cms5.Id];
        System.assertEquals(
            'EVT',
            eventTask2.cel_Customer_task_type__c,
            'Event Task must be created when adding new member to an active event campaign!!'
        );
        Account customer6 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customer6@test.com',
            cel_PersonEmail__c = 'customer6@test.com',
            cel_ext_account_id__c = 'DIG000085',
            FirstName = 'customer6',
            LastName = 'customer6',
            PersonHomePhone = '00002803',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00447533'
        );
        insert customer6;
        cel_Campaign_Member_Status__c cms6 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp3.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000085',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customer6.Id
        );
        insert cms6;
        List<Task> eventTask3 = [SELECT id, cel_CAM_ID__c, cel_Customer_task_type__c, AccountId FROM TASK WHERE cel_CAM_ID__c = :cms6.Id];
        System.assertEquals(0, eventTask3.size(), 'Event Task must be not created when adding new member to campaign!!');

        Account customercheck1 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_email_2__c = 'customercheck1@test.com',
            cel_PersonEmail__c = 'customercheck1@test.com',
            cel_ext_account_id__c = 'DIG004444',
            FirstName = 'customercheck1',
            LastName = 'customercheck1',
            PersonHomePhone = '1478535',
            cel_nationality__c = 'FRA',
            cel_passeport_number__c = '00558899'
        );
        insert customercheck1;
        cel_Campaign_Member_Status__c cms7 = new cel_Campaign_Member_Status__c(
            cel_Campaign__c = camp4.id,
            cel_show_up__c = false,
            cel_ext_account_id__c = 'DIG000085',
            CurrencyIsoCode = 'USD',
            cel_Member_Name__c = customercheck1.Id
        );
        insert cms7;
        List<Task> eventTask4 = [SELECT id, cel_CAM_ID__c, cel_Customer_task_type__c, AccountId FROM TASK WHERE cel_CAM_ID__c = :cms7.Id];
        System.assertEquals(1, eventTask4.size(), 'Event Task must be created when adding new member to campaign with status check-in !!');

        Test.stopTest();
    }
}