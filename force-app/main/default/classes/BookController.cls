public class BookController {
    @AuraEnabled
    public static List<task> getBooksByAllCategories(){
        
        List<task> categeroy = [Select  id,subject from task ];
        return categeroy;
    } 
    
    @AuraEnabled
    public static List<task> getBooksCategories(){
        List<task> categeroy = [Select  id,subject from task ];
        return categeroy;
    }
    @AuraEnabled
    public static List<TASK> getBooks(Integer limits , Integer offsets){
        System.debug('limits'+limits);
        System.debug('offsets'+offsets);
        Integer intlimits = integer.valueof(limits);
        Integer intoffsets = integer.valueof(offsets);
        
        List<task> books = [Select id,subject from task  Order by subject Limit :intlimits Offset :intoffsets ];
        System.debug(books.size());
        return books;
    } 
    
    @AuraEnabled
    public static void setBookStatus(String status , List<task> books){
        System.debug('--'+status);
        System.debug('--books --'+books);
        for( task b :books){
            b.subject = status ;
        }
        
        update books;
    } 
    
    @AuraEnabled
    public static Integer getTotalCount(){
        AggregateResult results = [select  count(Id) total  from task ];
        Integer total =(Integer)results.get('total') ; 
        return total;
    } 
    @AuraEnabled
    public static void deleteBooks(String ids ){
        Delete [Select id from task  where  id=:ids];
    } 
    
    
}