global class CEL_Batch_Anonymize_PIPL_Account implements Database.Batchable<sObject> {
    list<string> origin = new List<String>();
    DateTime startDate = Date.today();
    DateTime endDate = Datetime.now();

    list<Account> accountToUapdate = new List<Account>();
    global CEL_Batch_Anonymize_PIPL_Account() {
    }
    global CEL_Batch_Anonymize_PIPL_Account(list<string> OriginToExclude) {
        origin = OriginToExclude;
    }
    global CEL_Batch_Anonymize_PIPL_Account(list<string> OriginToExclude, DateTime startDateIn, DateTime endDateIn) {
        origin = OriginToExclude;
        startDate = startDateIn;
        endDate = endDateIn;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT
                    Id,
                    FirstName,
                    LastName,
                    cel_PersonEmail__c,
                    cel_email_validity__c,
                    PersonMobilePhone,
                    cel_mobile_validity__c,
                    cel_customer_union_ID__c,
                    cel_birthdate_day__c,
                    cel_birthdate_month__c,
                    cel_birthdate_year__c,
                    cel_privacy_policy_consent__c,
                    cel_cross_border_data_transfer_consent__c,
                    cel_origine__c,
                    cel_anonymization_date__c
                FROM Account
                WHERE
                    cel_anonymization_date__c = NULL
                    AND cel_cross_border_data_transfer_consent__c = 'N'
                    AND cel_privacy_policy_consent__c IN ('N', 'Y')
                    AND cel_origine__c NOT IN :origin
                    AND RecordType.Name = 'master'
                    AND CreatedDate >= :startDate
                    AND CreatedDate <= :endDate
            ]
        );
    }

    global void execute(Database.BatchableContext BC, List<Account> items) {
        long dt = Datetime.now().getTime();
        for (Account aAccount : items) {
            if (aAccount.cel_privacy_policy_consent__c == 'Y' && aAccount.cel_cross_border_data_transfer_consent__c == 'N') {
                aAccount.FirstName = String.join(new List<String>{ 'PIPL_CN', dt.format() }, '_');
                aAccount.LastName = aAccount.FirstName;
            } else if (aAccount.cel_privacy_policy_consent__c == 'N' && aAccount.cel_cross_border_data_transfer_consent__c == 'N') {
                aAccount.FirstName = String.join(new List<String>{ 'GUEST', dt.format() }, '_');
                aAccount.LastName = String.join(new List<String>{ 'ECOCHINA', dt.format() }, '_');
            }
            Anonymize(aAccount);
            accountToUapdate.add(aAccount);
        }
        if (accountToUapdate.size() > 0) {
            update accountToUapdate;
        }
    }
    global void finish(Database.BatchableContext BC) {
        System.debug('================= FINISH ====================');
    }

    public static void Anonymize(Account aAccount) {
        if (String.isNotBlank(aAccount.cel_PersonEmail__c)) {
            aAccount.cel_PersonEmail__c = aAccount.cel_PersonEmail__c.replace(aAccount.cel_PersonEmail__c.SubstringBefore('@'), 'noemail');
        }
        if (aAccount.PersonMobilePhone != null) {
            Integer mid = (aAccount.PersonMobilePhone.length() - 1) / 2;
            aAccount.PersonMobilePhone = aAccount.PersonMobilePhone.replace(aAccount.PersonMobilePhone.Substring(mid, mid + 4), '****');
        }
        aAccount.cel_email_validity__c = false;
        aAccount.cel_mobile_validity__c = false;
        aAccount.cel_customer_union_ID__c = null;
        aAccount.cel_birthdate_day__c = null;
        aAccount.cel_birthdate_month__c = null;
        aAccount.cel_birthdate_year__c = null;
        aAccount.cel_anonymization_date__c = dateTime.now();
    }
}