@isTest(SeeAllData=true)
public class MergeMasterSlavesTest {

    static ID personAccountRtID = CEL_Constants.peronAccountRtID;
    static ID slavePersonAccountRtID = CEL_Constants.slavePersonAccountRtID;
	 @isTest
    static void testMergeOptinFields() {
        Account aDig = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 1,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_line_3__c = 'addr3l3',
            cel_addr_1_line_4__c = 'addr4l4',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_city__c = 'PARIS',
            cel_ext_account_id__c = 'DIGTU000128',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_optin_sms__c = false,
            cel_do_not_email__c = false,
            cel_merged_slaves_salesforce__c = 'aaaaa',
            cel_merged_slaves_CEGID__c = 'bbbbb',
            cel_email_validity__c = true,
            cel_email_2__c = 'merge2@test.fr',
            cel_second_email_validity__c = true,
            cel_addr_1_validity__c = true,
            cel_is_eco_guest__c =  true
        );
        Account aWCS = new Account(
            FirstName = 'Test2',
            cel_origine__c = 'WCS',
            LastName = 'Account2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(1),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 1,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr2l2',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_line_3__c = 'addr3l3',
            cel_addr_1_line_4__c = 'addr4l4',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_city__c = 'PARIS',
            cel_optin_sms__c = true,
            cel_do_not_email__c = true,
            cel_ext_account_id__c = 'CHTU000714',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_line_id__c = 'sLine',
            cel_wechat_id__c = 'sWechat',
            cel_FLEN__c = 'OTHR',
            cel_firstname_local_2__c = 'sFirstLocal2',
            cel_lastname_local_2__c ='sLastLocal2',
            cel_is_eco_guest__c = false,
            cel_merged_slaves_CEGID__c = 'aaaa',
            cel_merged_slaves_salesforce__c = 'bbbb',
            cel_email_validity__c = true,
            cel_second_email_validity__c = true,
            cel_email_2__c = 'merge2@test.fr',
            PersonHomePhone = '123456',
            PersonMobilePhone = '123456',
            PersonOtherPhone = '123456',
            cel_passeport_number__c = '123456',
            cel_passeport_expiry_date__c = date.today().addDays(+120)
        );
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));

        insert aDig;
        Id[] fixedSearchResults = new List<Id>{ aDig.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert aWCS;
        List<Account> masterccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000128'
        ];
        List<Account> slaveccts = [
            SELECT Id, RecordTypeId, FirstName, LastName, cel_firstname_2__c, cel_do_not_email__c, cel_optin_sms__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714'
        ];

        //Test Merged optin fields to the master from highest ranked slave
        System.assertEquals(1, masterccts.size());
        System.assertEquals(personAccountRtID, masterccts.get(0).RecordTypeID);
        System.assertEquals(true, masterccts.get(0).cel_optin_sms__c);
        System.assertEquals(true, masterccts.get(0).cel_do_not_email__c);
        System.assertEquals(1, slaveccts.size());
        System.assertEquals(slavePersonAccountRtID, slaveccts.get(0).RecordTypeID);
        Test.stopTest();
    }

	@isTest
    static void setPremiumAccounts (){
         Account aDig = new Account(
            FirstName = 'Test',
            LastName = 'Account',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(2),
            cel_nb_transactions_12_months__c = 100,
            cel_total_sales_12_months__c = 100 + 2,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 1,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr1l1',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_line_3__c = 'addr3l3',
            cel_addr_1_line_4__c = 'addr4l4',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_city__c = 'PARIS',
            cel_ext_account_id__c = 'DIGTU000128',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_optin_sms__c = false,
            cel_do_not_email__c = false,
            cel_merged_slaves_salesforce__c = 'aaaaa',
            cel_merged_slaves_CEGID__c = 'bbbbb',
            cel_email_validity__c = true,
            cel_second_email_validity__c = true,
            cel_is_eco_guest__c =  true
        );

        Account aWCS = new Account(
            FirstName = 'Test2',
            cel_origine__c = 'WCS',
            LastName = 'Account2',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_creation_date__c = (date) date.today().addDays(1),
            cel_nb_transactions_12_months__c = 90,
            cel_total_sales_12_months__c = 100,
            cel_birthdate_year__c = 1994,
            cel_birthdate_month__c = 1,
            cel_birthdate_day__c = 11,
            cel_firstname_2__c = 'FN test',
            cel_lastname_2__c = 'LN test',
            cel_addr_1_line_1__c = 'addr2l2',
            cel_addr_1_line_2__c = 'addr2l2',
            cel_addr_1_line_3__c = 'addr3l3',
            cel_addr_1_line_4__c = 'addr4l4',
            cel_addr_1_zipcode__c = 'zip3l3',
            cel_addr_1_city__c = 'PARIS',
            cel_optin_sms__c = true,
            cel_do_not_email__c = true,
            cel_ext_account_id__c = 'CHTU000714',
            cel_addr_1_country__c = 'FRA',
            cel_PersonEmail__c = 'merge@test.fr',
            cel_line_id__c = 'sLine',
            cel_wechat_id__c = 'sWechat',
            cel_FLEN__c = 'OTHR',
            cel_firstname_local_2__c = 'sFirstLocal2',
            cel_lastname_local_2__c ='sLastLocal2',
            cel_is_eco_guest__c = false,
            cel_merged_slaves_CEGID__c = 'aaaa',
            cel_merged_slaves_salesforce__c = 'bbbb',
            cel_email_validity__c = true,
            cel_second_email_validity__c = true,
            PersonHomePhone = '123456',
            PersonMobilePhone = '123456',
            PersonOtherPhone = '123456',
            cel_passeport_number__c = '123456',
            cel_passeport_expiry_date__c = date.today().addDays(+120),
            cel_segmentation__c = 'VIC',
            cel_addr_1_validity__c = true,
            cel_know_your_client_SA_ID__c = 'USER1225448'
        );
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, Cel_DataFactoryForTests.getStaticCalloutMock('CALLOUT_GOOGLE_API_OK'));

        insert aDig;
        Id[] fixedSearchResults = new List<Id>{ aDig.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert aWCS;
        List<Account> masterccts = [
            SELECT Id, cel_potential_related_master__c, cel_potential_duplicates_identified__c
            FROM Account
            WHERE cel_ext_account_id__c = 'DIGTU000128'
        ];
        List<Account> slaveccts = [
            SELECT Id, cel_potential_master__c, cel_potential_duplicates_identified__c
            FROM Account
            WHERE cel_ext_account_id__c = 'CHTU000714'
        ];
        System.assertEquals(slaveccts.get(0).Id, masterccts.get(0).cel_potential_related_master__c ,'Master potential related should be equal to slave ID !!!');
        System.assertEquals(true, masterccts.get(0).cel_potential_duplicates_identified__c ,'Master potential duplicates should be true !!!');
        System.assertEquals(true, slaveccts.get(0).cel_potential_master__c ,'Slave potential master should be true !!!');
        System.assertEquals(true, slaveccts.get(0).cel_potential_duplicates_identified__c ,'Slave potential duplicates should be true !!!');
        Test.stopTest();
    }

    @istest
    static void TestMergeCases() {
        Account masterAccount = new Account(
            FirstName = 'Test',
            LastName = 'Accountmerge',
            cel_ext_account_id__c = 'ext00001',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            PersonHomePhone = '123456'
        );
        Account slaveAccount = new Account(
            FirstName = 'Test',
            LastName = 'Accountmerge',
            cel_ext_account_id__c = 'ext000002',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            cel_line_channel_id__c = 'LineChanne10',
            cel_line_retail_id__c = 'TESTLINERETAILID' ,
            cel_kakao_retail_id__c = 'TESTKAKAORETAILID'
        );
        Test.startTest();
        insert masterAccount;
        insert slaveAccount;

        Id[] fixedSearchResults = new List<Id>{ masterAccount.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        Case caseA = new Case(
            recordtypeid = CEL_Constants.caseCCareID,
            cel_ccare_pricing_proposal_P1_local__c = 1,
            cel_advisor_name__c = 'case to test merge',
            AccountId = slaveAccount.id
        );
        insert caseA;
        slaveAccount.PersonHomePhone = '123456';
        slaveAccount.cel_know_your_client_SA_ID__c = 'USER125548';
        slaveAccount.cel_know_your_client__c = true;
        update slaveAccount;
        Account mergedaccount = [
            SELECT id, name, PersonHomePhone, cel_know_your_client_SA_ID__c, cel_know_your_client__c, cel_line_channel_id__c, cel_line_retail_id__c, cel_kakao_retail_id__c, (SELECT id FROM Cases)
            FROM Account
            WHERE cel_ext_account_id__c = 'ext00001'
            LIMIT 1
        ];
        Account AccountTobeSlave = [
            SELECT id, name, PersonHomePhone,RecordType.name, (SELECT id FROM Cases)
            FROM Account
            WHERE cel_ext_account_id__c = 'ext000002'
            LIMIT 1
        ];
        System.assertEquals(AccountTobeSlave.Cases.size(), 0, ' cases should passed To master');
        System.assertEquals(AccountTobeSlave.RecordType.name,'Slave', 'Account should passed To Slave');
        System.assertEquals(mergedaccount.Cases.size(), 1, ' cases should be merged');

        //test for the know your Client KYC #3183
        System.assertEquals('USER125548', mergedaccount.cel_know_your_client_SA_ID__c , 'cel_know_your_client_SA_ID__c should be filled');
        System.assertEquals(true, mergedaccount.cel_know_your_client__c , 'Client SA ID is known');
        System.assertEquals('LineChanne10', mergedaccount.cel_line_channel_id__c , 'Channel ID must be filled');
        System.assertEquals(slaveAccount.cel_line_retail_id__c, mergedaccount.cel_line_retail_id__c , 'Line retail ID must be filled');
        System.assertEquals(slaveAccount.cel_kakao_retail_id__c, mergedaccount.cel_kakao_retail_id__c , 'Kakao retail ID must be filled');
        Test.stopTest();
    }
    @istest
    static void TestMergeSizeField() {
        Account masterAccount = new Account(
            FirstName = 'Test',
            LastName = 'TestMerge',
            cel_ext_account_id__c = 'A0001',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            PersonHomePhone = '123456'
        );
        Account slaveAccount = new Account(
            FirstName = 'Test',
            LastName = 'TestMerge',
            cel_ext_account_id__c = 'A0002',
            RecordTypeID = CEL_Constants.peronAccountRtID,
            PersonHomePhone = '123456',
            cel_rtw_top__c = 'RTC',
            cel_top_knitwear__c='KAA',
            cel_rtw_bottom__c = 'CAR',
            cel_belts_size__c = '55',
            cel_shoes__c = 'FAA'
        );
        Test.startTest();
        insert masterAccount;

        Id[] fixedSearchResults = new List<Id>{ masterAccount.Id };
        Test.setFixedSearchResults(fixedSearchResults);
        insert slaveAccount;

        Account mergedaccount = [
            SELECT id, name, PersonHomePhone,cel_rtw_top__c ,cel_top_knitwear__c ,cel_rtw_bottom__c ,cel_belts_size__c ,cel_shoes__c
            FROM Account
            WHERE cel_ext_account_id__c = 'A0001'
            LIMIT 1
        ];
        Account AccountSlave = [
            SELECT id, name, PersonHomePhone,cel_rtw_top__c,RecordType.name,cel_top_knitwear__c ,cel_rtw_bottom__c ,cel_belts_size__c ,cel_shoes__c
            FROM Account
            WHERE cel_ext_account_id__c = 'A0002'
            LIMIT 1
        ];
        System.assertEquals(AccountSlave.RecordType.name,'Slave', 'Account should passed To Slave');

        System.assertEquals(AccountSlave.cel_rtw_top__c, mergedaccount.cel_rtw_top__c , 'Top Shirt ID must be filled');
        System.assertEquals(AccountSlave.cel_top_knitwear__c, mergedaccount.cel_top_knitwear__c , 'Top Knitwear must be filled');
        System.assertEquals(AccountSlave.cel_rtw_bottom__c, mergedaccount.cel_rtw_bottom__c , 'RTW Bottom must be filled');
        System.assertEquals(AccountSlave.cel_belts_size__c, mergedaccount.cel_belts_size__c , 'Belt must be filled');
        System.assertEquals(AccountSlave.cel_shoes__c, mergedaccount.cel_shoes__c , 'Shoes must be filled');

        Test.stopTest();
    }

}