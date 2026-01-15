@isTEST
public class Cel_CleaningMergedTaskHelperTest {

    @isTest
    private static void WhenStartCalled_ShouldNotFail(){
    	
       List<Task> ListTasksToTest = Cel_DataFactoryForTests.createAccountsWithTaskForHelper( 2 , 1 );
       Cel_CleaningMergedTaskHelper.CheckMergerTask( ListTasksToTest );
    }
    
}