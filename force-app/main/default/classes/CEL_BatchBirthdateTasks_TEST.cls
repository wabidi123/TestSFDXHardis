@isTest
public class CEL_BatchBirthdateTasks_TEST {
    public static ID cscProfileID = [SELECT Id FROM profile WHERE Name = 'CSC' LIMIT 1]?.Id;
    public static ID RetailProfileID = [SELECT Id FROM profile WHERE Name = 'Stock Manager' LIMIT 1]?.Id;
    public static Map<String, cel_email_task__mdt> taskMetadataMap = CEL_CustomMetadataMgr.getMapMetadatas();
    @testSetup
    static void setup() {
        User userRetail = new User(
            alias = 'testkor',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test02',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST',
            localesidkey = 'fr_FR_EURO',
            profileid = RetailProfileID,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP'
        );
        insert userRetail;
        User userCSC = new User(
            alias = 'testkor',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test03',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            cel_Retail_User_Spoken_Language__c = 'KOR',
            cel_CEGID_Retail_User_Code__c = 'TEST1',
            localesidkey = 'fr_FR_EURO',
            profileid = cscProfileID,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test1',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            CurrencyIsoCode = 'MOP'
        );
        insert userCSC;
        System.runAs(userRetail) {
        Date targetDate = Date.today().addDays(Integer.valueOf(taskMetadataMap.get('birthday_vip_meta').cel_start_date__c));
        Account accountStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Best Client Birthday',
            name = 'storetest'
        );
        insert accountStore;
        List<Account> masters = new List<Account>{
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456789',
                FirstName = 'TestMaster1',
                LastName = 'TestName1',
                cel_birthdate_day__c = targetDate.day(),
                cel_birthdate_month__c = targetDate.month(),
                cel_segmentation__c = 'FASHR',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456783',
                FirstName = 'Test Master VIC CN',
                LastName = 'Test Name VIC CN',
                cel_birthdate_day__c = targetDate.day(),
                cel_birthdate_month__c = targetDate.month(),
                cel_segmentation__c = 'COREREP',
                cel_customer_local_type__c = 'True',
                cel_optin_sms__c = true,
                cel_total_sales_12_months__c = 2500,
                cel_FLEN_Active__c = false,
                cel_privacy_policy_consent__c = 'Y'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234567831',
                FirstName = 'Test Master VIC2 CN',
                LastName = 'Test Name VIC2 CN',
                cel_birthdate_day__c = targetDate.day(),
                cel_birthdate_month__c = targetDate.month(),
                cel_segmentation__c = 'PREREP',
                cel_total_sales_12_months__c = 4000,
                cel_customer_local_type__c = 'True',
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false,
                cel_privacy_policy_consent__c = 'N',
                cel_cross_border_data_transfer_consent__c = 'Y'
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '1234567',
                FirstName = 'TestMaster2',
                LastName = 'TestName2',
                cel_birthdate_day__c = targetDate.day(),
                cel_birthdate_month__c = targetDate.month(),
                cel_segmentation__c = 'FASHR',
                cel_total_sales_12_months__c = 4500,
                cel_local_customer__c = false,
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false,
               OwnerId= userRetail.id
            ),
            new Account(
                RecordTypeId = CEL_Constants.peronAccountRtID,
                cel_ext_account_id__c = '123456',
                FirstName = 'TestMaster3',
                LastName = 'TestName3',
                cel_birthdate_day__c = targetDate.day(),
                cel_birthdate_month__c = targetDate.month(),
                cel_segmentation__c = 'PREREP',
                cel_local_customer__c = false,
                cel_optin_sms__c = true,
                cel_FLEN_Active__c = false
            )
        };

        for (Account acc : masters) {
            acc.cel_main_store__c = accountStore.Id;
        }
        insert masters;
        cel_task_template__c TemplateKOR= new cel_task_template__c(cel_external_id__c='TCB_KOR_RETAIL',cel_task_template__c='description template en KOR');
        insert TemplateKOR;
    }
    System.runAs(userCSC) {
        Date targetDate = Date.today().addDays(Integer.valueOf(taskMetadataMap.get('birthday_vip_meta').cel_start_date__c));
        Account accountStore = new Account(
            RecordTypeId = CEL_Constants.storeRtID,
            cel_Is_Seamless_Active__c = true,
            cel_Seamless_Task_Typology__c = 'Best Client Birthday',
            name = 'storetest'
        );
        insert accountStore;
        Account accountCSC = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '1234567891',
            FirstName = 'TestMasterA',
            LastName = 'TestNameA',
            cel_birthdate_day__c = targetDate.day(),
            cel_birthdate_month__c = targetDate.month(),
            cel_segmentation__c = 'VIC',
            cel_local_customer__c = false,
            cel_optin_sms__c = true,
            cel_FLEN_Active__c = false,
            cel_main_store__c = accountStore.Id,
            OwnerId= userCSC.id
        );
        insert accountCSC;

        Account accountCSCElite = new Account(
            RecordTypeId = CEL_Constants.peronAccountRtID,
            cel_ext_account_id__c = '123456789187',
            FirstName = 'TestMasterElite',
            LastName = 'TestNameElite',
            cel_birthdate_day__c = targetDate.day(),
            cel_birthdate_month__c = targetDate.month(),
            cel_segmentation__c = 'ELITE',
            cel_local_customer__c = false,
            cel_optin_sms__c = true,
            cel_FLEN_Active__c = false,
            cel_main_store__c = accountStore.Id,
            OwnerId= userCSC.id
        );
        insert accountCSCElite;
        cel_task_template__c TemplateKOR= new cel_task_template__c(cel_external_id__c='TCB_KOR_CSC',cel_task_template__c='description template en KOR');
        insert TemplateKOR;
    }
}
    @isTest
    static void testBatch() {
        Test.startTest();
        List<Account> items = [
            SELECT
                Id,
                Name,
                OwnerId,
                Owner.LanguageLocaleKey,
                Owner.cel_Retail_User_Spoken_Language__c,
                Owner.profileId,
                cel_birthdate_day__c,
                cel_birthdate_month__c,
                cel_Last_Contact_Date__c,
                cel_segmentation__c,
                cel_last_purchase_date__c,
                cel_local_customer__c,
                cel_first_purchase_date__c,
                FirstName,
                cel_main_store__c,
            	cel_total_sales_12_months__c,
                cel_main_store__r.cel_Seamless_Task_Typology__c,
                cel_PIPL_contactability__c
            FROM Account
            WHERE RecordTypeId = :CEL_Constants.peronAccountRtID
        ];
        new CEL_BatchBirthdateTasks(items, taskMetadataMap.get('birthday_vip_meta'));
        List<Task> tasks = [SELECT Id, AccountId,Subject,cel_task_template__r.cel_external_id__c FROM Task WHERE cel_customer_task_type__c='TCB' AND AccountId IN :items];
        System.assertEquals(4, tasks.size());
        Account Acc =[Select id ,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account where cel_ext_account_id__c = '1234567'];
        Task taskKOR=[SELECT Id, AccountId,Subject,description,cel_task_template__r.cel_external_id__c,ownerID FROM Task WHERE AccountId =: Acc.id];
        String subject = Cel_Task_Bundle.taskTypes.get('TCB').get('KOR').get('subject');
        String description = Cel_Task_Bundle.taskTypes.get('TCB').get('KOR').get('description');
        System.assertEquals(taskKOR.Subject,subject,'Both subjects should be equals');
        System.assertEquals(taskKOR.description,description,'Both subjects should be equals');
        System.assertEquals(taskKOR.cel_task_template__r.cel_external_id__c	,'TCB_KOR_RETAIL','Task template should be filled');
        Account Acc2 =[Select id ,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account where cel_ext_account_id__c = '1234567891'];
        Task taskKOR1=[SELECT Id, AccountId,Subject,description,cel_task_template__r.cel_external_id__c FROM Task WHERE AccountId =: Acc2.id];
        System.assertEquals(taskKOR1.cel_task_template__r.cel_external_id__c,'TCB_KOR_CSC','Task template should be filled');
        Account AccElite =[Select id ,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account where cel_ext_account_id__c = '123456789187'];
        Task taskKOR2=[SELECT Id, AccountId,Subject,description,cel_task_template__r.cel_external_id__c FROM Task WHERE AccountId =: AccElite.id];
        System.assertEquals(taskKOR2.cel_task_template__r.cel_external_id__c,'TCB_KOR_CSC','Task template should be filled');

        Test.stopTest();
    }
}