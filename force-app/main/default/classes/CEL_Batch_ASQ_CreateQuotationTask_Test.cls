@istest
public class CEL_Batch_ASQ_CreateQuotationTask_Test {
    @istest
    public static void setup() {
        User owner = Cel_DataFactoryForTests.createUser(CEL_Constants.PROFILE_ADMIN, CEL_Constants.PERMISSION_ADMIN);
        System.runAs(owner) {
            list<Case> casesTocreate = new List<Case>();
            list<Case> casesToupdate = new List<Case>();
            Profile storeManager = [SELECT id, name FROM profile WHERE name = 'store Manager' LIMIT 1];
            User u = new User(
                alias = 'test',
                email = 'testtask@celine.fr',
                cel_UserCube_ID__c = 'testtask',
                emailencodingkey = 'UTF-8',
                lastname = 'testclosedtask',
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
            Product2 product = new Product2(Name = 'lunettes', cel_id_sku__c = 'M01363360.XXXX');
            insert product;
            Account sourceWH = new Account(recordtypeid = CEL_Constants.whRecordType, name = 'accTest', cel_store_code_Y2__c = 'MR02');
            insert sourceWH;
            Case c = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_client_name__c = 'Test Name',
                cel_ccare_claim_validation_date_by_ASQ__c = date.today().adddays(-5),
                cel_ccare_claim_status__c = 'CLCPD',
                cel_ccare_claim_source__c = sourceWH.Id,
                cel_product__c = product.id
            );
            casesTocreate.add(c);
            Case aCase = new Case(
                recordtypeid = CEL_Constants.caseCCareID,
                cel_ccare_client_name__c = 'Test NameKOR',
                cel_ccare_claim_validation_date_by_ASQ__c = date.today().adddays(-5),
                cel_ccare_claim_status__c = 'CLCPD',
                cel_ccare_claim_source__c = sourceWH.Id,
                cel_product__c = product.id,
                OwnerId = u.id
            );
            casesTocreate.add(aCase);
            insert casesTocreate;
            c.cel_ccare_claim_status__c = 'CLCPD';
            aCase.cel_ccare_claim_status__c = 'CLCPD';
            casesToupdate.add(c);
            casesToupdate.add(aCase);
            update casesToupdate;
            Test.startTest();
            CEL_Batch_ASQ_CreateQuotationTask batch = new CEL_Batch_ASQ_CreateQuotationTask();
            DataBase.executeBatch(batch);
            Test.stopTest();
            Product2 aProduct = [SELECT Id, cel_id_sku__c FROM Product2 LIMIT 1];
            List<Task> tasks = [
                SELECT
                    Id,
                    cel_ccare_client_name__c,
                    cel_ccare_claim_unit_assignment__c,
                    cel_ccare_item_sku__c,
                    cel_ccare_case__c,
                    whatid,
                    cel_Customer_Task_Type__c,
                    Subject,
                    cel_claim_status__c
                FROM Task
                WHERE cel_claim_status__c = 'CLCPD'
            ];
            List<Case> cases = [SELECT Id, cel_ccare_client_name__c, cel_ccare_claim_source__c, cel_ccare_claim_status__c FROM Case];
            Map<String, cel_email_task__mdt> taskCustomMetadata = CEL_CustomMetadataMgr.getMapMetadatas();
            String key = String.join(new List<String>{ tasks.get(0).cel_Customer_Task_Type__c, cases.get(0).cel_ccare_claim_status__c }, '_');
            String SubjectENG = taskCustomMetadata.get(key).cel_task__c;
            String SubjectKOR = taskCustomMetadata.get(key).cel_task_KOR__c;
            System.assertEquals(tasks.size(), 2, '2 Tasks need to be created!');
            System.assertEquals(
                tasks.get(0).cel_ccare_client_name__c,
                cases.get(0).cel_ccare_client_name__c,
                'cel_ccare_client_name__c must be the same!'
            );
            System.assertEquals(
                tasks.get(0).cel_ccare_claim_unit_assignment__c,
                cases.get(0).cel_ccare_claim_source__c,
                'cel_ccare_claim_unit_assignment__c and cel_ccare_claim_source__c must have same value!'
            );
            //Test new formula cel_ccare_item_sku__c
            System.assertEquals(aProduct.cel_id_sku__c, tasks.get(0).cel_ccare_item_sku__c, 'Both sku should be equals !!!');
            //Test new lookup field cel_ccare_case__c
            System.assertEquals(cases.get(0).Id, tasks.get(0).cel_ccare_case__c, 'Case id and task ccare case should be equals !!!');
            System.assertEquals(tasks.get(0).whatid, tasks.get(0).cel_ccare_case__c, 'Task whatid and task ccare case should be equals !!!');
            System.assertEquals(tasks.get(0).cel_claim_status__c, cases.get(0).cel_ccare_claim_status__c, 'both status should be equals !!!');
            System.assertEquals(tasks.get(0).Subject, SubjectENG, 'both Subjects should be equals !!!');
            System.assertEquals(tasks.get(1).Subject, SubjectKOR, 'both subjects should be equals !!!');
        }
    }
}