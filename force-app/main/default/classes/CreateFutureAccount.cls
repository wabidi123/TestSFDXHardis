public class CreateFutureAccount {
        
        public static void insertUser() {
                Account a = new Account(FirstName='Test111', LastName='Account111', RecordTypeID =  CEL_Constants.peronAccountRtID , cel_creation_date__c = (date) date.today(), cel_No_transactions_18Months__c = 10, cel_total_sales_18_months__c = 1000000 ,
                    cel_firstname_2__c = 'FN test' , cel_lastname_2__c = 'LN test' , cel_addr_1_line_1__c = 'addr1l1',cel_addr_1_line_2__c = 'addr2l2',cel_addr_1_zipcode__c = 'zip3l3', 
                    cel_addr_1_country__c = 'FRA' ,cel_PersonEmail__c ='merge@test.fr');
        			insert a;
        }
}