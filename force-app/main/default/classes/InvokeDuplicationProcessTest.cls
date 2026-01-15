@isTest
public class InvokeDuplicationProcessTest {

      @isTest
    private static void InvokeDuplication(){
    	
      List< List<string> > FieldListScenarioAddress =  Cel_DataFactoryForTests.DuplicationFieldListScenarioAddress();
      List< string > FieldListScenario =  Cel_DataFactoryForTests.DuplicationFieldListScenario();
      List<account> InsertedAccounts = Cel_DataFactoryForTests.createAccountsForDuplicationTests(3);
      InvokeDuplicationProcess.DetectSortAndMerge( InsertedAccounts , FieldListScenario , FieldListScenario , FieldListScenarioAddress );
    }
    
}