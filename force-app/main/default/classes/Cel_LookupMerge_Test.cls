@istest
public class Cel_LookupMerge_Test {
    
	@TestSetup  
    Static void CreateAccount() {
    
        List<String> accts = new List<STring>();
 		
        // Create common test accounts
        List<Account> testAccts = new List<Account>();
        
        Account master = new Account(FirstName='Master', LastName='Account', RecordTypeID =  CEL_Constants.peronAccountRtID , cel_creation_date__c = (date) date.today().addDays(2), 
                                     cel_nb_transactions_12_months__c = 100, cel_total_sales_12_months__c = 100+2 ,cel_birthdate_year__c=1994,cel_birthdate_month__c=1,cel_birthdate_day__c=11,
                    cel_firstname_2__c = 'FN test' , cel_lastname_2__c = 'LN test' , cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3', 
                    cel_addr_1_country__c = 'FRA' ,cel_PersonEmail__c ='merge@test.fr', cel_segmentation__c = 'VVIC');
        insert master ;
        
        for(Integer i=0;i<2;i++) {
            testAccts.add(new Account(FirstName='Slave', LastName='Account', RecordTypeID =  CEL_Constants.peronAccountRtID , cel_creation_date__c = (date) date.today().addDays(-1), cel_nb_transactions_12_months__c = 100,
                                      cel_total_sales_12_months__c = 100+2 ,cel_birthdate_year__c=1994,cel_birthdate_month__c=1,cel_birthdate_day__c=11,
                    cel_firstname_2__c = 'FN test' , cel_lastname_2__c = 'LN test' , cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3', 
                    cel_addr_1_country__c = 'FRA' ,cel_PersonEmail__c ='merge@test.fr', cel_potential_related_master__c = master.id , cel_ext_account_id__c ='Test'+i,
                     cel_merged_slaves_salesforce__c = 'Test'+i));
        
    	}
        insert testAccts; 
    }
        
     
    @isTest
    static void FetchClientTest() {
		Test.startTest();
        Account a = [SELECT Id, FirstName FROM Account WHERE Name='Master Account' LIMIT 1];
        List<Account> AccList =  MergeVICApexController.FetchClients(a.id);  
        Test.stopTest();
        
	    System.assertEquals('Master', a.FirstName, 'Account FirstName should be Master');
		System.assertEquals(3, AccList.size(), 'Size of AccList should be equal to 3');

        
    }
    
    @isTest
    static void testUpdateClientsTest() {
        
        Test.startTest();
        List<String> accts = new List<STring>();
		List<SObject> lookupsObjects = new List <SObject>();
        List<Account> lstb = [SELECT Id,PersonContactId,cel_desactivation_date__c,cel_customer_date_of_merge__c
                     FROM Account WHERE Name='Slave Account' ];
        Account a = [SELECT Id,PersonContactId,cel_merged_slaves_salesforce__c,cel_merged_slaves_CEGID__c 
                     FROM Account WHERE Name='Master Account' LIMIT 1];
		Task t = new Task (whatid = lstb.get(0).id );
       	Case c = new Case (AccountId = lstb.get(0).id);
        Campaign cm = new Campaign (name = 'Test', Clienteling_Actions_History__c = lstb.get(0).id);
        insert cm ;
        cel_Campaign_Member_Status__c cp = new cel_Campaign_Member_Status__c (cel_Member_Name__c = lstb.get(0).id , cel_Campaign__c = cm.id );
        et4ae5__Automated_Send__c triggerSend = new et4ae5__Automated_Send__c();
        insert triggerSend;
        et4ae5__IndividualEmailResult__c sfmc_imr =new et4ae5__IndividualEmailResult__c(et4ae5__Contact__c=lstb.get(0).PersonContactId, et4ae5__DateOpened__c=datetime.now().addhours(-48),et4ae5__TriggeredSendDefinition__c = triggerSend.id); 
        lookupsObjects.add(sfmc_imr);
        lookupsObjects.add(cp);
        lookupsObjects.add(t);
        lookupsObjects.add(c);
        Insert lookupsObjects ;
        accts.add(lstb.get(0).id);
        accts.add(lstb.get(1).id);
        String strJSON = JSON.serialize(a);
        MergeVICApexController.UpdateAccount(strJSON,accts);
        Test.stopTest();
        
        String mergedSlaves='';
        List<Account> accountSlave = [SELECT Id, cel_desactivation_date__c,cel_customer_date_of_merge__c,cel_merged_slaves_salesforce__c,cel_master_account_id__c,
                     cel_merged_slaves_CEGID__c FROM Account WHERE Name='Slave Account'];
        Account accounMaster = [SELECT Id, cel_merged_slaves_salesforce__c,cel_merged_slaves_CEGID__c 
                     FROM Account WHERE Name='Master Account' LIMIT 1];
      
      
            mergedSlaves +=  (string) accountSlave.get(0).cel_merged_slaves_salesforce__c+';';
            mergedSlaves += (string) accountSlave.get(0).id + ';'; 
            mergedSlaves +=  (string) accountSlave.get(1).cel_merged_slaves_salesforce__c+';';
            mergedSlaves += (string) accountSlave.get(1).id + ';'; 

	    System.assertEquals( dateTime.now().date(),accountSlave.get(0).cel_desactivation_date__c , 'Desactivation Date should be equal to today');
		System.assertEquals( Date.today(),accountSlave.get(0).cel_customer_date_of_merge__c.date() , 'Customer date of merge should be equal to Today');
        System.assertEquals( accounMaster.Id,accountSlave.get(0).cel_master_account_id__c , 'Slave_master account Id should be equal to master ID');
        System.assertEquals( mergedSlaves, accounMaster.cel_merged_slaves_salesforce__c , 'Master merged slaves should be slave merged slaves + slave account Id');

    }

}