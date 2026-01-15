public Class CheckRecursiveUpdate {
    public static boolean run = true;
    public static boolean runUpdate = true;
    
    public static boolean runOnce(){
    if(run){
     run=false;
     return true;
    }else{
        return run;
 		}
    }
    
    public static boolean runUpdateOnce(){
    if(runUpdate){
     runUpdate=false;
     return true;
    }else{
        return runUpdate;
 		}
    }
}