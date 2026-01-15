public class CCareController {

    //public static final ID CurrentUserId = UserInfo.getUserId();
    
    public static User getCurrentUser() {
        
        return [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];
    }
    
    @AuraEnabled
    public static List<task> GetTasksOfCurrentUser( string test ){
        
       return database.query( 'select id , type from task limit 20' );
      
        
    }
    
}