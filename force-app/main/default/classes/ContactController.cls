// ContactController.cls
public with sharing class ContactController {
    @AuraEnabled(cacheable=true)
    public static List<account> getContactList() {
        return [
            SELECT Id, Name, firstname , lastname
            FROM account
            LIMIT 200
        ];
    }
}