@isTest
public class GetDuplicatedTriggerCallsBatchTest {

    @isTest
    Static void BatchDuplicatesTest(){
        
        List< List<string> > FieldListScenarioAddress =  Cel_DataFactoryForTests.DuplicationFieldListScenarioAddress();
        List< string > FieldListScenario =  Cel_DataFactoryForTests.DuplicationFieldListScenario();
        List<account> InsertedAccounts = Cel_DataFactoryForTests.createAccountsForDuplicationTests(3);
        
        Test.startTest();
         Database.executeBatch(new GetDuplicatedTriggerCallsBatch( InsertedAccounts  , FieldListScenario , FieldListScenarioAddress ) );
    	Test.stopTest();
    }
    
}