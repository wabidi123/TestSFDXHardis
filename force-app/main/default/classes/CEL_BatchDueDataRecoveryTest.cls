@istest
public class CEL_BatchDueDataRecoveryTest {
    @testsetup
    static void testSetup() {
        Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store manager' LIMIT 1];
        User user1 = new User(
            alias = 'test1',
            email = 'test1@celine.fr',
            cel_UserCube_ID__c = 'testAns1',
            cel_Entry_Date__c = date.Today(),
            emailencodingkey = 'UTF-8',
            profileid = storeManager.id,
            lastname = 'Testing',
            languagelocalekey = 'fr',
            IsActive = true,
            cel_user_employee_status__c = 'ATE',
            localesidkey = 'fr_FR_EURO',
            country = 'France',
            timezonesidkey = 'Europe/Paris',
            username = Cel_DataFactoryForTests.getTestUniqueUserName(),
            cel_Code_CGID_of_store__c = 'FR001',
            cel_CEGID_Retail_User_Code__c = 'TEST.DUE'
        );
        insert user1;
        PermissionSet byPassPset = [SELECT id, label, name FROM PermissionSet WHERE name = 'cel_due_user_update_task' LIMIT 1];
        PermissionSetAssignment permissionSetAssignment = new PermissionSetAssignment(AssigneeId = user1.Id, PermissionSetId = byPassPset.Id);
        insert permissionSetAssignment;
        System.runAs(user1) {
            List<Account> accounts = new List<Account>();
            List<due__Diduenjoy_Feedback__c> feedbacks = new List<due__Diduenjoy_Feedback__c>();
            Account aStore = new Account(
                RecordTypeId = CEL_Constants.storeRtID,
                name = 'StoreTest',
                cel_store_code_Y2__c = 'FRS01',
                cel_addr_1_country__c = 'FRA',
                cel_store_status__c = 'Open',
                cel_is_VOC_active__c = false,
                cel_store_commercial_zone__c = 'EUR',
                cel_store_distribution_channel__c = 'RETAIL'
            );
            accounts.add(aStore);
            Account anAccount = new Account(
                LastName = 'Test',
                cel_discount_reason__c = null,
                cel_ext_account_id__c = 'EXTRetail',
                cel_PersonEmail__c = 'test@DUE.com',
                recordTypeId = CEL_Constants.peronAccountRtID,
                cel_customer_main_store__c = 'FRS01',
                cel_do_not_email__c = true,
                cel_email_validity__c = true,
                cel_FLEN_Active__c = false,
                Salutation = 'M',
                cel_segmentation__c = 'VIC',
                cel_addr_1_country__c = 'USA'
            );
            accounts.add(anAccount);
            insert accounts;
            cel_transaction__c aTransaction = new cel_transaction__c(
                recordTypeId = CEL_Constants.salesMovementRtID,
                cel_store__c = aStore.id,
                cel_AccountId__c = anAccount.id,
                cel_transaction_type__c = 'SAM',
                cel_transaction_real_date__c = date.Today().addDays(-1),
                cel_transaction_accounting_date__c = date.Today().addDays(-2),
                cel_is_distant_sale__c = false
            );
            insert aTransaction;
            Contact ct = new contact(Firstname = 'Test', Lastname = 'test', cel_ext_sale_associate_code__c = 'TEST.DUE');
            insert ct;
            product2 p = new product2(name = 'test', cel_type_name__c = 'test', cel_macro_activity__c = 'Perfume');
            insert p;
            cel_Transaction_Line__c aTransline = new cel_Transaction_Line__c(
                Name = 'Test transactionLine',
                cel_transaction__c = aTransaction.id,
                cel_net_value_local_tax_inc_eur__c = 9,
                cel_sale_associate__c = ct.id,
                cel_Product2Id__c = p.id
            );
            insert aTransline;
            Case aCase = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_claim_source__c = aStore.Id,
                AccountId = anAccount.Id,
                Origin = 'CLI',
                OwnerId = user1.Id
            );
            insert aCase;
            due__Diduenjoy_Feedback__c aFeedback = new due__Diduenjoy_Feedback__c(
                due__Account__c = anAccount.id,
                due__Custom_0__c = String.valueOf(aCase.Id),
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.exampleforBGASQ.com',
                due__Profile__c = 'Admin'
            );
            feedbacks.add(aFeedback);
            due__Diduenjoy_Feedback__c aFeedback2 = new due__Diduenjoy_Feedback__c(
                due__Account__c = anAccount.Id,
                due__Custom_1__c = String.valueOf(aTransaction.Id),
                due__CreatedAt__c = Date.today(),
                due__Permalink__c = 'https://www.exampleforGGRetail.com',
                due__Profile__c = 'Admin'
            );
            feedbacks.add(aFeedback2);
            insert feedbacks;
        }
    }
    @isTest
    static void testBatch() {
        Test.startTest();
        database.executeBatch(new CEL_BatchDueDataRecovery());
        Test.stopTest();
        due__Diduenjoy_Feedback__c aFeedbackAsq = [
            SELECT due__Custom_2__c, due__Custom_3__c
            FROM due__Diduenjoy_Feedback__c
            WHERE due__Permalink__c = 'https://www.exampleforBGASQ.com'
        ];
        due__Diduenjoy_Feedback__c aFeedbackRetail = [
            SELECT due__Custom_2__c, due__Custom_3__c
            FROM due__Diduenjoy_Feedback__c
            WHERE due__Permalink__c = 'https://www.exampleforGGRetail.com'
        ];
        System.assertEquals('FRS01', aFeedbackAsq.due__Custom_3__c, 'Store must be the same of the case claim source');
        System.assertEquals('TEST.DUE', aFeedbackAsq.due__Custom_2__c, 'SA code must be the same of the case claim source');
        System.assertEquals('FRS01', aFeedbackRetail.due__Custom_3__c, 'Store must be the same of the transaction');
        System.assertEquals('TEST.DUE', aFeedbackRetail.due__Custom_2__c, 'SA code must be the same of the transaction');
    }
}