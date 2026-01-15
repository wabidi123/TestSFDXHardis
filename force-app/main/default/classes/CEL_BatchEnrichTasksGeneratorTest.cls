@isTest
private class CEL_BatchEnrichTasksGeneratorTest {
    public static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    public static Date creationDate = Date.today().addDays(-Integer.valueOf(taskMetadataMap.get('enrich_followup_meta').cel_start_date__c));

    @testSetup
    static void setup() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];

        list<account> masters = new list<account>();
        
        Account accountStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_store_type__c = 'Normal',
            cel_Seamless_Task_Typology__c = 'Best Client To Reengage',
            name = 'storetest'
        );

        insert accountStore;

        Contact aContact = new Contact(FirstName = 'Fna1', LastName = 'Lna1');
        insert aContact;

        User u = new User(
            alias = 'test129',
            email = 'test12399@celine.fr',
            cel_UserCube_ID__c = 'test28',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'ENG',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = aContact.id,
            isActive = true,
            cel_user_employee_status__c = 'ATE'
        );
        insert u;
        account acc1 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '123456789',
            FirstName = 'TestEnrich1',
            LastName = 'TestEnrich1',
            cel_segmentation__c = 'PR',
            cel_optin_sms__c = true,
            cel_id_check__c = false,
            cel_FLEN_Active__c = false,
            cel_main_sa__c = aContact.id,
            cel_high_potential_score_enrich__c = 7,
            cel_main_store__c = accountStore.id,
            cel_creation_date__c = creationDate,
            PersonMobilePhone = '124'
        );

        masters.add(acc1);

        account acc2 = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '12345678',
            FirstName = 'TestEnrich2',
            LastName = 'TestEnrich2',
            cel_segmentation__c = 'PR',
            cel_optin_sms__c = true,
            cel_id_check__c = false,
            cel_FLEN_Active__c = false,
            PersonMobilePhone = '124',
            cel_main_sa__c = aContact.id,
            cel_high_potential_score_enrich__c = 8,
            cel_main_store__c = accountStore.id,
            cel_creation_date__c = creationDate
        );

        masters.add(acc2);
        insert masters;
        Test.setCreatedDate(acc1.Id, creationDate);
        Test.setCreatedDate(acc2.Id, creationDate);

        cel_task_template__c Template= new cel_task_template__c(cel_external_id__c='EPR_ENG_RETAIL',cel_task_template__c='description template en ENG');
        insert Template ;

    }

    @isTest
    static void testBatch() {
        Test.startTest();
        database.executeBatch(new CEL_BatchEnrichTasksGenerator());
        Test.stopTest();

        list<task> tasks = [
            SELECT id, Type, cel_do_not_display__c, cel_customer_Task_Type__c, cel_priority__c, cel_duration__c, cel_end_date__c, Subject, OwnerId,
            cel_task_template__r.cel_external_id__c FROM task
        ];

        account acct = [SELECT id, cel_main_sa__c FROM account WHERE firstname = 'TestEnrich1'];
        user usr = [SELECT id FROM user WHERE cel_Main_SA_Contact__c = :acct.cel_main_sa__c];

        System.assertEquals(2, tasks.size(), 'there must be 2 tasks ');
        System.assertEquals(taskMetadataMap.get('enrich_followup_meta').cel_task__c, tasks.get(0).Subject, 'Subject has a wrong value');
        System.assertEquals(6, tasks.get(0).cel_duration__c, 'Task duration must be 6!');
        System.assertEquals(18, tasks.get(0).cel_priority__c, 'Task priority must be 14 !');
        System.assertEquals('EPR', tasks.get(0).cel_customer_task_type__c, 'Task customer type must be EPR!');
        System.assertEquals(usr.id, tasks.get(0).OwnerId, 'Task customer type must be EPR!');
        System.assertEquals(usr.id, tasks.get(0).OwnerId, 'Task customer type must be EPR!');
        System.assertEquals(tasks.get(0).cel_task_template__r.cel_external_id__c,'EPR_ENG_RETAIL' , 'Task customer type must be EPR_ENG_RETAIL!');

    }
}