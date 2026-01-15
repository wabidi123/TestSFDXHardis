@isTest
public class ObjectUtilDuplicatedTEST {
    @isTest
    static void TestGetDuplicatesClass() {
        List<string> FieldListScenario = Cel_DataFactoryForTests.DuplicationFieldListScenario();
        List<string> FieldListWithFnLn = FieldListScenario;
        FieldListWithFnLn.add('cel_firstname_2__c');
        FieldListWithFnLn.add('cel_lastname_2__c');
        FieldListWithFnLn.add('FirstName');
        FieldListWithFnLn.add('LastName');
        List<List<string>> FieldListScenarioAddress = Cel_DataFactoryForTests.DuplicationFieldListScenarioAddress();
        List<account> AccountsTestWith = Cel_DataFactoryForTests.createAccountsForDuplicationTests(4);
        CreateLookUp(AccountsTestWith.get(0));
        AccountsTestWith.add(Cel_DataFactoryForTests.CreateAccountWithLookUps());

        Map<string, set<string>> TestMap = ObjectUtilDuplicated.GetMapOfValues(FieldListWithFnLn, AccountsTestWith);
        ObjectUtilDuplicated.ReturnSimilartRecordIDScopeAndTriggerNew(AccountsTestWith[0], AccountsTestWith);
        ObjectUtilDuplicated.ListToString(FieldListScenario, TestMap);
        ObjectUtilDuplicated.DynamicQueryForSlavesAccounts(FieldListScenario);
        ObjectUtilDuplicated.DuplicationFieldListScenario();
        ObjectUtilDuplicated.DuplicationFieldListScenarioAddress();
        String query = ObjectUtilDuplicated.DynamicQueryForDuplicatesWithFirstNameLastName(FieldListScenario, TestMap, FieldListScenarioAddress);
        List<Account> accts = Database.query(query);
        accts.get(0).SlaveMaster_Similar_Vlues__c = null;
        accts.get(0).cel_Similar_To_ID__c = null;
        accts.get(0).Slave_or_Master__c = 'Master';
        accts.get(0).Similar_Address__c = null;
        accts.get(0).cel_addr_1_validity__c = true;
        accts.get(0).cel_birthdate_day__c = 30;
        accts.get(0).cel_birthdate_month__c = 1;
        accts.get(0).cel_birthdate_year__c = 2000;
        List<Account> updateAccForSimilarIDList = new List<Account>();
        updateAccForSimilarIDList.add(accts.get(0));
        ObjectUtilDuplicated.MapValuesToString(
            FieldListScenarioAddress,
            FieldListScenario,
            (Map<string, object>) JSON.deserializeUntyped(JSON.serialize(accts.get(0)))
        );
        ObjectUtilDuplicated.MapValuesAddressToString(
            FieldListScenarioAddress,
            (Map<string, object>) JSON.deserializeUntyped(JSON.serialize(accts.get(0)))
        );
        ObjectUtilDuplicated.ReturnSimilartRecordIDScopeAndTriggerNew(accts.get(0), updateAccForSimilarIDList);
        Map<String, List<account>> DuplicatesMap = ObjectUtilDuplicated.ReturnMapOfDuplicates(updateAccForSimilarIDList);
        ObjectUtilDuplicated.SortAndElectMaster(DuplicatesMap, FieldListScenarioAddress);
        List<ComparingMasterSlave> SortedSimilarAccounts = ObjectUtilDuplicated.SortMasterSlave(updateAccForSimilarIDList);
        ObjectUtilDuplicated.CheckDuplicateId(updateAccForSimilarIDList);
        List<String> ls1 = new List<String>();
        ls1.add('cel_addr_1_line_1__c');
        ls1.add('_addr_1_');
        ObjectUtilDuplicated.CheckAddress(accts.get(0), ls1);
        ObjectUtilDuplicated.AddOtherAddressToMaster(1, DuplicatesMap, accts.get(0), FieldListScenarioAddress);
        ObjectUtilDuplicated.AddAddressToMaster(DuplicatesMap, accts.get(0), FieldListScenarioAddress, 1, 'ALL');
        ObjectUtilDuplicated.MergeFromFirstSlave(SortedSimilarAccounts, FieldListScenarioAddress);
        Set<String> BirthdateSet = new Set<String>();
        BirthdateSet.add('30;1;2000');
        BirthdateSet.add('30;1;2002');
        ObjectUtilDuplicated.MergeBirthDate(accts.get(0), BirthdateSet);
    }
    static void CreateLookUp(Account acc) {
        Task c = new Task(whatid = acc.id, cel_Customer_Task_Type__c = 'WP');
        insert c;
        cel_Transaction__c t = new cel_Transaction__c(cel_AccountId__c = acc.id);
        insert t;
        cel_VOC_Feedback__c v = new cel_VOC_Feedback__c(recordTypeId = CEL_Constants.salesVocRecordType, cel_related_customer__c = acc.id);
        insert v;
        event ev = new event(ActivityDateTime = Date.newInstance(2020, 1, 18), DurationInMinutes = 22, WhatId = acc.id);
        insert ev;
        Case ca = new Case(AccountId = acc.Id, RecordTypeID = CEL_Constants.caseClaimRtID);
        insert ca;
        Campaign cm = new Campaign(name = 'Test', Clienteling_Actions_History__c = acc.id);
        insert cm;
        cel_Campaign_Member_Status__c cp = new cel_Campaign_Member_Status__c(cel_Member_Name__c = acc.id, cel_Campaign__c = cm.id);
        insert cp;
    }
}