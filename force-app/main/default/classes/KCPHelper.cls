public with sharing class KCPHelper {
    public static string getPaymentType(Payment payment) {
        switch on payment.PaymentMethod.ImplementorType {
            when 'CardPaymentMethod' {
                return 'ACC';
            }
            when 'DigitalWallet' {
                return 'ACC';
            }
            when 'AlternativePaymentMethod' {
                return 'RBT';
            }
            when else {
                return '';
            }
        }
    }
}