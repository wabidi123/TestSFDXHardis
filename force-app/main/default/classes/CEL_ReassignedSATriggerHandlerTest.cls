@isTest
public class CEL_ReassignedSATriggerHandlerTest {
    public static Map <String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @TestSetup
    static void CreateTestData() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            List<Contact> contacts = new List<Contact>();
            Contact contactMainSA1 = new Contact(FirstName = 'Main', LastName = 'SA 1');
            contacts.add(contactMainSA1);

            Contact contactMainSA2 = new Contact(FirstName = 'Main', LastName = 'SA 2');
            contacts.add(contactMainSA2);

            Contact contactMainSM3 = new Contact(FirstName = 'Main', LastName = 'SM 3');
            contacts.add(contactMainSM3);
            Contact contactMainSA4 = new Contact(FirstName = 'Main', LastName = 'SA 4');
            contacts.add(contactMainSA4);
            Contact contactMainSA5 = new Contact(FirstName = 'Main', LastName = 'SA 5');
            contacts.add(contactMainSA5);

            insert contacts;

            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            Profile salesAssociate = [SELECT id, name FROM profile WHERE name = 'sales Associate' LIMIT 1];
            ID cscProfileID = [SELECT Id FROM profile WHERE Name = 'CSC' LIMIT 1]?.Id;

            List<User> users = new List<User>();
            User sales1 = new User(
                alias = 'tes',
                email = 'te@celine.fr',
                cel_UserCube_ID__c = 'test15',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'ENG',
                localesidkey = 'fr_FR_EURO',
                profileid = salesAssociate.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = contactMainSA1.id,
                cel_CEGID_Retail_User_Code__c = 'MAIN.SA.1'
            );
            users.add(sales1);

            User sales2 = new User(
                alias = 'test123',
                email = 'test1234@celine.fr',
                cel_UserCube_ID__c = 'test12',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'KOR',
                localesidkey = 'fr_FR_EURO',
                profileid = salesAssociate.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'FR008',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = String.valueOf(contactMainSA2.id).substring(0, 15),
                cel_CEGID_Retail_User_Code__c = 'MAIN.SA.2'
            );
            users.add(sales2);

            User sManager = new User(
                alias = 'test23',
                email = 'test1321@celine.fr',
                cel_UserCube_ID__c = 'test19',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'ENG',
                localesidkey = 'fr_FR_EURO',
                profileid = storeManager.Id,
                country = 'France',
                cel_Entry_Date__c = (date) date.today().addYears(-2),
                cel_Code_CGID_of_store__c = 'FR008',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = contactMainSM3.id,
                cel_CEGID_Retail_User_Code__c = 'MAIN.SM'
            );
            users.add(sManager);
            User userCSC = new User(
                alias = 'userCSC',
                email = 'test1321@celine.fr',
                cel_UserCube_ID__c = 'test20',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'KOR',
                localesidkey = 'fr_FR_EURO',
                profileid = cscProfileID,
                isActive =true,
                country = 'France',
                cel_Entry_Date__c = (date) date.today().addYears(-2),
                cel_Code_CGID_of_store__c = 'FR008',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
               	cel_Main_SA_Contact__c = contactMainSA4.id,
                cel_CEGID_Retail_User_Code__c = 'MAIN.SA.4',
                CurrencyIsoCode = 'MOP'
            );
            users.add(userCSC);
            User sales3 = new User(
                alias = 'tesKyC',
                email = 'tesKyC@celine.fr',
                cel_UserCube_ID__c = 'tesKyC',
                emailencodingkey = 'UTF-8',
                lastname = 'testKyc',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'ENG',
                localesidkey = 'fr_FR_EURO',
                profileid = salesAssociate.Id,
                country = 'France',
                cel_Code_CGID_of_store__c = 'Test',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                cel_Main_SA_Contact__c = contactMainSA5.id,
                cel_CEGID_Retail_User_Code__c = 'MAIN.SA.5'
            );
            users.add(sales3);
            insert users;

            List<Account> accounts = new List<Account>();
            Account store = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                cel_Is_Seamless_Active__c = true,
                cel_Seamless_Task_Typology__c = 'Perfume conversion',
                name = 'Perfume'
            );
            accounts.add(store);

            Account customer1 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'FASHC',
                cel_total_sales_12_months__c = 1200,
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_main_store__c = store.id,
                cel_main_SA__c = contactMainSA1.id,
                cel_customer_main_store__c = 'FR008',
                cel_customer_local_type__c = 'True'
            );
            accounts.add(customer1);

            Account customer2 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '124',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'VIC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_main_store__c = store.id,
                cel_main_SA__c = contactMainSA1.id,
                cel_customer_main_store__c = 'FR008',
                cel_customer_local_type__c = 'True'
            );

            accounts.add(customer2);

            Account customer3 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '125',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'FASHC',
                cel_total_sales_12_months__c = 1200,
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_main_store__c = store.id,
                cel_main_SA__c = contactMainSA1.id,
                cel_customer_main_store__c = 'FR008',
                cel_customer_local_type__c = 'True'
            );
            accounts.add(customer3);
            Account customer4 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '129',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'FASHC',
                cel_total_sales_12_months__c = 200,
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_main_store__c = store.id,
                cel_main_SA__c = contactMainSA1.id,
                cel_customer_main_store__c = 'FR008',
                cel_customer_local_type__c = 'True'
            );
            accounts.add(customer4);
            Account customer5 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '12900',
                FirstName = 'TestCSC',
                LastName = 'TestName',
                cel_segmentation__c = 'FASHC',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_main_store__c = store.id,
                cel_main_SA__c = contactMainSA4.id,
                cel_customer_main_store__c = 'FR008',
                OwnerId = userCSC.id,
                cel_customer_local_type__c = 'True'
            );
            accounts.add(customer5);
                Account customer6 = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '78966544',
                FirstName = 'TestKYC',
                LastName = 'TestNamekyc',
                cel_segmentation__c = 'BAGLR',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_main_store__c = store.id,
                cel_main_SA__c = contactMainSA5.id,
                cel_customer_main_store__c = 'FR008',
                cel_know_your_client__c = true

            );
             accounts.add(customer6);
             insert accounts;
            cel_task_template__c TemplateKOR1= new cel_task_template__c(cel_external_id__c='NCR_KOR_CSC',cel_task_template__c='description teplate en KOR');
        	insert TemplateKOR1;
            list<cel_reassigned_SA__c> listeRM = new List<cel_reassigned_SA__c>();
            cel_reassigned_SA__c rmNotTOP = new cel_reassigned_SA__c();
            rmNotTOP.cel_customer__c = customer1.Id;
            rmNotTOP.cel_main_sa_recommended__c = 'MAIN.SA.2';
            listeRM.add(rmNotTOP);
            cel_reassigned_SA__c rmNYC = new cel_reassigned_SA__c();
            rmNYC.cel_customer__c = customer6.Id;
            rmNYC.cel_main_sa_recommended__c = 'MAIN.SA.5';
            listeRM.add(rmNYC);
            cel_reassigned_SA__c rmTOP = new cel_reassigned_SA__c();
            rmTOP.cel_customer__c = customer2.Id;
            rmTOP.cel_main_sa_recommended__c = 'MAIN.SA.1';
            listeRM.add(rmTOP);

            cel_reassigned_SA__c rmFASHC = new cel_reassigned_SA__c();
            rmFASHC.cel_customer__c = customer3.Id;
            rmFASHC.cel_main_sa_recommended__c = 'MAIN.SA.2';

            cel_reassigned_SA__c rmRepeatCSC = new cel_reassigned_SA__c();
            rmRepeatCSC.cel_customer__c = customer5.Id;
            rmRepeatCSC.cel_main_sa_recommended__c = 'MAIN.SA.4';
            listeRM.add(rmRepeatCSC);
            insert listeRM;
            cel_task_template__c TemplateKOR= new cel_task_template__c(cel_external_id__c='NTCR_KOR_RETAIL',cel_task_template__c='description template en KOR');
            insert TemplateKOR;
        }
    }

    @isTest
    static void testInsertRecommendedMain() {
        Test.startTest();
        // Get all recommended mains
        List<cel_reassigned_SA__c> listeRM = [SELECT id FROM cel_reassigned_SA__c];
        //Get only recommended mains with not top clients
        List<cel_reassigned_SA__c> listeRMTOP = [
            SELECT id, cel_main_sa_final__c, cel_main_sa_recommended__c, cel_reassignation_date__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_segmentation__c IN ('PREREP', 'VIC', 'VVIC','ELITE')
        ];
        //Get only recommended mains with  top clients
        List<cel_reassigned_SA__c> listeRMNotTOP = [
            SELECT id, cel_main_sa_final__c, cel_main_sa_recommended__c, cel_reassignation_date__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_segmentation__c NOT IN ('PREREP', 'VIC', 'VVIC','ELITE')
        ];
           cel_reassigned_SA__c reassRMKYC = [
            SELECT id, cel_customer__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_ext_account_id__c = '78966544'  LIMIT 1
        ];
        List<Task> totalTask = [SELECT id FROM Task];
        List<Task> tcrTask = [SELECT id FROM Task WHERE cel_customer_task_type__c = 'TCR'];
        List<Task> ntcrTask = [SELECT id FROM Task WHERE cel_customer_task_type__c = 'NTCR'];
        List<Task> ncrTask = [SELECT id,AccountId,cel_End_Date__c FROM Task WHERE cel_customer_task_type__c = 'NCR'];
        Account accountCSC = [Select id,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account where cel_ext_account_id__c = '12900'];
        Task taskCSC1 = [SELECT ID,AccountId,cel_customer_task_type__c,cel_task_template__r.cel_external_id__c from task where AccountId =:accountCSC.id];
        System.assertEquals('NCR',taskCSC1.cel_customer_task_type__c,'Task template should be NCR for CSC user');
        System.assertEquals('NCR_KOR_CSC',taskCSC1.cel_task_template__r.cel_external_id__c,'Task template should be filled');  
        Test.stopTest();

        System.assertEquals(4, listeRM.size(), 'We should have 4 cel_reassigned_SA__c created');
        System.assertEquals(3, listeRMNotTOP.size(), 'We should have 3 Not TOP Client cel_reassigned_SA__c created');
        System.assertEquals(1, listeRMTOP.size(), 'We should have 1 TOP Client cel_reassigned_SA__c created');
        System.assertEquals(4, totalTask.size(), 'We should have 4 tasks created');
        System.assertEquals(2, tcrTask.size(), 'We should have 2 TCR Task created');
        System.assertEquals(0, ntcrTask.size(), 'We should have No NTCR Task created');
        System.assertEquals(2, ncrTask.size(), 'We should have 2 NCR Task created');
        System.assertEquals(date.today().addDays(Integer.valueOf(taskMetadataMap.get('ncr_meta').cel_end_date__c)), ncrTask[0].cel_End_Date__c, 'Task end date must be in the next 15 days !');

        cel_reassigned_SA__c notTopRecommendation = listeRMNotTOP.get(0);
        System.assertEquals((date) date.today(), notTopRecommendation.cel_reassignation_date__c, 'Reassignation date Should be today !!!');
        System.assertEquals(
            notTopRecommendation.cel_main_sa_recommended__c,
            notTopRecommendation.cel_main_sa_final__c,
            'cel_main_sa_final__c Should be equal to cel_main_sa_recommended__c'
        );

        cel_reassigned_SA__c topRecommendation = listeRMTOP.get(0);
        System.assertEquals(null, topRecommendation.cel_reassignation_date__c, 'Reassignation date Should be Empty !!!');
        System.assertEquals(null, topRecommendation.cel_main_sa_final__c, 'cel_main_sa_final__c should be Empty !!');
        List<Task> totalTaskKYC = [SELECT id FROM Task where AccountId =: reassRMKYC.cel_customer__c  ];
        System.assertEquals(1, totalTaskKYC.size(), 'We should have 1 tcr Task created For next best client');
 
    }

    @isTest
    static void testUpdateApprovedRecommendedMain() {
        Test.startTest();

        //Get only recommended mains with  top clients
        cel_reassigned_SA__c rmTopClient = [
            SELECT id, cel_main_sa_recommended__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_segmentation__c IN ('PREREP', 'VIC', 'VVIC','ELITE')
            LIMIT 1
        ];
        //Get another SA (Contact) to update cel_main_sa_final__c
        rmTopClient.cel_main_sa_final__c = rmTopClient.cel_main_sa_recommended__c;
        update rmTopClient;
        //Get the updated Accoun
        Account a = [SELECT id, cel_main_SA__c FROM Account WHERE cel_segmentation__c IN ('PREREP', 'VIC', 'VVIC') LIMIT 1];
        User user = [SELECT cel_CEGID_Retail_User_Code__c FROM User WHERE cel_Main_SA_Contact__c = :a.cel_main_SA__c];
        Test.stopTest();

        System.assertEquals(
            user.cel_CEGID_Retail_User_Code__c,
            rmTopClient.cel_main_sa_final__c,
            'The Account was not updated with the recommended Main SA!!!'
        );
    }

    @isTest
    static void testUpdateNotApprovedRecommendedMain() {
        Test.startTest();
        //Get only recommended main with  top client
        cel_reassigned_SA__c rmTopClient = [
            SELECT id, cel_main_sa_final__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_segmentation__c IN ('PREREP', 'VIC', 'VVIC','ELITE')
            LIMIT 1
        ];
        rmTopClient.cel_main_sa_final__c = 'MAIN.SA.2';

        update rmTopClient;
        Test.stopTest();
        rmTopClient = [
            SELECT id, cel_main_sa_recommended__c, cel_main_sa_final__c, cel_main_sa_not_approved__c, cel_reassignation_date__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_segmentation__c IN ('PREREP', 'VIC', 'VVIC','ELITE')
            LIMIT 1
        ];
        Account aAccount = [SELECT Id, cel_segmentation__c, cel_main_SA__c FROM Account WHERE cel_segmentation__c = 'VIC' LIMIT 1];
        Task tTask = [
            SELECT id, cel_customer_task_type__c, whoid
            FROM Task
            WHERE cel_customer_task_type__c = 'NTCR'
            ORDER BY createdDate DESC
            LIMIT 1
        ];
        System.assertNotEquals(
            rmTopClient.cel_main_sa_recommended__c,
            rmTopClient.cel_main_sa_final__c,
            'cel_main_sa_final__c Should be different from cel_main_sa_recommended__c'
        );
        System.assertEquals(true, rmTopClient.cel_main_sa_not_approved__c, 'cel_main_sa_not_approved__c Should be True !!!');
        System.assertEquals((date) date.today(), rmTopClient.cel_reassignation_date__c, 'Reassignation date Should be today !!!');
    }

    @isTest
    static void testOwnerNull() {

        Account store = [SELECT Id, name FROM Account WHERE cel_Seamless_Task_Typology__c = 'Perfume conversion' AND
                name = 'Perfume' LIMIT 1];
        Contact contactMainSA1 = [SELECT Id, name from Contact where FirstName = 'Main' and LastName = 'SA 1' LIMIT 1];

         Account customerNullOwner = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '126',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'PREREP',
                cel_customer_local_type__c = 'True',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                cel_main_store__c = store.id,
                cel_main_SA__c = contactMainSA1.id
            );
            insert customerNullOwner;

            cel_reassigned_SA__c rmTOPOwnerNull = new cel_reassigned_SA__c();
            rmTOPOwnerNull.cel_customer__c = customerNullOwner.Id;
            rmTOPOwnerNull.cel_main_sa_recommended__c = 'MAIN.SA.2';
        insert rmTOPOwnerNull;
         Test.startTest();
        // Get all recommended mains
        List<cel_reassigned_SA__c> listeRM = [SELECT id FROM cel_reassigned_SA__c];
		cel_reassigned_SA__c RSA = [SELECT Id, cel_main_sa_recommended__c, cel_main_sa_final__c, cel_reassignation_date__c  from cel_reassigned_SA__c Order by CreatedDate desc LIMIT 1];
        List<Task> listeRMTasks = [SELECT id, description, Subject FROM Task];
		List<cel_reassigned_SA__c> listeRMTOP = [
            SELECT id, cel_main_sa_final__c, cel_main_sa_recommended__c, cel_reassignation_date__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_segmentation__c IN ('PREREP', 'VIC', 'VVIC','ELITE')
        ];
        //Get only recommended mains with  top clients
        List<cel_reassigned_SA__c> listeRMNotTOP = [
            SELECT id, cel_main_sa_final__c, cel_main_sa_recommended__c, cel_reassignation_date__c
            FROM cel_reassigned_SA__c
            WHERE cel_customer__r.cel_segmentation__c NOT IN ('PREREP', 'VIC', 'VVIC','ELITE')
        ];
        Task lastTask = [SELECT id, cel_customer_task_type__c,Subject, Description,cel_task_template__r.cel_external_id__c FROM Task where cel_customer_task_type__c ='NTCR'  Order by CreatedDate desc LIMIT 1];
        Account anAccount = [Select id,cel_main_SA__c FROM Account Order by CreatedDate LIMIT 1];
        System.assertEquals(5, listeRM.size(),'List size Reassigned SA size should become 5 !!!');

        //Check if a new task NTCR is created
        System.assertEquals(2, listeRMTOP.size(),'List size Reassigned SA size for top client should become 2 !!!');

        //Check if an NCR task is created
        System.assertEquals(3, listeRMNotTOP.size(),'List size Reassigned SA size for not top client should Stay 3 !!!');

		System.assertEquals(5, listeRMTasks.size(),'List Task size should become 5 !!!');

        //Check type of task created when Owner null
		System.assertEquals('NTCR', lastTask.cel_customer_task_type__c,'the task type should be NTCR !!!');
        cel_email_task__mdt NtcrMetadata = [
            SELECT cel_task_KOR__c, cel_description_KOR__c
            FROM cel_email_task__mdt
            WHERE DeveloperName = 'cel_new_top_client_reassigned'
            LIMIT 1
        ];
        System.assertEquals(lastTask.Subject,NtcrMetadata.cel_task_KOR__c,'Both subjects should be equals ');
        System.assertEquals(lastTask.Description,NtcrMetadata.cel_description_KOR__c,'Both descriptions should be equals');
        System.assertEquals(lastTask.cel_task_template__r.cel_external_id__c,'NTCR_KOR_RETAIL','Task template should be filled'); 
        cel_email_task__mdt NcrMetadata = [
            SELECT cel_task_KOR__c, cel_description_KOR__c
            FROM cel_email_task__mdt
            WHERE DeveloperName = 'cel_new_client_reassigned'
            LIMIT 1
        ];
        Task koreanTask = [SELECT id, Subject, Description FROM Task where cel_customer_task_type__c ='NCR' Limit 1 ];
        System.assertEquals(koreanTask.Subject,NcrMetadata.cel_task_KOR__c,'Both subjects should be equals ');
        System.assertEquals(koreanTask.Description,NcrMetadata.cel_description_KOR__c,'Both descriptions should be equals'); 

        //Check if the account is updated
		System.assertNOTEquals('MAIN.SA.1', anAccount.cel_main_SA__c,'Account Main SA should be updated !!!');

         Test.stopTest();
    }
    @isTest
    static void testCloseRecommendationForNCR() {
         Account customer = new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '12677',
                FirstName = 'TestMaster',
                LastName = 'TestName',
                cel_segmentation__c = 'FASHC',
                cel_customer_local_type__c = 'True',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false
            );
            insert customer;
            cel_reassigned_SA__c rmtoTest = new cel_reassigned_SA__c();
            rmtoTest.cel_customer__c = customer.Id;
            rmtoTest.cel_main_sa_recommended__c = 'MAIN.SA.2';
        	insert rmtoTest;
        	Test.startTest();
        	cel_reassigned_SA__c rm = [SELECT id, cel_main_sa_recommended__c, cel_reassignation_date__c, cel_main_sa_final__c, cel_customer__r.cel_segmentation__c FROM cel_reassigned_SA__c WHERE cel_customer__r.cel_ext_account_id__c = '12677' ];
			System.assertEquals(rm.cel_main_sa_recommended__c, rm.cel_main_sa_final__c ,'Recommendation must be closed !!');
			Test.stopTest();

    }
}