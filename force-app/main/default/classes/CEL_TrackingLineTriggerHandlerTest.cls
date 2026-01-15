@isTest
public class CEL_TrackingLineTriggerHandlerTest {
    public final static String STORE_CODE = 'US007';
    public final static String STORE_CODE_PREORDER = 'FRW01';
    public final static String STORE_CODE_PREORDER2 = 'FR002';
    public final static String PRODUCT_SKU = 'M01363360.XXXX';
    public final static String PRODUCT_PREORDER_SKU = 'P01363360.XXXX';

    @TestSetup
    static void CreateTestData() {
        List<cel_tracking_line__c> trackingLines = new List<cel_tracking_line__c>();
        List<Account> accounts = new List<Account>();
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN, 'JPN');
        System.runAs(owner) {
            ID cscProfileID = [SELECT Id FROM profile WHERE Name = 'CSC' LIMIT 1]?.Id;
            User userCSC = new User(
                alias = 'userCSC',
                email = 'test1321@celine.fr',
                cel_UserCube_ID__c = 'test20',
                emailencodingkey = 'UTF-8',
                lastname = 'Testing',
                languagelocalekey = 'fr',
                cel_Retail_User_Spoken_Language__c = 'JPN',
                localesidkey = 'fr_FR_EURO',
                profileid = cscProfileID,
                isActive =true,
                country = 'France',
                cel_Entry_Date__c = (date) date.today().addYears(-2),
                cel_Code_CGID_of_store__c = 'FR008',
                timezonesidkey = 'Europe/Paris',
                username = Cel_DataFactoryForTests.getTestUniqueUserName(),
                CurrencyIsoCode = 'MOP'
            );
            insert userCSC;
			PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'CSC' LIMIT 1];
        	PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = userCSC.Id, PermissionSetId = byPassPset.Id);
			insert permissionSetAssignment;
            Account account = new Account(
                FirstName = 'Customer BIS 1',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_bis_1@celine.fr.invalid',
                cel_origine__c = 'GNO'
            );
            accounts.add(account);

            Account account2 = new Account(
                FirstName = 'Customer BIS 2',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today().addDays(2),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_bis_2@celine.fr.invalid'
            );
            accounts.add(account2);

            Account account3 = new Account(
                FirstName = 'Customer BIS 3',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test',
                cel_lastname_2__c = 'LN test',
                cel_addr_1_line_1__c = 'addr1l1',
                cel_addr_1_line_2__c = 'addr2l2',
                cel_addr_1_zipcode__c = 'zip3l3',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_bis_3@celine.fr.invalid',
                cel_origine__c = 'GNO'
            );
            accounts.add(account3);
            Account account4 = new Account(
                FirstName = 'CustomerCSC BIS',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test1',
                cel_segmentation__c='PR',
                cel_lastname_2__c = 'LN test1',
                cel_addr_1_line_1__c = 'addr1l14',
                cel_addr_1_line_2__c = 'addr2l24',
                cel_addr_1_zipcode__c = 'zip3l34',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_bis_4@celine.fr.invalid',
                cel_origine__c = 'GNO',
                ownerId = userCSC.id
            );
            accounts.add(account4);
            Account account5 = new Account(
                FirstName = 'CustomerCSC BIS PREORDER',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test1',
                cel_segmentation__c = 'PR',
                cel_lastname_2__c = 'LN test1',
                cel_addr_1_line_1__c = 'addr1l14',
                cel_addr_1_line_2__c = 'addr2l24',
                cel_addr_1_zipcode__c = 'zip3l34',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_bis_4@celine.fr.invalid',
                cel_origine__c = 'GNO',
                ownerId = userCSC.id
            );
            accounts.add(account5);
                Account account6 = new Account(
                FirstName = 'CustomerCSC2 BIS PREORDER test',
                LastName = 'Account2',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_No_transactions_18Months__c = 10,
                cel_total_sales_18_months__c = 1000000,
                cel_firstname_2__c = 'FN test1',
                cel_segmentation__c = 'PR',
                cel_lastname_2__c = 'LN test1',
                cel_addr_1_line_1__c = 'addr1l14',
                cel_addr_1_line_2__c = 'addr2l24',
                cel_addr_1_zipcode__c = 'zip3l34',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_bis_5@celine.fr.invalid',
                cel_origine__c = 'GNO',
                ownerId = userCSC.id
            );
            accounts.add(account6);
            Account store1 = new Account(NAME = 'Store BIS 1', RecordTypeID = CEL_Constants.storeRtID, cel_store_code_Y2__c = STORE_CODE);
            accounts.add(store1);
            Account store2 = new Account(
                NAME = 'Store BIS 2',
                cel_hierarchy_region__c = 'Americas',
                RecordTypeID = CEL_Constants.storeRtID,
                cel_store_code_Y2__c = STORE_CODE_PREORDER
            );
            accounts.add(store2);
            Account store3 = new Account(
                NAME = 'Store BIS 3',
                cel_hierarchy_region__c = 'France',
                RecordTypeID = CEL_Constants.storeRtID,
                cel_store_code_Y2__c = STORE_CODE_PREORDER2
            );
            accounts.add(store3);
            insert accounts;
            cel_task_template__c TemplateJPN= new cel_task_template__c(cel_external_id__c='BIS_JPN_RETAIL',cel_task_template__c='description template en JPN');
        	insert TemplateJPN;
            cel_task_template__c TemplateJPN2= new cel_task_template__c(cel_external_id__c='BIS_JPN_CSC',cel_task_template__c='description template en JPN');
        	insert TemplateJPN2;
            cel_Transaction__c t = new cel_Transaction__c(
                cel_AccountId__c = account.id,
                cel_transaction_real_date__c = datetime.now().addhours(24),
                cel_store__c = store1.id
            );
            insert t;
            cel_Transaction__c t1 = new cel_Transaction__c(
                cel_AccountId__c = account4.id,
                cel_transaction_real_date__c = datetime.now().addhours(24),
                cel_store__c = store1.id
            );
            insert t1;

            Product2 p2 = new Product2(Name = 'Product 02', cel_product_category__c = 'SHOES', cel_id_sku__c = PRODUCT_SKU);
            insert p2;
            Product2 product = new Product2(Name = 'Product 01', cel_product_category__c = 'SHOES', cel_id_sku__c = 'M01363360.ZZZZ');
            insert product;
            Product2 productPreorder = new Product2(Name = 'Product 03', cel_product_category__c = 'SHOES', cel_id_sku__c = PRODUCT_PREORDER_SKU);
            insert productPreorder;
            Product2 productPreOrderCompletd = new Product2(Name = 'Product 04', cel_product_category__c = 'SHOES', cel_id_sku__c = 'M01363360.CCCC');
            insert productPreOrderCompletd;

            cel_tracking_line__c tr1 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE,
                cel_sku__c = PRODUCT_SKU,
                cel_customer__c = account.Id
            );
            trackingLines.add(tr1);

            cel_tracking_line__c tr2 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE,
                cel_sku__c = PRODUCT_SKU,
                cel_customer__c = account2.Id
            );
            trackingLines.add(tr2);
            cel_tracking_line__c tr3 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE,
                cel_sku__c = 'M01363360.ZZZZ',
                cel_customer__c = account4.Id
            );
            trackingLines.add(tr3);
            Schema.location loc = new Schema.Location(
                Name = 'PARIS VICTOR HUGO X',
                LocationType = 'RETAIL',
                ExternalReference = 'TEST2',
                cel_store_status__c = 'OPEN',
                cel_store_external_reference__c = 'TEST2'
            );
            insert loc;
            cel_pre_order_campaign__c campaign = new cel_pre_order_campaign__c(
                cel_product__c = productPreorder.Id,
                cel_region__c = 'Americas',
                cel_external_reference_anaplan__c = 'test',
                cel_status__c = 'CREATED',
                cel_collection__c = 'test',
                cel_sales_channel__c = 'ECOMMERCE',
                cel_stock_zone__c = 'EUECO',
                cel_default_stock_location__c = loc.Id,
                cel_start_date__c = Date.today(),
                cel_end_date__c = Date.today(),
                cel_delivery_date__c = Date.today(),
                cel_pre_order_quantity__c = 15,
                cel_quantity_consumption__c = 1,
                cel_algo_quota_id__c = 234,
                cel_algo_initialization_status__c = 'EXPORTED'
            );
            insert campaign;
            cel_pre_order_campaign__c campaignCompleted = new cel_pre_order_campaign__c(
                cel_product__c = productPreOrderCompletd.Id,
                cel_region__c = 'France',
                cel_external_reference_anaplan__c = 'test2',
                cel_status__c = 'ClOSED',
                cel_collection__c = 'test',
                cel_sales_channel__c = 'ECOMMERCE',
                cel_stock_zone__c = 'EUECO2',
                cel_default_stock_location__c = loc.Id,
                cel_start_date__c = Date.today(),
                cel_end_date__c = Date.today(),
                cel_delivery_date__c = Date.today(),
                cel_pre_order_quantity__c = 50,
                cel_quantity_consumption__c = 10,
                cel_algo_quota_id__c = 234,
                cel_algo_initialization_status__c = 'COMPLETED'
            );
            insert campaignCompleted;
            cel_tracking_line__c tr4 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE_PREORDER,
                cel_sku__c = PRODUCT_PREORDER_SKU,
                cel_customer__c = account5.Id,
                cel_channel__c = 'SPO'
            );
            trackingLines.add(tr4);
            cel_tracking_line__c tr5 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE,
                cel_sku__c = 'P01363361.XXXX',
                cel_customer__c = account5.Id,
                cel_channel__c = 'SPO'
            );
            trackingLines.add(tr5);
            cel_tracking_line__c tr6 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE_PREORDER2,
                cel_sku__c = 'M01363360.CCCC',
                cel_customer__c = account6.Id,
                cel_channel__c = 'SPO'
            );
            trackingLines.add(tr6);
            insert trackingLines;
        }
    }

    @isTest
    static void testInsertTrackingLine() {
        Test.startTest();
        cel_task_tracking_line__c taskTracking = [SELECT id, cel_sku__c, cel_store_code__c, Owner.Email FROM cel_task_tracking_line__c LIMIT 1];
        Test.stopTest();
        List<cel_wishlist__c> wishlists = [SELECT Id FROM cel_wishlist__c];
        List<cel_wishlist_line__c> wishlistLines = [SELECT Id FROM cel_wishlist_line__c];
        Account anAccount = [Select id,OwnerId,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account WHERE FirstName = 'CustomerCSC BIS PREORDER'];
        cel_wishlist__c wishlistSpo = [select recordTypeId from cel_wishlist__c where cel_customer__c =: anAccount.id LIMIT 1] ;

        System.assertNotEquals(null, taskTracking, 'Task Tracking line should not be null');
        System.assertEquals(Cel_DataFactoryForTests.EMAIL_TEST, taskTracking.Owner.Email, 'Email Not matching!!');
        System.assertEquals(PRODUCT_SKU, taskTracking.cel_sku__c, 'SKU Not matching!!');
        System.assertEquals(STORE_CODE, taskTracking.cel_store_code__c, 'Store Code Not matching!!');
        System.assertEquals(6, wishlists.size(), 'wishlists size should be equal to 6');
        System.assertEquals(6, wishlistLines.size(), 'wishlistLines size should be equal to 6');
        System.assertEquals(wishlistSpo.recordTypeId,CEL_Constants.WishlistPreOrderRecordTypeID,'WishList must be Pre Order');  

    }

    @isTest
    static void testBatchMerge() {
        Account acc = [
            SELECT id, FirstName, PersonContactId, cel_last_interaction_date__c, LastName, cel_is_active__pc
            FROM Account
            WHERE cel_PersonEmail__c = 'cutomer_bis_1@celine.fr.invalid'
            LIMIT 1
        ];
        Account acc2 = [
            SELECT id, FirstName, PersonContactId, cel_last_interaction_date__c, LastName
            FROM Account
            WHERE cel_PersonEmail__c = 'cutomer_bis_2@celine.fr.invalid'
            LIMIT 1
        ];
        Account acc3 = [
            SELECT id, FirstName, PersonContactId, cel_last_interaction_date__c, LastName
            FROM Account
            WHERE cel_PersonEmail__c = 'cutomer_bis_3@celine.fr.invalid'
            LIMIT 1
        ];
        cel_tracking_line__c tr = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_channel__c = 'ECO',
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = acc.Id,
            cel_email__c = 'cutomer_bis_2@celine.fr.invalid'
        );
        insert tr;
        cel_tracking_line__c tr1 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_channel__c = 'ECO',
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = acc3.Id,
            cel_email__c = 'testBIS@celine.fr.invalid'
        );
        insert tr1;
        et4ae5__Automated_Send__c triggerSend = new et4ae5__Automated_Send__c();
        insert triggerSend;
        et4ae5__IndividualEmailResult__c sfmc_imr = new et4ae5__IndividualEmailResult__c(
            et4ae5__Contact__c = acc.PersonContactId,
            et4ae5__DateOpened__c = datetime.now().addhours(-24),
            et4ae5__TriggeredSendDefinition__c = triggerSend.id
        );
        insert sfmc_imr;
        Account account4 = new Account(
            FirstName = 'Customer BIS 4',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'cutomer_bis_2@celine.fr.invalid'
        );
        insert account4;
        Account acc4 = [
            SELECT id, FirstName, PersonContactId, cel_last_interaction_date__c, LastName, cel_is_active__pc
            FROM Account
            WHERE FirstName = 'Customer BIS 4'
            LIMIT 1
        ];
        System.assertEquals(acc.cel_is_active__pc, true, 'is active must be true');
        Test.startTest();
        CEL_BatchMerge_TrackingLine batch = new CEL_BatchMerge_TrackingLine();
        database.executeBatch(batch);
        Test.stopTest();
        cel_tracking_line__c transactionAfter = [SELECT id, cel_customer__c FROM cel_tracking_line__c WHERE cel_channel__c = 'ECO' LIMIT 1];
        cel_tracking_line__c transactionAfter2 = [
            SELECT id, cel_customer__c
            FROM cel_tracking_line__c
            WHERE cel_email__c = 'testBIS@celine.fr.invalid'
            LIMIT 1
        ];
        et4ae5__IndividualEmailResult__c indivEmail = [SELECT id, et4ae5__Contact__c FROM et4ae5__IndividualEmailResult__c LIMIT 1];
        System.assertEquals(transactionAfter.cel_customer__c, acc2.Id, 'Id must be the same!!');
        System.assertEquals(transactionAfter2.cel_customer__c, acc3.Id, 'Id must be the same!!');
        Account accAfter = [
            SELECT id, FirstName, LastName, cel_is_active__pc, cel_desactivation_date__c, cel_master_account_id__c
            FROM Account
            WHERE cel_PersonEmail__c = 'cutomer_bis_1@celine.fr.invalid'
            LIMIT 1
        ];
        Account accAfter2 = [
            SELECT id, FirstName, LastName, cel_is_active__pc, cel_desactivation_date__c, cel_master_account_id__c
            FROM Account
            WHERE cel_PersonEmail__c = 'cutomer_bis_3@celine.fr.invalid'
            LIMIT 1
        ];
        System.assertEquals(accAfter.cel_is_active__pc, false, 'is active must be false');
        System.assertEquals(accAfter2.cel_is_active__pc, true, 'is active must be true');
        System.assertEquals(accAfter.cel_desactivation_date__c, Date.today(), 'Date must be today');
        System.assertEquals(accAfter.cel_master_account_id__c, acc2.Id, 'Id must be the same!!');
        System.assertNotEquals(accAfter.cel_master_account_id__c, acc4.Id, 'Id must be the same!!');
        System.assertEquals(indivEmail.et4ae5__Contact__c, acc2.PersonContactId, 'Id must be the same!!');
    }
    @isTest
    static void testUpdateTrackingLineBackInStock() {
        Test.startTest();
        cel_tracking_line__c trackingLine = [SELECT id FROM cel_tracking_line__c LIMIT 1];
        trackingLine.cel_quantity__c = 1;
        update trackingLine;
        Account anAccount = [Select id,OwnerId,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account WHERE FirstName = 'CustomerCSC BIS'];
		cel_tracking_line__c trackingLineCSC = [SELECT id FROM cel_tracking_line__c WHERE cel_customer__c = :anAccount.Id];
        trackingLineCSC.cel_quantity__c = 1;
        trackingLineCSC.OwnerId = anAccount.OwnerId;
        update trackingLineCSC;
        List<Task> tasks = [
            SELECT id, Status, cel_Activity_Status__c, cel_customer_Task_Type__c, cel_product_sku__c, subject,description,cel_task_template__r.cel_external_id__c
            FROM Task
            WHERE RecordTypeId = :CEL_Constants.TaskClientelingID AND cel_customer_Task_Type__c = 'BIS'
        ];
        Test.stopTest();
        Map<id, user> mapUsers = CEL_UserMgr.getMapUsers();
        cel_content_omni_task__mdt taskBIS = [
            SELECT cel_subject_EN__c, cel_subject_JP__c
            FROM cel_content_omni_task__mdt
            WHERE DeveloperName = 'Task_BIS_Translation'
            LIMIT 1
        ];
        System.assertEquals(2, tasks.size(), 'Task should not be null');
        Task task = tasks.get(0);
        Task taskCSC = tasks.get(1);
        System.assertEquals('OPEN', task.Status, 'Task Status Not matching!!');
        System.assertEquals(taskBIS.cel_subject_JP__c, task.subject, 'Task Subject Not matching!!');
        System.assertEquals(PRODUCT_SKU, task.cel_product_sku__c, 'SKU Not matching!!');
        System.assertEquals('TODO', task.cel_Activity_Status__c, 'cel_Activity_Status__c Not matching!!');
        System.assertEquals('BIS', task.cel_customer_Task_Type__c, 'cel_customer_Task_Type__c Not matching!!');
        String subject = Cel_Task_Bundle.taskTypes.get('BIS').get('JPN').get('subject');
        String description = Cel_Task_Bundle.taskTypes.get('BIS').get('JPN').get('description');
        System.assertEquals(task.Subject,subject,'Both subjects should be equals');
        System.assertEquals(task.description,description,'Both descriptions should be equals');
        System.assertEquals('BIS_JPN_RETAIL',task.cel_task_template__r.cel_external_id__c,'Templete must be filled');
        System.assertEquals('BIS_JPN_CSC',taskCSC.cel_task_template__r.cel_external_id__c,'Templete must be filled');
    }

    @isTest
    static void testUpdateTrackingLineOutOfStock() {
        List<cel_tracking_line__c> trackingLines = [SELECT id FROM cel_tracking_line__c];
        Test.startTest();

        for (cel_tracking_line__c trackingLine : trackingLines) {
            trackingLine.cel_quantity__c = 1;
        }

        update trackingLines;

        for (cel_tracking_line__c trackingLine : trackingLines) {
            trackingLine.cel_quantity__c = 0;
        }
        update trackingLines;

        Test.stopTest();

        List<Task> tasks = [
            SELECT id, Status, cel_Activity_Status__c, cel_customer_Task_Type__c, cel_product_sku__c
            FROM Task
            WHERE RecordTypeId = :CEL_Constants.TaskClientelingID AND cel_customer_Task_Type__c = 'BIS'
        ];

        System.assertEquals(2, tasks.size(), 'Task should not be null');
        Task task = tasks.get(0);
        System.assertEquals('CLOSED', task.Status, 'Task Status Not matching!!');
        System.assertEquals(PRODUCT_SKU, task.cel_product_sku__c, 'SKU Not matching!!');
        System.assertEquals('DONE', task.cel_Activity_Status__c, 'cel_Activity_Status__c Not matching!!');
        System.assertEquals('BIS', task.cel_customer_Task_Type__c, 'cel_customer_Task_Type__c Not matching!!');
    }

    @isTest
    static void testUpdateTrackingLineAutoCancel() {
        Test.startTest();
        cel_tracking_line__c trackingLine = [SELECT id FROM cel_tracking_line__c LIMIT 1];
        trackingLine.cel_tracking_status__c = 'AUT';
        update trackingLine;

        List<Task> tasks = [
            SELECT id, Status, cel_Activity_Status__c, cel_customer_Task_Type__c, cel_product_sku__c
            FROM Task
            WHERE RecordTypeId = :CEL_Constants.TaskClientelingID AND cel_customer_Task_Type__c = 'BIS'
        ];

        Test.stopTest();

        System.assertEquals(0, tasks.size(), 'Task should be null');
    }
    @isTest
    static void testUpdatetTrackingLineTurnover() {
        cel_Transaction__c trans = [SELECT id, cel_AccountId__c FROM cel_Transaction__c LIMIT 1];
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        Product2 p2 = [SELECT id FROM Product2 LIMIT 1];
        Account ac1 = [SELECT id FROM Account WHERE cel_PersonEmail__c = 'cutomer_bis_1@celine.fr.invalid'];
        Account ac2 = [SELECT id FROM Account WHERE cel_PersonEmail__c = 'cutomer_bis_2@celine.fr.invalid'];
        Test.startTest();
        Contact c = new Contact(LastName = 'Test');
        insert c;
        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
            emailencodingkey = 'UTF-8',
            lastname = 'Testing',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR_EURO',
            profileid = storeManager.Id,
            country = 'France',
            cel_Code_CGID_of_store__c = 'Test',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = c.id
        );
        insert u;
        Event e = new Event(subject = 'Test', StartDateTime = datetime.now(), EndDateTime = datetime.now(), whatid = ac1.id, ownerid = u.id);
        insert e;
        Campaign cmp = new Campaign(Name = 'TestCampaign', StartDate = Date.today(), EndDate = Date.today().adddays(6));
        insert cmp;
        cel_Campaign_Member_Status__c cms = new cel_Campaign_Member_Status__c(
            cel_Contacted__c = true,
            cel_show_up__c = true,
            cel_Member_Name__c = ac1.id,
            cel_date_of_contact__c = Date.today(),
            cel_Campaign__c = cmp.id
        );
        insert cms;
        cel_tracking_line__c track = new cel_tracking_line__c(cel_store_code__c = STORE_CODE, cel_sku__c = '123', cel_customer__c = ac1.Id);
        insert track;
        cel_tracking_line__c track2 = new cel_tracking_line__c(cel_store_code__c = 'US005', cel_sku__c = '123', cel_customer__c = ac1.Id);
        insert track2;
        Product2 pr03 = new Product2(Name = 'Product pr03', cel_product_category__c = 'SHOES', cel_id_sku__c = '123');
        insert pr03;
        Account store2 = new Account(NAME = 'Store BIS 2', RecordTypeID = CEL_Constants.storeRtID, cel_store_code_Y2__c = 'US005');
        insert store2;
        cel_Transaction__c t = new cel_Transaction__c(
            cel_AccountId__c = ac1.id,
            cel_transaction_real_date__c = datetime.now().addhours(24),
            cel_store__c = store2.id
        );
        insert t;
        List<cel_Transaction_Line__c> transactionLinesTest = new List<cel_Transaction_Line__c>();
        cel_Transaction_Line__c tl1 = new cel_Transaction_Line__c(
            Name = 'Test3',
            cel_transaction__c = trans.id,
            cel_net_value_local_tax_inc_eur__c = 9,
            cel_Product2Id__c = p2.Id
        );
        transactionLinesTest.add(tl1);
        cel_Transaction_Line__c tl2 = new cel_Transaction_Line__c(
            Name = 'Test4',
            cel_transaction__c = trans.id,
            cel_net_value_local_tax_inc_eur__c = 11,
            cel_Product2Id__c = p2.Id
        );
        transactionLinesTest.add(tl2);
        cel_Transaction_Line__c tl3 = new cel_Transaction_Line__c(
            Name = 'Test5',
            cel_transaction__c = trans.id,
            cel_net_value_local_tax_inc_eur__c = 17,
            cel_Product2Id__c = pr03.Id
        );
        transactionLinesTest.add(tl3);
        cel_Transaction_Line__c tl4 = new cel_Transaction_Line__c(
            Name = 'Test6',
            cel_transaction__c = t.id,
            cel_net_value_local_tax_inc_eur__c = 10,
            cel_Product2Id__c = pr03.Id
        );
        transactionLinesTest.add(tl4);
        cel_Transaction_Line__c tl5 = new cel_Transaction_Line__c(
            Name = 'Test6',
            cel_transaction__c = t.id,
            cel_net_value_local_tax_inc_eur__c = 20,
            cel_Product2Id__c = pr03.Id
        );
        transactionLinesTest.add(tl5);
        insert transactionLinesTest;
        cel_tracking_line__c tr = new cel_tracking_line__c(cel_store_code__c = 'US001', cel_sku__c = PRODUCT_SKU, cel_customer__c = ac1.Id);
        insert tr;

        Test.stopTest();

        cel_tracking_line__c tr1 = [
            SELECT id, cel_tracking_line_turnover__c
            FROM cel_tracking_line__c
            WHERE cel_customer__c = :ac1.id AND cel_store_code__c = :STORE_CODE AND cel_sku__c = :PRODUCT_SKU
        ];
        cel_tracking_line__c tr2 = [SELECT id, cel_tracking_line_turnover__c FROM cel_tracking_line__c WHERE cel_customer__c = :ac2.id];
        cel_tracking_line__c tr3 = [
            SELECT id, cel_tracking_line_turnover__c
            FROM cel_tracking_line__c
            WHERE cel_customer__c = :ac1.id AND cel_store_code__c = 'US001'
        ];
        cel_tracking_line__c tr4 = [
            SELECT id, cel_tracking_line_turnover__c
            FROM cel_tracking_line__c
            WHERE cel_customer__c = :ac1.id AND cel_store_code__c = :'US005'
        ];
        cel_tracking_line__c tr5 = [
            SELECT id, cel_tracking_line_turnover__c
            FROM cel_tracking_line__c
            WHERE cel_customer__c = :ac1.id AND cel_store_code__c = :STORE_CODE AND cel_sku__c = :'123'
        ];
        System.assertEquals(20, tr1.cel_tracking_line_turnover__c, 'Tracking line Turnover should be changed');
        System.assertEquals(17, tr5.cel_tracking_line_turnover__c, 'Tracking line Turnover should be changed');
        System.assertNotEquals(9, tr2.cel_tracking_line_turnover__c, 'Tracking line Turnover should not be changed');
        System.assertNotEquals(9, tr3.cel_tracking_line_turnover__c, 'Tracking line Turnover should not be changed');
        System.assertEquals(30, tr4.cel_tracking_line_turnover__c, 'Tracking line Turnover should be changed');
    }

    @isTest
    static void testCreateTaskAndWishlist() {
        Account aAccount = [SELECT id FROM account LIMIT 1];
        Test.startTest();
        cel_tracking_line__c tr3 = new cel_tracking_line__c(
            cel_store_code__c = 'US001',
            cel_sku__c = 'Product1',
            cel_customer__c = aAccount.Id,
            cel_channel__c = 'ECO'
        );
        insert tr3;
        update tr3;
        Test.stopTest();
        List<cel_wishlist__c> wishlists = [SELECT Id FROM cel_wishlist__c WHERE cel_customer__c = :aAccount.Id AND cel_store__c = 'US001'];
        List<Task> tasks = [
            SELECT id, Status, cel_Activity_Status__c, cel_customer_Task_Type__c, cel_product_sku__c
            FROM Task
            WHERE RecordTypeId = :CEL_Constants.TaskClientelingID AND cel_customer_Task_Type__c = 'BIS'
        ];

        System.assertEquals(0, tasks.size(), 'Task should  be null');
        System.assertEquals(0, wishlists.size(), 'wishlists size should be null ');
    }
    @isTest
    static void testAlertDateTrackingLine() {
        Test.startTest();
        cel_tracking_line__c trackLine = [SELECT Id, cel_tracking_line_alert_date__c FROM cel_tracking_line__c LIMIT 1];
        System.assertEquals(null, trackLine.cel_tracking_line_alert_date__c, 'Alert Date should be null !!!');
        trackLine.cel_tracking_status__c = 'ALE';
        update trackLine;
        cel_tracking_line__c trackLine2 = [
            SELECT Id, cel_tracking_line_alert_date__c
            FROM cel_tracking_line__c
            WHERE cel_tracking_status__c = 'ALE'
            LIMIT 1
        ];
        Test.stopTest();
        System.assertEquals(Date.Today(), trackLine2.cel_tracking_line_alert_date__c, 'Alert Date should be equal to today date !!!');
    }

    @isTest
    static void testTrackingLineCurrency() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
        User u = new User(
            alias = 'test123',
            email = 'test1234@celine.fr',
            cel_UserCube_ID__c = 'test2',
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
            CurrencyIsoCode = 'MOP'
        );
        insert u;
        System.runAs(u) {
            test.startTest();
            Account accountTest = new Account(
                FirstName = 'accountCurrency',
                LastName = 'accountCurrency',
                cel_segmentation__c = 'FASHC',
                PersonEmail = 'TASource123@test.fr'
            );
            insert accountTest;
            cel_tracking_line__c tr1 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE,
                cel_sku__c = PRODUCT_SKU,
                cel_customer__c = accountTest.Id
            );
            insert tr1;

            cel_tracking_line__c tr2 = [SELECT Id, CurrencyIsoCode FROM cel_tracking_line__c WHERE cel_customer__c = :accountTest.Id LIMIT 1];
            System.assertEquals('EUR', tr2.CurrencyIsoCode, 'Tracking line currency should be Euro !!!');

            tr2.cel_customer_creation_date__c = Datetime.now();
            update tr2;
            test.stopTest();
        }
        Account anAccount = [SELECT Id, Name FROM Account WHERE Name = 'accountCurrency accountCurrency' LIMIT 1];
        cel_tracking_line__c tr3 = [SELECT Id, CurrencyIsoCode FROM cel_tracking_line__c WHERE cel_customer__c = :anAccount.Id LIMIT 1];
        System.assertEquals('EUR', tr3.CurrencyIsoCode, 'Tracking line currency should be Euro !!!');
    }
    @isTest
    static void populateCustomerLastTrakCreationDateTest() {
        Account account4 = new Account(
            FirstName = 'Customer BIS 4',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today(),
            cel_nb_transactions_12_months__c = 10,
            cel_total_sales_12_months__c = 1000000,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'cutomer_bis_4@celine.fr.invalid'
        );
        insert account4;
        cel_tracking_line__c tr3 = new cel_tracking_line__c(
            cel_store_code__c = STORE_CODE,
            cel_sku__c = PRODUCT_SKU,
            cel_customer__c = account4.Id,
            cel_channel__c = 'ECO',
            cel_customer_creation_date__c = Date.today()
        );
        insert tr3;

        Account anAccount = [
            SELECT Id, cel_sync_with_sfmc_exp_limit_date__c
            FROM Account
            WHERE FirstName = 'Customer BIS 4' AND LastName = 'Account'
            LIMIT 1
        ];
        System.assertEquals(Date.today().addDays(40), anAccount.cel_sync_with_sfmc_exp_limit_date__c, 'Both dates should be equals !!!');
    }
    @isTest
    static void testClosedTrackingLine() {
        cel_tracking_line__c trackLine = [SELECT Id, cel_channel__c,cel_tracking_status__c FROM cel_tracking_line__c LIMIT 1];

        trackLine.cel_tracking_status__c = 'ALE';
        trackLine.cel_channel__c = 'ECO';
        update trackLine;
        cel_tracking_line__c trackLine2 = [
            SELECT Id, cel_tracking_status__c
            FROM cel_tracking_line__c
            WHERE cel_channel__c = 'ECO'
            LIMIT 1
        ];
      System.assertEquals('CLS', trackLine2.cel_tracking_status__c, 'trackingLine status should be CLOSED for ECO channel!!!');
    }
    @isTest
    static void createTaskGNOTest() {
        Product2 aProduct = new Product2(Name = 'ProductToTest', cel_id_sku__c = PRODUCT_SKU);
        insert aProduct ;
        Test.startTest() ;
        Profile salesAssociate = [select id, name from profile where name = 'sales Associate' limit 1] ;
        Profile profileAPIUser = [SELECT id FROM profile WHERE name = 'API Integration User' LIMIT 1];
        Contact aContact = new Contact(FirstName = 'Fname1', LastName = 'Lname1');
        insert aContact;
        Contact aContact2 = new Contact(FirstName = 'Fname2', LastName = 'Lname2');
        insert aContact2;
        User userSA = new User(
            alias = 'SAUser',
            email = 'SAUser1234@celine.fr',
            cel_UserCube_ID__c = 'SAUser2024',
            emailencodingkey = 'UTF-8',
            profileid = salesAssociate.id,
            lastname = 'SAUserTesting',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            cel_Code_CGID_of_store__c = 'A12',
            cel_CEGID_Retail_User_Code__c = 'SAUSER.ID',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Main_SA_Contact__c = aContact.id
        );
        insert userSA;
        User UserApi = new User(
            Username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            LastName = 'Test API',
            Alias = 'utestAPI',
            email = 'testAPI@celine.fr',
            cel_Code_CGID_of_store__c = 'FR0003475993847',
            CommunityNickname = 'testUAPI',
            TimeZoneSidKey = 'Europe/Paris',
            LocaleSidKey = 'fr_FR_EURO',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'fr',
            ProfileId = profileAPIUser.Id,
            cel_UserCube_ID__c = 'testAPI',
            cel_Main_SA_Contact__c = aContact2.id
        );
        insert UserApi ;
        Account accountGNO = new Account(
                FirstName = 'Customer GNO',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test1',
                cel_segmentation__c='PR',
                cel_lastname_2__c = 'LN test1',
                cel_addr_1_line_1__c = 'addr1l14',
                cel_addr_1_line_2__c = 'addr2l24',
                cel_addr_1_zipcode__c = 'zip3l34',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_GNO_1@celine.fr.invalid',
                ownerId = userSA.id,
            	cel_do_not_email__c = true,
            	cel_email_validity__c = true
            );
        	insert accountGNO ;
        	Account accountNotGNO = new Account(
                FirstName = 'Customer Not GNO',
                LastName = 'Account',
                RecordTypeID = CEL_Constants.peronAccountRtID,
                cel_creation_date__c = (date) date.today(),
                cel_nb_transactions_12_months__c = 10,
                cel_total_sales_12_months__c = 1000000,
                cel_firstname_2__c = 'FN test1',
                cel_segmentation__c='VIC',
                cel_lastname_2__c = 'LN test1',
                cel_addr_1_line_1__c = 'addr1l14',
                cel_addr_1_line_2__c = 'addr2l24',
                cel_addr_1_zipcode__c = 'zip3l34',
                cel_addr_1_country__c = 'FRA',
                cel_PersonEmail__c = 'cutomer_GNO_2@celine.fr.invalid',
                ownerId = UserApi.id
            );
        	insert accountNotGNO ;
        	cel_tracking_line__c tr1 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE,
                cel_sku__c = PRODUCT_SKU,
                cel_customer__c = accountGNO.Id,
                cel_channel__c ='ECO',
                cel_product__c = aProduct.Id
            );
            insert tr1;
        	cel_tracking_line__c tr2 = new cel_tracking_line__c(
                cel_store_code__c = STORE_CODE,
                cel_sku__c = PRODUCT_SKU,
                cel_customer__c = accountNotGNO.Id
            );
            insert tr2;
			test.stopTest();
        	cel_email_task__mdt taskMeta = [SELECT DeveloperName, cel_task__c, cel_description__c FROM cel_email_task__mdt WHERE DeveloperName = 'cel_get_notified' ] ;
        	List<Task> tasksGNO = [SELECT id, AccountId, cel_Customer_Task_Type__c, OwnerID, cel_task_template__r.cel_external_id__c FROM TASK WHERE cel_Customer_Task_Type__c = 'GNO'] ;
        	System.assertEquals(1,tasksGNO.size(),'One task must be created !!!');
        	Task taskGNO = [SELECT id, cel_Customer_Task_Type__c, cel_duration__c, cel_priority__c, subject, Description, OwnerId, cel_task_template__r.cel_external_id__c, cel_tracking_line__c FROM TASK WHERE AccountId = : tr1.cel_customer__c] ;
        	System.assertEquals(accountGNO.OwnerID, taskGNO.OwnerId, 'The owner of the task must be the same as the account owner !') ;
            System.assertEquals(taskMeta.cel_task__c, taskGNO.subject, 'The subject of the task must be the same as the task metadata !') ;
        	System.assertEquals(taskMeta.cel_description__c, taskGNO.Description, 'The description of the task must be the same as the task metadata !') ;
        	System.assertEquals(20, taskGNO.cel_duration__c, 'Task duration must be 20 !') ;
            System.assertEquals(18, taskGNO.cel_priority__c, 'Task priority must be 18 !') ;
        	cel_task_tracking_line__c aTrackingLineTask = [SELECT id, cel_sku__c, cel_product__c, cel_store_code__c FROM cel_task_tracking_line__c WHERE Id =: taskGNO.cel_tracking_line__c LIMIT 1] ;
			System.assertNotEquals(null, aTrackingLineTask, 'A task tracking line must be created !');
			cel_tracking_line__c aTrackingLine = [SELECT Id, cel_store_code__c, cel_product__c, cel_sku__c, cel_task_tracking_line__c FROM cel_tracking_line__c WHERE cel_task_tracking_line__c =: aTrackingLineTask.id LIMIT 1] ;
            System.assertNotEquals(null, aTrackingLine, 'a task tracking line must be attached to the tracking line !');
        	System.assertEquals(aTrackingLine.cel_store_code__c, aTrackingLineTask.cel_store_code__c, 'Store code must be the same !') ;
        	System.assertEquals(aTrackingLine.cel_product__c, aTrackingLineTask.cel_product__c, 'The product must be the same !') ;
        	System.assertEquals(aTrackingLine.cel_sku__c, aTrackingLineTask.cel_sku__c, 'The product SKU must be the same !') ;
    }
    @isTest
    static void testLinkTrackingListToPreOrdrCampaignOK() {
        Test.startTest();
        cel_tracking_line__c trackingLine = [
            SELECT cel_pre_order_campaign__c
            FROM cel_tracking_line__c
            WHERE cel_store_code__c = :STORE_CODE_PREORDER
            LIMIT 1
        ];
        cel_pre_order_campaign__c campaign = [SELECT id FROM cel_pre_order_campaign__c WHERE cel_region__c = 'Americas' LIMIT 1];
        Test.stopTest();

        // Check that trackingLine is properly linked to a PreOrder Campaign.

        System.assertNotEquals(null, trackingLine.cel_pre_order_campaign__c, 'The PreOrder Campaign field must not be null.');
        System.assertEquals(campaign.Id, trackingLine.cel_pre_order_campaign__c, 'The tracking line must be linked to a PreOrder Campaign.');
    }

        @isTest
    static void testLinkTrackingListToPreOrdrCampaignKoCompleted() {
        Test.startTest();
        cel_tracking_line__c trackingLine = [
            SELECT cel_pre_order_campaign__c
            FROM cel_tracking_line__c
            WHERE cel_store_code__c = :STORE_CODE_PREORDER2
            LIMIT 1
        ];
        cel_pre_order_campaign__c campaign = [SELECT id FROM cel_pre_order_campaign__c WHERE cel_region__c = 'France' LIMIT 1];
        Test.stopTest();

        // Check that trackingLine is properly linked to a PreOrder Campaign.

        System.assertEquals(null, trackingLine.cel_pre_order_campaign__c, 'The PreOrder Campaign field must be null.');
    }
    @isTest
    static void testLinkTrackingListToPreOrdrCampaignCreatePE() {
        Test.startTest();
        cel_tracking_line__c trackingLine = [
            SELECT Id,cel_sku__c,cel_pre_order_campaign__c
            FROM cel_tracking_line__c
            WHERE cel_sku__c = 'P01363361.XXXX'
            LIMIT 1
        ];
        Test.stopTest();

        List<ProcessException> pe = CEL_DM009_ProcessExcept.getOpenPE_ByIdsAndType(
            trackingLine.Id,
            CEL_OMS_Constants.PREORDER_CAMPAIGN_LINK_TRACKINGLINE
        );
        System.assertEquals(1, pe.size(), 'Process Exception Type : POT should be created');

    }
    @isTest
    static void testLinkTrackingListToPreOrdrCampaignKO() {
        Test.startTest();
        cel_tracking_line__c trackingLine = [
            SELECT cel_pre_order_campaign__c
            FROM cel_tracking_line__c
            WHERE cel_store_code__c = :STORE_CODE
            LIMIT 1
        ];
        cel_pre_order_campaign__c campaign = [SELECT id FROM cel_pre_order_campaign__c WHERE cel_region__c = 'Americas' LIMIT 1];
        Test.stopTest();

        // Check that trackingLine is Not linked to a PreOrder Campaign(Stores NOT Match).

        System.assertEquals(null, trackingLine.cel_pre_order_campaign__c, 'The PreOrder Campaign field must be null.');
    }
    @isTest
    static void testUpdateTrackingLineQuantity() {         
        Test.startTest();  
        
        List<cel_pre_order_campaign__c> campaigns = [
            SELECT Id, cel_quantity_consumption__c, cel_pre_order_quantity__c 
            FROM cel_pre_order_campaign__c 
            WHERE cel_region__c = 'Americas' 
            LIMIT 1
        ];  
        
        campaigns[0].cel_quantity_consumption__c = 15;  
        update campaigns;  
        System.enqueueJob(new CEL_SRV014_UpdatePreOrderConsumption(campaigns));    
        Test.stopTest();  
        cel_tracking_line__c trackingLine = [  
            SELECT cel_pre_order_campaign__c, cel_quantity__c  
            FROM cel_tracking_line__c  
            WHERE cel_pre_order_campaign__c = :campaigns[0].Id  
            LIMIT 1  
        ];          
        System.assertEquals(0, trackingLine.cel_quantity__c, 'quantity must be 0.');    
    }

    @isTest
    static void testUpdateTrackingLineBackInStockPreorder() {
        Test.startTest();
        cel_tracking_line__c trackingLine = [SELECT id,cel_channel__c FROM cel_tracking_line__c WHERE   cel_channel__c = 'SPO' AND cel_sku__c= :PRODUCT_PREORDER_SKU];
        trackingLine.cel_quantity__c = 1;
        update trackingLine;
        Account anAccount = [Select id,OwnerId,Owner.cel_Retail_User_Spoken_Language__c,Owner.ProfileId from Account WHERE FirstName = 'CustomerCSC BIS'];
        List<Task> tasks = [
            SELECT id, Status, cel_Activity_Status__c, cel_customer_Task_Type__c, cel_product_sku__c, subject,description,cel_task_template__r.cel_external_id__c
            FROM Task
            WHERE RecordTypeId = :CEL_Constants.TaskClientelingID AND cel_customer_Task_Type__c = 'BIS-PR'
        ];



        Test.stopTest();
        Map<id, user> mapUsers = CEL_UserMgr.getMapUsers();

        System.assertEquals(1, tasks.size(), 'Task should not be null');
        Task task = tasks.get(0);
        System.assertEquals('OPEN', task.Status, 'Task Status Not matching!!');
        System.assertEquals('TODO', task.cel_Activity_Status__c, 'cel_Activity_Status__c Not matching!!');
        System.assertEquals('BIS-PR', task.cel_customer_Task_Type__c, 'cel_customer_Task_Type__c Not matching!!');
        System.assertEquals(PRODUCT_PREORDER_SKU, task.cel_product_sku__c, 'SKU Not matching!!');
        String description = Cel_Task_Bundle.taskTypes.get('BIS-PR').get('JPN').get('description');
        System.assertEquals(task.description,description,'Both descriptions should be equals');  
    }
}