@isTest
public class Cel_DataFactoryForTests{

    public final static String EMAIL_TEST = 'apextestuser000@celine.fr';
    Static ID personAccountRtID = CEL_Constants.peronAccountRtID;
    Static ID caseClaimRtID  = CEL_Constants.caseClaimRtID;
    Static ID caseCaseRtID =  CEL_Constants.caseCaseRtID;
    Static ID storeRtID =  CEL_Constants.storeRecordType;

    public static List<Task> createAccountsWithTaskForHelper (Integer numAccts, Integer numTaskPerAcct) {

        List<Account> accts = new List<Account>();
        String interfaceUserId = Id.valueOf(String.valueOf([SELECT ID FROM User WHERE isactive  = true  LIMIT 1].Id).subString(0, 15));
        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(FirstName='Test', LastName='Account'+ i, RecordTypeID =  personAccountRtID, cel_customer_date_of_merge__c = system.today() , cel_last_purchase_date__c = system.today(), cel_first_purchase_date__c = system.today() , cel_segmentation__c = 'PREREP', cel_local_customer__c = False, OwnerId = interfaceUserId);
            accts.add(a);
        }
        insert accts;

       List<Task> tasks = new List<Task>();
        for (Integer j=0;j<numAccts;j++) {
            Account acct = accts[j];
            // For each account just inserted, add multiple Tasks to cover Cel_CleaningMergedTasksHelper
            for (Integer k=0;k<numTaskPerAcct;k++) {
                tasks.add(new Task(whatid=acct.Id, subject = 'Second Visit Activation', cel_Customer_Task_Type__c = 'SVA', cel_do_not_display__c = True , cel_End_Date__c = system.today()) ) ;
                tasks.add(new Task(whatid=acct.Id, subject = 'Best Client Birthday', cel_Customer_Task_Type__c = 'TCB', cel_do_not_display__c = True , cel_End_Date__c = system.today()) ) ;
                tasks.add(new Task(whatid=acct.Id, subject = 'Best Client To Reengage', cel_Customer_Task_Type__c = 'DA' ,  cel_do_not_display__c = True , cel_End_Date__c = system.today()) ) ;
                tasks.add(new Task(whatid=acct.Id, subject = 'Sleepy Alert', cel_Customer_Task_Type__c = 'SA' ,  cel_do_not_display__c = False , cel_End_Date__c = system.today()) ) ;
                //tasks.add(new Task(whatid=acct.Id, subject = 'Welcome note', cel_Customer_Task_Type__c = 'PR',  cel_do_not_display__c = False , cel_End_Date__c = system.today()) ) ;
                tasks.add(new Task(whatid=acct.Id, subject = 'Brand Birthday', cel_Customer_Task_Type__c = 'BB',  cel_do_not_display__c = False , cel_End_Date__c = system.today() ) ) ;
                tasks.add(new Task(whatid=acct.Id, subject = 'Thank You Note', cel_Customer_Task_Type__c = 'WE',  cel_do_not_display__c = False , cel_End_Date__c = system.today() ) ) ;
                tasks.add(new Task(whatid=acct.Id, subject = 'VOC Alert (Good Grade)', cel_Customer_Task_Type__c = 'VOC-GG',  cel_do_not_display__c = False , cel_End_Date__c = system.today() ) ) ;

            }
        }
        // Insert all Task for all accounts.
        insert tasks;
         List<Task> TasksToReturn = [SELECT id,Cel_do_not_display__c,cel_Customer_Task_Type__c, account.cel_is_task_excluded__c,account.cel_customer_date_of_merge__c,account.cel_local_customer__c, account.cel_segmentation__c,
                                           account.cel_birthdate_day__c, Account.cel_last_purchase_date__c , Account.cel_first_purchase_date__c ,account.cel_birthdate_month__c , account.cel_birthdate_year__c, cel_End_Date__c,  account.RecordTypeId
                                           From Task ];
        return TasksToReturn;
    }


    public static List<Account> createAccountsForDuplicationTests(Integer numAccts) {
        List<account> accts = new List<account>();
        Boolean FirstAccount = true;

        for(Integer i=0;i<numAccts;i++) {

            Account a = new Account(FirstName='Test', LastName='Account', RecordTypeID =  personAccountRtID , cel_creation_date__c = (date) date.today().addDays(i++), cel_nb_transactions_12_months__c = i, cel_total_sales_12_months__c = i+2 ,cel_birthdate_year__c=1994,cel_birthdate_month__c=0,cel_birthdate_day__c=11,
                                    cel_firstname_2__c = 'FN test' , cel_lastname_2__c = 'LN test' , cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3',
                                    cel_addr_1_country__c = 'FRA' ,SlaveMaster_Similar_Vlues__c ='ismail@test.fr', Similar_Address__c ='addr1---addr2', cel_similar_to_id__c = '123456'
                                   );
            Account b = new Account(FirstName='Test', LastName='Account', RecordTypeID =  personAccountRtID , cel_creation_date__c = null, cel_nb_transactions_12_months__c = i, cel_total_sales_12_months__c = i+2 ,cel_birthdate_year__c=1994,cel_birthdate_month__c=0,cel_birthdate_day__c=11,
                                    cel_firstname_2__c = 'FN test' , cel_lastname_2__c = 'LN test' , cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3',
                                    cel_addr_1_country__c = 'FRA' ,SlaveMaster_Similar_Vlues__c ='ismail@test.fr', Similar_Address__c ='addr1---addr2', cel_similar_to_id__c = '123456'
                                   );
             Account c = new Account(FirstName='Test', LastName='Account', RecordTypeID =  personAccountRtID , cel_creation_date__c = null, cel_nb_transactions_12_months__c = i+1, cel_total_sales_12_months__c = i ,cel_birthdate_year__c=1994,cel_birthdate_month__c=0,cel_birthdate_day__c=11,
                                    cel_firstname_2__c = 'FN test' , cel_lastname_2__c = 'LN test' , cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3',
                                    cel_addr_1_country__c = 'FRA' ,SlaveMaster_Similar_Vlues__c ='ismail@test.fr', Similar_Address__c ='addr1---addr2', cel_similar_to_id__c = '123456'
                                   );
             Account d = new Account(FirstName='Test', LastName='Account', RecordTypeID =  personAccountRtID , cel_creation_date__c = (date) date.today().addDays(i), cel_nb_transactions_12_months__c = i-1, cel_total_sales_12_months__c = i ,cel_birthdate_year__c=1994,cel_birthdate_month__c=0,cel_birthdate_day__c=11,
                                    cel_firstname_2__c = 'FN test' , cel_lastname_2__c = 'LN test' , cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3',
                                    cel_addr_1_country__c = 'FRA' ,SlaveMaster_Similar_Vlues__c ='ismail@test.fr', Similar_Address__c ='addr1---addr2', cel_similar_to_id__c = '123456'
                                   );
                accts.add(a);
            	accts.add(b);
            	accts.add(c);
            	accts.add(d);
        	}
        	insert accts;
			//accts.add( CreateAccountWithLookUps() );

        return accts;
    }

    Public static Account CreateAccountWithLookUps(){

         Account acc = new Account(FirstName='Test', LastName='Account', RecordTypeID =  personAccountRtID , cel_creation_date__c = (date) date.today().addDays(-1), cel_total_sales_12_months__c = 10 ,cel_birthdate_year__c=1994,cel_birthdate_month__c=02,cel_birthdate_day__c=11,
                                    cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3',
                                    cel_addr_1_country__c = 'FRA' ,SlaveMaster_Similar_Vlues__c ='ismail@test.fr', Similar_Address__c ='addr1---addr2', cel_similar_to_id__c = '123456'
                                   );
                insert acc;
               	Task c = new Task( whatid = acc.id );
                insert c;
                cel_Transaction__c t = new cel_Transaction__c( cel_AccountId__c = acc.id);
                insert t;
                cel_VOC_Feedback__c v = new cel_VOC_Feedback__c(cel_related_customer__c = acc.id, cel_customer__c =acc.id, recordTypeId = CEL_Constants.salesVocRecordType );
                insert v;
                event ev = new event(ActivityDateTime=Date.newInstance(2020, 1, 18), DurationInMinutes=22, WhatId  = acc.id );
                insert ev;
        return acc;


    }

    public static List< List<string> > DuplicationFieldListScenarioAddress() {

            List<String> FieldListScenarioAddress1 = new List<String>();
            List<String> FieldListScenarioAddress2 = new List<String>();
            List<String> FieldListScenarioAddress3 = new List<String>();
            List<String> FieldListScenarioAddress4 = new List<String>();
            List< List<string> >  FieldListScenarioAddress = new List< List<string> >();
                //Address scenario
            FieldListScenarioAddress1.add('cel_addr_1_line_1__c');
            FieldListScenarioAddress1.add('cel_addr_1_line_2__c');
            FieldListScenarioAddress1.add('cel_addr_1_line_3__c');
            FieldListScenarioAddress1.add('cel_addr_1_zipcode__c');
            FieldListScenarioAddress1.add('cel_addr_1_country__c');
            FieldListScenarioAddress1.add('cel_addr_1_city__c');
            FieldListScenarioAddress1.add('cel_addr_1_region__c');


            FieldListScenarioAddress.add( FieldListScenarioAddress1 );

            FieldListScenarioAddress2.add('cel_addr_2_line_1__c');
            FieldListScenarioAddress2.add('cel_addr_2_line_2__c');
            FieldListScenarioAddress2.add('cel_addr_2_line_3__c');
            FieldListScenarioAddress2.add('cel_addr_2_zipcode__c');
            FieldListScenarioAddress2.add('cel_addr_2_country__c');
            FieldListScenarioAddress2.add('cel_addr_2_city__c');
            FieldListScenarioAddress2.add('cel_addr_2_region__c');

            FieldListScenarioAddress.add( FieldListScenarioAddress2 );

            FieldListScenarioAddress3.add('cel_addr_3_line_1__c');
            FieldListScenarioAddress3.add('cel_addr_3_line_2__c');
            FieldListScenarioAddress3.add('cel_addr_3_line_3__c');
            FieldListScenarioAddress3.add('cel_addr_3_zipcode__c');
            FieldListScenarioAddress3.add('cel_addr_3_country__c');
            FieldListScenarioAddress3.add('cel_addr_3_city__c');
            FieldListScenarioAddress3.add('cel_addr_3_region__c');

            FieldListScenarioAddress.add( FieldListScenarioAddress3 );

            FieldListScenarioAddress4.add('cel_addr_4_line_1__c');
            FieldListScenarioAddress4.add('cel_addr_4_line_2__c');
            FieldListScenarioAddress4.add('cel_addr_4_line_3__c');
            FieldListScenarioAddress4.add('cel_addr_4_zipcode__c');
            FieldListScenarioAddress4.add('cel_addr_4_country__c');
            FieldListScenarioAddress4.add('cel_addr_4_city__c');
            FieldListScenarioAddress4.add('cel_addr_4_region__c');

            FieldListScenarioAddress.add( FieldListScenarioAddress4 );

        return FieldListScenarioAddress;
    }

    public static List<string> DuplicationFieldListScenario() {

            List<string> FieldListScenario = new List<string> ();
                 //Address In scenario
            FieldListScenario.add('cel_addr_1_line_1__c');
            FieldListScenario.add('cel_addr_1_line_2__c');
            FieldListScenario.add('cel_addr_1_line_3__c');
            FieldListScenario.add('cel_addr_1_zipcode__c');
            FieldListScenario.add('cel_addr_1_country__c');
            FieldListScenario.add('cel_addr_1_city__c');
            FieldListScenario.add('cel_addr_1_region__c');

            FieldListScenario.add('cel_addr_2_line_1__c');
            FieldListScenario.add('cel_addr_2_line_2__c');
            FieldListScenario.add('cel_addr_2_line_3__c');
            FieldListScenario.add('cel_addr_2_zipcode__c');
            FieldListScenario.add('cel_addr_2_country__c');
            FieldListScenario.add('cel_addr_2_city__c');
            FieldListScenario.add('cel_addr_2_region__c');

            FieldListScenario.add('cel_addr_3_line_1__c');
            FieldListScenario.add('cel_addr_3_line_2__c');
            FieldListScenario.add('cel_addr_3_line_3__c');
            FieldListScenario.add('cel_addr_3_zipcode__c');
            FieldListScenario.add('cel_addr_3_country__c');
            FieldListScenario.add('cel_addr_3_city__c');
            FieldListScenario.add('cel_addr_3_region__c');

            FieldListScenario.add('cel_addr_4_line_1__c');
            FieldListScenario.add('cel_addr_4_line_2__c');
            FieldListScenario.add('cel_addr_4_line_3__c');
            FieldListScenario.add('cel_addr_4_zipcode__c');
            FieldListScenario.add('cel_addr_4_country__c');
            FieldListScenario.add('cel_addr_4_city__c');
            FieldListScenario.add('cel_addr_4_region__c');

            //we chat ID scenario
            FieldListScenario.add('cel_wechat_id__c');

            //Passport Number scenario
            FieldListScenario.add('cel_passeport_number__c');

            //PersonMobilePhone scenario
            FieldListScenario.add('PersonMobilePhone');

            //PersonHomePhone scenario
            FieldListScenario.add('PersonHomePhone');

            //cel_email_2__c scenario
            FieldListScenario.add('cel_email_2__c');

            //cel_PersonEmail__c scenario
            FieldListScenario.add('cel_PersonEmail__c');


            //cel_line_id__c scenario
            FieldListScenario.add('cel_line_id__c');

            //PersonOtherPhone scenario
            FieldListScenario.add('PersonOtherPhone');

        return FieldListScenario;
    }

    /*
    ///   ACCOUNTS ////
    */

      public static List<Account> createAccountsWithTask (Integer numAccts, Integer numTaskPerAcct) {
        List<Account> accts = new List<Account>();
        String interfaceUserId = Id.valueOf(String.valueOf([SELECT ID FROM User WHERE isactive  = true  LIMIT 1].Id).subString(0, 15));
        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(FirstName='Test', LastName='Account'+ i, RecordTypeID =  personAccountRtID, OwnerId = interfaceUserId,
                                    cel_firstname_local_2__c = 'FN test' , cel_lastname_local_2__c = 'LN test', PersonEmail = 'test@test.com', cel_total_sales_12_months__c = 1000 + i);
            accts.add(a);
        }
        insert accts;

       List<Task> tasks = new List<Task>();
        for (Integer j=0;j<numAccts;j++) {
            Account acct = accts[j];
            // For each account just inserted, add Task
            for (Integer k=0;k<numTaskPerAcct;k++) {
                tasks.add(new Task(whatid=acct.Id, subject = 'Thank You note', cel_Customer_Task_Type__c = 'WE')) ;
            }
        }
        // Insert all Task for all accounts.
        insert tasks;

        return accts;
    }

    public static List<Account> createAccountsWithTrasactions(Integer numAccts, Integer numTransasPerAcct) {
        List<Account> accts = new List<Account>();

        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(FirstName='Test', LastName='Account'+ i, RecordTypeID =  personAccountRtID   );
            accts.add(a);
        }
        insert accts;

        List<Cel_Transaction__c> transacs = new List<Cel_Transaction__c>();

        for (Integer j=0;j<numAccts;j++) {
            Account acct = accts[j];
            // For each account just inserted, add Transactions
            for (Integer k=0;k<numTransasPerAcct;k++) {
                transacs.add(new Cel_Transaction__c(/*Name='TestTransac'+ K,*/ cel_AccountId__c=acct.Id, cel_transaction_accounting_date__c=System.Today()));
            }
        }
        // Insert all transactions for all accounts.
        insert transacs;

        return accts;
    }

    public static List<Account> createAccountsWithCasesClaim(Integer numAccts, Integer numCasesPerAcct) {
        List<Account> accts = new List<Account>();

        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(FirstName='Test', LastName='Account'+ i, RecordTypeID= personAccountRtID );
            accts.add(a);
        }
        insert accts;

        List<Case> cases = new List<Case>();
        for (Integer j=0;j<numAccts;j++) {
            Account acct = accts[j];
            // For each account just inserted, add Cases
            for (Integer k=0;k<numCasesPerAcct;k++) {
                cases.add(new Case(AccountId=acct.Id, RecordTypeID = caseClaimRtID) ) ;
            }
        }
        // Insert all Cases for all accounts.
        insert cases;

        return accts;
    }

    public static List<Account> createAccountsWithCases(Integer numAccts, Integer numCasesPerAcct) {
        List<Account> accts = new List<Account>();

        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(FirstName='Test', LastName='Account'+ i, RecordTypeID= personAccountRtID );
            accts.add(a);
        }
        insert accts;

        List<Case> cases = new List<Case>();
        for (Integer j=0;j<numAccts;j++) {
            Account acct = accts[j];
            // For each account just inserted, add Cases
            for (Integer k=0;k<numCasesPerAcct;k++) {
                cases.add(new Case(AccountId=acct.Id, RecordTypeID = caseCaseRtID) ) ;
            }
        }
        // Insert all Cases for all accounts.
        insert cases;

        return accts;
    }

    public static List<Account> createAccounts(Integer numAccts) {
        List<Account> accts = new List<Account>();

        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(FirstName='Test', LastName='Account'+ i, RecordTypeID =  personAccountRtID   );
            accts.add(a);
        }
        insert accts;

        return accts;
    }

     public static List<Account> createAccountsWithOwner(Integer numAccts) {
        List<Account> accts = new List<Account>();
        String interfaceUserId = Id.valueOf(String.valueOf([SELECT ID FROM User WHERE email = 'cubi@celine.fr' LIMIT 1].Id).subString(0, 15));
        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(FirstName='Test', LastName='Account'+ i, RecordTypeID =  personAccountRtID, OwnerId = interfaceUserId);
            accts.add(a);
        }
        insert accts;

        return accts;
    }

    /*
    ///  Custom Setting ///
    */
    public static CEL_Configurations__c createCustomSettings() {
        CEL_Configurations__c setting = new CEL_Configurations__c();
        String interfaceUserId = Id.valueOf(String.valueOf([SELECT ID FROM User LIMIT 1].Id).subString(0, 15));

        setting.cel_interface_user_id__c = interfaceUserId;
        setting.cel_gdpr_report_campaign__c = '';
        setting.cel_gdpr_report_case__c = '';
        setting.cel_gpdr_report_customer_card__c = '';
        setting.cel_gdpr_report_transactions__c = '';
        setting.cel_report_campaign_action__c = '';
        setting.cel_report_campaign_lines__c = '';
        setting.cel_report_campaign_members__c = '';
        setting.cel_report_campaign_transactions__c = '';
        setting.cel_task_open_status__c = 'LATE,TODO';


        insert setting;
        return setting;
    }

    public static CEL_unsubscribe__c createUnsubscribe(Account a) {
        CEL_unsubscribe__c u = new CEL_unsubscribe__c();
        u.cel_account_id__c = a.Id;
        u.cel_ext_ccmp_id__c = '123456';

        return u;
    }


    /*
    ///   Transactions   ///
    */

    public static List<Cel_Transaction__c> createTransactions(Integer numTransactions) {
        List<Account> accts = createAccounts(1);
        Account acc = accts.get(0);
        List<Cel_Transaction__c> transacs = new List<Cel_Transaction__c>();

        for (Integer k=0;k < numTransactions;k++) {
            transacs.add(new Cel_Transaction__c(/*Name = 'TestTransac'+ K,*/cel_transaction_real_date__c= date.today(), cel_AccountId__c = acc.Id, cel_transaction_accounting_date__c = System.Today()));
        }
        insert transacs;
        return transacs;
    }

    /*
    ///  Transcodification  ///
    */

    public static List<cel_transcodification__c> createTranscodifications(Integer numTranscos, String recordtypeID) {
        List<cel_transcodification__c> transcos = new List<cel_transcodification__c>();
        for(Integer k=0;k < numTranscos;k++){
            transcos.add(new cel_transcodification__c(Name = 'TestTransco'+ K, recordtypeId = recordtypeID));
        }
        insert transcos;
        return transcos;
    }

    /*
    ///  Stores  ///
    */

    public static List<Account> createStores(Integer numStores) {
        List<Account> storess = new List<Account>();
        for(Integer i=0;i<numStores;i++) {
            Account a = new Account(Name='Store'+ i, RecordTypeID =  storeRtID);
            storess.add(a);
        }
        insert storess;

        return storess;
    }

    /*
    ///  Individual  ///
    */

    public static Individual createIndividual(Account a) {
        Individual ind = new Individual();
        ind.cel_consent_log__c = a.Id;
        ind.cel_consent_status__c = CEL_Constants.consentStatus.get('OFF');
        ind.LastName = CEL_Constants.consentPurpose.get('CCM');
        ind.cel_Purpose__c = CEL_Constants.consentPurpose.get('CCM');
        ind.cel_start_date_consentment__c = Date.newInstance(2002, 5, 1);

        return ind;
    }

    public static Individual createIndividual() {
        Individual ind = new Individual();
        ind.cel_start_date_consentment__c = Date.newInstance(2002, 5, 1);
        ind.cel_Consent_Status__c = CEL_Constants.consentStatus.get('ON');
        ind.cel_Purpose__c = CEL_Constants.consentPurpose.get('ASM');
        ind.LastName = CEL_Constants.consentPurpose.get('ASM');
        ind.cel_type__c = CEL_Constants.consentType.get('Case');
        insert ind;
        return ind;
    }

    /*
    ///  Task  ///
    */

    public static Task createTask(Account account){
        Date birthdateOfCurrentYear = Date.today().addDays(3);
        Task taskToAdd = new Task();

        taskToAdd.OwnerId = account.OwnerId;
        taskToAdd.ActivityDate = birthdateOfCurrentYear.addDays(1);
        taskToAdd.Status = 'To Do';
        taskToAdd.Subject = 'test subject';
        taskToAdd.WhatId = account.Id;
        taskToAdd.Description = 'test template';

        insert taskToAdd;
        return taskToAdd;
    }

    public static User createUser(String profileName, String permsetName){
       return createUser (profileName, permsetName,null );
    }

    public static String getTestUniqueUserName(){
        return String.join(new List<String>{'test',EncodingUtil.convertToHex(Crypto.generateAesKey(128)).substring(0, 10),'@celine.fr'},'');
    }
    
    public static String getTestUniqueCeGidCubeCode(String prefix){
        return String.join(new List<String>{prefix ,EncodingUtil.convertToHex(Crypto.generateAesKey(128)).substring(0, 5)},'');
    }

    public static User createUser(String profileName, String permsetName, String spokenLanguage){
        Profile p = [SELECT Id FROM Profile WHERE Name=: profileName];

        User usr = new User(Username = 'apextestuser' + EncodingUtil.convertToHex(Crypto.generateAesKey(128)).substring(0, 10) + '@celine.fr.invalid',
                            LastName = 'Doe',
                            Email = EMAIL_TEST,
                            Alias = 'standt',
                            TimeZoneSidKey = 'Europe/Paris',
                            LocaleSidKey = 'en_US',
                            EmailEncodingKey = 'UTF-8',
                            LanguageLocaleKey = 'en_US',
                            cel_Code_CGID_of_store__c = getTestUniqueCeGidCubeCode('CEG_S'),
                            cel_UserCube_ID__c = getTestUniqueCeGidCubeCode('CUBE'),
                            ProfileId = p.Id,
                            IsActive =true,
                            cel_user_employee_status__c = 'ATE'
        );
        if (profileName == CEL_Constants.PROFILE_SALES_ASSOCIATE){
            usr.cel_CEGID_Retail_User_Code__c = getTestUniqueCeGidCubeCode('CEG_U');
        }
        if(!String.isEmpty(spokenLanguage)){
            usr.cel_Retail_User_Spoken_Language__c = spokenLanguage;
        }

        insert usr;

        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name =: permsetName];

        PermissionSetAssignment[] existingPset = [SELECT id, AssigneeId, PermissionSetId
        FROM PermissionSetAssignment
        WHERE AssigneeId =: usr.id AND PermissionSetId =: ps.id];

        if(existingPset.size() == 0){
            PermissionSetAssignment perm = new PermissionSetAssignment(AssigneeId = usr.id, PermissionSetId = ps.Id);
            insert perm;
        }
        return usr;
    }

    public static StaticResourceCalloutMock getStaticCalloutMock (String staticRessourceName){
        return getStaticCalloutMock(staticRessourceName, 200);
    }

    public static StaticResourceCalloutMock getStaticCalloutMock (String staticRessourceName, Integer  statusCode){
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource(staticRessourceName);
        mock.setStatusCode(statusCode);
        mock.setHeader('Content-Type', 'application/json');
        return mock;
    }

}