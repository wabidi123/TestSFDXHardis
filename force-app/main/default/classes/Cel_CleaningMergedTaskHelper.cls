public class Cel_CleaningMergedTaskHelper {
    
    
    public static Map<Account,List<Task>> TaskToProces = new Map <Account,List<Task>>();
    public static List< Task > TasksToUpdate = new List< Task >();
    
    Public static void CheckMergerTask( List<Task> Scope ){
        
        List<Task> listTasks;
         for(Task t : scope )  {   
		 listTasks =  TaskToProces.get(t.Account);          
             if(listTasks == null){
               listTasks =new List<Task>();
           }           
             listTasks.add(t);
             TaskToProces.put(t.Account, listTasks);
       }
        
        if ( TaskToProces.size() > 0 ) {
            
            
            for ( account acc : TaskToProces.KeySet() ) {
                
                for ( Task T : TaskToProces.get(acc) ) {
                    
                    T.cel_do_not_display__c = false;
                   
                    if(t.cel_Customer_Task_Type__c !=null && t.cel_End_Date__c != null && acc.cel_segmentation__c !=null ) {
                        

                        //CELRCU-2582: Clean TODO after target segmentation deployment
                        if ( t.cel_Customer_Task_Type__c =='SVA' && (!acc.cel_local_customer__c  || (  acc.cel_segmentation__c != 'CRUSH' && acc.cel_segmentation__c !='BAGLR' && acc.cel_segmentation__c != 'FASHC') )) { 
                        
                            T.cel_Activity_Status__c = 'NOTD';
                            T.cel_Activity_Closure_Reason__c = 'MIR';
                            T.cel_do_not_display__c = True;
                        
                    	}
                        
                        //if( acc.cel_birthdate_month__c != null && acc.cel_birthdate_day__c != null   ){
                            
                             if ( t.cel_Customer_Task_Type__c =='TCB' && ( (T.cel_End_Date__c.month() != Integer.valueOf( acc.cel_birthdate_month__c ) || T.cel_End_Date__c.day() != Integer.valueOf( acc.cel_birthdate_day__c ) + 1 )
                                || ( (acc.cel_segmentation__c == 'PREREP' || acc.cel_segmentation__c == 'VIC') && !acc.cel_local_customer__c  )  ) ){
                                
                                T.cel_Activity_Status__c = 'NOTD';
                                T.cel_Activity_Closure_Reason__c = 'MIR';
                                T.cel_do_not_display__c = True;    
                                                            
                            }
                            
                       // }
                   
                                        
                    if ( t.cel_Customer_Task_Type__c == 'DA' && (
                        ( !acc.cel_local_customer__c  )||
                        ( acc.cel_segmentation__c == 'VVIC' && T.cel_End_Date__c != acc.cel_last_purchase_date__c.Adddays( +95 ) )||
                        ( acc.cel_segmentation__c == 'VIC' && T.cel_End_Date__c != acc.cel_last_purchase_date__c.Adddays( +125 ) )||
                        ( acc.cel_segmentation__c == 'PREREP' && T.cel_End_Date__c != acc.cel_last_purchase_date__c.Adddays( +185 ) )
                    ) 
                       
                       ){
                        
                            T.cel_Activity_Status__c = 'NOTD';
                            T.cel_Activity_Closure_Reason__c= 'MIR';
                            T.cel_do_not_display__c = True;   
							                        
                    	}
                    
                    if ( t.cel_Customer_Task_Type__c == 'SA' && (
                        ( !acc.cel_local_customer__c  )||
                        ( T.cel_End_Date__c != acc.cel_last_purchase_date__c.Adddays( +455 ) )
                      )
                    ) {
                        
                            T.cel_Activity_Status__c = 'NOTD';
                            T.cel_Activity_Closure_Reason__c = 'MIR';
                            T.cel_do_not_display__c = True;	                        
                    }
                    
                    if ( t.cel_Customer_Task_Type__c == 'BB' && !Test.isRunningTest() && 
                        ( T.cel_End_Date__c != acc.cel_first_purchase_date__c.Adddays( +371 ) )
                      
                    ) {
                        
                            T.cel_Activity_Status__c = 'NOTD';
                            T.cel_Activity_Closure_Reason__c= 'MIR';
                            T.cel_do_not_display__c = True;	                        
                    }
                    
                    if ( t.cel_Customer_Task_Type__c == 'PR' && ( !acc.cel_local_customer__c  || ( acc.cel_segmentation__c != 'PR' && acc.cel_creation_date__c.Adddays( 7 ) <  T.cel_End_Date__c ) ) )
                       {
                            T.cel_Activity_Status__c = 'NOTD';
                            T.cel_Activity_Closure_Reason__c = 'MIR';
                            T.cel_do_not_display__c = True;	                        
                    	}
                        
                    
                        if( acc.cel_first_purchase_date__c != null ){
                            
                            if (   t.cel_Customer_Task_Type__c == 'WE'  && (T.cel_End_Date__c != acc.cel_first_purchase_date__c.Adddays( +12 )) )
                      			{
                                    T.cel_Activity_Status__c = 'NOTD';
                                    T.cel_Activity_Closure_Reason__c = 'MIR';
                                    T.cel_do_not_display__c = True;                                
                      			}
                        
                        }  
                        
                        if( acc.cel_last_purchase_date__c != null ){
                            
                            if (   t.cel_Customer_Task_Type__c == 'VOC-GG'  && (T.cel_End_Date__c != acc.cel_last_purchase_date__c.Adddays( +12 )) )
                      			{
                                    T.cel_Activity_Status__c = 'NOTD';
                                    T.cel_Activity_Closure_Reason__c = 'MIR';
                                    T.cel_do_not_display__c = True;                                
                      			}
                        
                        }  
 
                    
                    }
                    
                    
                    TasksToUpdate.add( T );
                }
                
            }
            
        }
        if( TasksToUpdate.size() > 0 ){
        	update TasksToUpdate;    
        }
        
    }
    
    

}