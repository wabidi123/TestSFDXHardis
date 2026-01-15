global class CEL_AsyncUpdateUser implements Queueable {
    
    List<User> usersToProceed = new List<User> ();
    
    global CEL_AsyncUpdateUser (list<User> Users) {
        This.usersToProceed.addall(Users);
    }
    
    public void execute(QueueableContext context) {
      List<User> UsersToDesactivate = new List <User>();
        
        for(User u: usersToProceed) {
            u.isactive = false ;  
            UsersToDesactivate.add(u) ;
        }
        if (UsersToDesactivate.Size() > 0) {
       	 Update UsersToDesactivate ;
        }               
    }
}