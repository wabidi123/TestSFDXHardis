/**
 * @description       : Classe generer jeu de test
 * @author            : Quentin Debaudringhien
 * @group             :
 * @last modified on  : 24-04-2025
 * @last modified by  : Quentin Debauaudringhien
 * Modifications Log
 * Ver   Date         Author                   Modification
 * 1.0   04-08-2022   Quentin Debaudringhien   Initial Version
  * Ticket : CELOMS-1827 [PRE ORDER][LOT 2] : create PE for PRE ORDER process
 **/
@isTest
public class CEL_OMS_TestDataFactory {
    public static final String salesChannel_CSC = 'CSC';
    public static final String salesChannel_ECommerce = 'E-Commerce';
    public static final String salesChannel_Seamless = 'Seamless';
    public static final String username = 'interface.talend.test@celine.fr';
    public static final String status_KO = 'KO';
    public static final String status_OK = 'OK';
    public static final String EXTERNAL_SALES_REFERENCE = 'testexternalSaleReference';

    static ID personAccountRtID = CEL_OMS_Constants.personAccountRtID;
    static ID userInterfaceProfileId = [SELECT Id FROM Profile WHERE Name = 'API Integration User'][0].Id;

    //PaymentMethod Type
    public enum PaymentMethod {
        DIGITAL_WALLET,
        CARD_PAYMENT_METHOD,
        ALTERNATIVE_PAYMENT_METHOD
    }

    //Saleschannel Type
    public enum Channel {
        E_COMMERCE,
        CSC,
        SEAMLESS
    }

    public static User createInterfaceUserWithPermissions(String currencyIsoCode) {
        User u = new User();
        u.Alias = 'TALENDT';
        u.cel_Code_CGID_of_store__c = 'CEL01';
        u.ProfileId = userInterfaceProfileId;
        u.cel_UserCube_ID__c = 'TALENDT';
        u.CommunityNickname = 'TALEND PRD TEST';
        u.CompanyName = 'Celine - Talend';
        u.CurrencyIsoCode = currencyIsoCode;
        u.DefaultCurrencyIsoCode = currencyIsoCode;
        u.Email = username;
        u.EmailEncodingKey = 'ISO-8859-1';
        u.IsActive = true;
        u.LanguageLocaleKey = 'fr';
        u.LastName = 'TALEND TEST';
        u.LocaleSidKey = 'fr_FR_EURO';
        u.Username = username;
        u.TimeZoneSidKey = 'Europe/Paris';
        insert u;

        PermissionSet pSetIntegration = [SELECT Id FROM PermissionSet WHERE Name = 'API_Integration_User'][0];
        PermissionSetAssignment pSetIntegrationAssign = new PermissionSetAssignment(PermissionSetId = pSetIntegration.Id, AssigneeId = u.Id);
        insert pSetIntegrationAssign;

        PermissionSetGroup pSetGroupOMS = [SELECT Id FROM PermissionSetGroup WHERE DeveloperName = 'Celine_OMS_permission_group_admin'][0];
        Test.calculatePermissionSetGroup(pSetGroupOMS.Id);
        PermissionSetAssignment pSetGroupOMSAssign = new PermissionSetAssignment(PermissionSetGroupId = pSetGroupOMS.Id, AssigneeId = u.Id);
        insert pSetGroupOMSAssign;
        System.runAs(u) {
            CEL_Screenflow_Bypass__c customSetting = new CEL_Screenflow_Bypass__c();
            customSetting.cel_origin__c = 'Profil';
            customSetting.cel_bypass_vr__c = true; 
            insert customSetting;
        }
        return u;
    }
    public static EmailTemplate createAndInsertEmailTemplate(String name, String developerName) {
        EmailTemplate emailTemplate = new EmailTemplate(
            isActive = true,
            Name = name,
            DeveloperName = developerName,
            TemplateType = 'text',
            FolderId = UserInfo.getUserId(),
            Subject = 'Subject test',
            HtmlValue = '<html><body>Test Lightning Email</body></html>',
            Body = 'Test Lightning Email'
        );
        insert emailTemplate;
        return emailTemplate;
    }
    public static contentVersion createAndInsertContentVersion(String title, String pathOnClient, String versionData) {
        ContentVersion contentVersion = new ContentVersion(
            ContentLocation = 'S',
            CurrencyIsoCode = 'EUR',
            IsAssetEnabled = true,
            IsMajorVersion = true,
            Origin = 'C',
            SharingOption = 'A',
            SharingPrivacy = 'N',
            Title = title,
            PathOnClient = pathOnClient,
            VersionData = Blob.valueOf(versionData)
        );
        insert contentVersion;
        return contentVersion;
    }

    public static void insertAllOrderRelatedDatas(String currencyIsoCode) {
        User u = CEL_OMS_TestDataFactory.createInterfaceUserWithPermissions(currencyIsoCode);
        System.runAs(u) {
            List<cel_transcodification__c> transco = CEL_OMS_TestDataFactory.insertTranscoRecord();
            List<Account> lAccounts = CEL_OMS_TestDataFactory.createAccounts(1);
            SalesChannel salesChannel = CEL_OMS_TestDataFactory.insertSalesChannel();
            Id priceBook = Test.getStandardPricebookId();
            Product2 shippingProductHD = CEL_OMS_TestDataFactory.insertOrderShippingProduct('ExpressTestHD');
            Product2 shippingProductCC = CEL_OMS_TestDataFactory.insertOrderShippingProduct('ExpressTestCC');
            Product2 shippingProductTA = CEL_OMS_TestDataFactory.insertOrderShippingProduct('ExpressTestTA');
            PriceBookEntry shippingPriceHD = CEL_OMS_TestDataFactory.insertOrderShippingPrice(priceBook, shippingProductHD);
            PriceBookEntry shippingPriceCC = CEL_OMS_TestDataFactory.insertOrderShippingPrice(priceBook, shippingProductCC);
            OrderDeliveryMethod orderDeliveryMethodHD = CEL_OMS_TestDataFactory.insertOrderDeliveryMethod(
                shippingProductHD,
                'ExpressTestHD',
                'HD',
                true
            );
            OrderDeliveryMethod orderDeliveryMethodCC = CEL_OMS_TestDataFactory.insertOrderDeliveryMethod(
                shippingProductCC,
                'ExpressTestCC',
                'CC',
                true
            );
            OrderDeliveryMethod orderDeliveryMethodTA = CEL_OMS_TestDataFactory.insertOrderDeliveryMethod(
                shippingProductTA,
                'ExpressTestTA',
                'TA',
                false
            );
            List<Product2> products = CEL_OMS_TestDataFactory.insertListProduct(
                new List<String>{ '2R142152D.35OB.40.test', '10B643BRU.30VL.test', 'A254FG874.40ZS.test' }
            );
            PaymentGateway paymentGateway = CEL_OMS_TestDataFactory.getPaymentGateway();
            PaymentGateway paymentGatewayAdyen = CEL_OMS_TestDataFactory.getPaymentGatewayAdyen();
            List<Schema.Location> listLoc = CEL_OMS_TestDataFactory.insertLocations(new List<String>{ 'AZERT', 'YOUPI', 'QWERT', 'GOOGL' });
            EmailTemplate emailTemplateKOCancellation = createAndInsertEmailTemplate(
                'TFO Incoming Transfer KO Cancellation',
                'TFO_Incoming_Transfer_KO_Cancellation'
            );
            EmailTemplate emailTemplateTfoCancellation = createAndInsertEmailTemplate(
                'TFO Client Request Cancellation',
                'TFO_Client_Request_Cancellation'
            );
            ContentVersion contentVersion = createAndInsertContentVersion(
                'Process to follow for Incoming Transfer KO',
                'Process_to_follow_for_Incoming_Transfer_KO.pdf',
                'file content goes here'
            );
            
            Schema.location loc = new Schema.Location(
                Name = 'PARIS VICTOR HUGO XX',
                LocationType = 'RETAIL',
                ExternalReference = 'TEST3',
                cel_store_status__c = 'OPEN',
                cel_store_external_reference__c = 'TEST3'
            );
            insert loc;
            cel_pre_order_campaign__c campaign = new cel_pre_order_campaign__c(
                cel_product__c = shippingProductHD.Id,
                cel_region__c = 'Americas',
                cel_external_reference_anaplan__c = 'test',
                cel_status__c = 'CREATED',
                cel_collection__c = 'test',
                cel_sales_channel__c = 'ECOMMERCE',
                cel_stock_zone__c = 'EUECO',
                cel_default_stock_location__c = loc.Id,
                cel_start_date__c = Date.today(),
                cel_end_date__c = Date.today(),
                cel_delivery_date__c = Date.today(),
                cel_pre_order_quantity__c = 15,
                cel_quantity_consumption__c = 0,
                cel_algo_quota_id__c = 234,
                cel_algo_initialization_status__c = 'EXPORTED'
            );
            insert campaign;

        }
    }

    public static void insertAllOrderRelatedDatas() {
        insertAllOrderRelatedDatas('EUR');
    }

    public static Order insertOrder(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status
    ) {
        return insertOrder(a, sc, orderDeliveryMethodReferenceNumber, shippingProductCode, paymentMethod, salesChannel, status, 'EUR');
    }

    public static Order insertOrder(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status,
        String currencyIsoCode
    ) {
        // PRICEBOOK
        Id priceBookId = Test.getStandardPricebookId();

        // ORDER
        Order order;

        //Create Order by SalesChannel
        switch on salesChannel {
            when E_COMMERCE {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_ECommerce);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when CSC {
                order = (status == 'OK')
                    ? CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_CSC, 'ITA')
                    : CEL_OMS_TestDataFactory.insertOrderCSC_KO(a, priceBookId, sc, salesChannel_CSC, 'ITA');
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when SEAMLESS {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_Seamless);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
        }

        // PAYMENT GATEWAY
        PaymentGateway paymentG = [
            SELECT id, ExternalReference, MerchantCredentialId, PaymentGatewayName, PaymentGatewayProviderId, Status
            FROM PaymentGateway
            WHERE ExternalReference LIKE '%CYBERSOURCE%'
        ][0];

        // PAYMENT GROUP
        PaymentGroup pGroup = CEL_OMS_TestDataFactory.insertPaymentGroupTest(order);
        System.assertNotEquals(pGroup.Id, null, 'PaymentGroup Id must not be null');

        switch on paymentMethod {
            when DIGITAL_WALLET {
                //DIGITAL WALLET
                DigitalWallet dw = CEL_OMS_TestDataFactory.insertDigitalWallet(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(dw.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    dw.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
            when CARD_PAYMENT_METHOD {
                // CARD PAYMENT METHOD
                CardPaymentMethod cpm = CEL_OMS_TestDataFactory.insertCardPaymentMethodTest(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(cpm.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    cpm.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
            when ALTERNATIVE_PAYMENT_METHOD {
                // ALTERNATIVE PAYMENT METHOD
                AlternativePaymentMethod apm = CEL_OMS_TestDataFactory.insertAlternativePaymentMethod(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(apm.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    apm.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
        }

        // ORDER DELIVERY METHOD
        OrderDeliveryMethod odm = [SELECT Id FROM orderDeliveryMethod WHERE ReferenceNumber = :orderDeliveryMethodReferenceNumber LIMIT 1];
        System.assertNotEquals(odm, null, 'OrderDeliveryMethod Id must not be null');

        // ORDER DELIVERY GROUP
        OrderDeliveryGroup odg = CEL_OMS_TestDataFactory.insertOrderDeliveryGroupTest(order, odm);
        System.assertNotEquals(odg, null, 'OrderDeliveryGroup Id must not be null');

        // SHIPPING PRODUCT
        Product2 shippingProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = NULL AND ProductCode = :shippingProductCode
        ][0];

        // PRODUCTS
        List<Product2> listProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c IN ('2R142152D.35OB.40.test', '10B643BRU.30VL.test')
        ];
        System.assertEquals(listProduct.size(), 2, 'product list size should be 2');

        // ORDER ITEMS
        List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odg);
        System.assertEquals(orderItems.size(), 3, 'order items list size should be 3 counting the shipping method');
        insertOrderItemTaxLineItems(orderItems);

        return order;
    }

    public static Order insertOrderWithoutAuth(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status
    ) {
        return insertOrderWithoutAuth(a, sc, orderDeliveryMethodReferenceNumber, shippingProductCode, paymentMethod, salesChannel, status, 'EUR');
    }

        public static Order insertOrderWithoutAuth(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status,
        String currencyIsoCode
    ) {
        // PRICEBOOK
        Id priceBookId = Test.getStandardPricebookId();

        // ORDER
        Order order;

        //Create Order by SalesChannel
        switch on salesChannel {
            when E_COMMERCE {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_ECommerce);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when CSC {
                order = (status == 'OK')
                    ? CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_CSC, 'ITA')
                    : CEL_OMS_TestDataFactory.insertOrderCSC_KO(a, priceBookId, sc, salesChannel_CSC, 'ITA');
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when SEAMLESS {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_Seamless);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
        }

        // PAYMENT GATEWAY
        PaymentGateway paymentG = [
            SELECT id, ExternalReference, MerchantCredentialId, PaymentGatewayName, PaymentGatewayProviderId, Status
            FROM PaymentGateway
            WHERE ExternalReference LIKE '%CYBERSOURCE%'
        ][0];

        // PAYMENT GROUP
        PaymentGroup pGroup = CEL_OMS_TestDataFactory.insertPaymentGroupTest(order);
        System.assertNotEquals(pGroup.Id, null, 'PaymentGroup Id must not be null');

        switch on paymentMethod {
            when DIGITAL_WALLET {
                //DIGITAL WALLET
                DigitalWallet dw = CEL_OMS_TestDataFactory.insertDigitalWallet(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(dw.Id, null, 'PaymentMethod Id must not be null');
            }
            when CARD_PAYMENT_METHOD {
                // CARD PAYMENT METHOD
                CardPaymentMethod cpm = CEL_OMS_TestDataFactory.insertCardPaymentMethodTest(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(cpm.Id, null, 'PaymentMethod Id must not be null');
            }
            when ALTERNATIVE_PAYMENT_METHOD {
                // ALTERNATIVE PAYMENT METHOD
                AlternativePaymentMethod apm = CEL_OMS_TestDataFactory.insertAlternativePaymentMethod(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(apm.Id, null, 'PaymentMethod Id must not be null');

                }
        }

        // ORDER DELIVERY METHOD
        OrderDeliveryMethod odm = [SELECT Id FROM orderDeliveryMethod WHERE ReferenceNumber = :orderDeliveryMethodReferenceNumber LIMIT 1];
        System.assertNotEquals(odm, null, 'OrderDeliveryMethod Id must not be null');

        // ORDER DELIVERY GROUP
        OrderDeliveryGroup odg = CEL_OMS_TestDataFactory.insertOrderDeliveryGroupTest(order, odm);
        System.assertNotEquals(odg, null, 'OrderDeliveryGroup Id must not be null');

        // SHIPPING PRODUCT
        Product2 shippingProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = NULL AND ProductCode = :shippingProductCode
        ][0];

        // PRODUCTS
        List<Product2> listProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c IN ('2R142152D.35OB.40.test', '10B643BRU.30VL.test')
        ];
        System.assertEquals(listProduct.size(), 2, 'product list size should be 2');

        // ORDER ITEMS
        List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odg);
        System.assertEquals(orderItems.size(), 3, 'order items list size should be 3 counting the shipping method');
        insertOrderItemTaxLineItems(orderItems);

        return order;
    }

    public static Order insertPreOrder(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status
    ) {
        return insertPreOrder(a, sc, orderDeliveryMethodReferenceNumber, shippingProductCode, paymentMethod, salesChannel, status, 'EUR');
    }

    public static Order insertPreOrder(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status,
        String currencyIsoCode
    ) {
        // PRICEBOOK
        Id priceBookId = Test.getStandardPricebookId();

        // ORDER
        Order order;

        //Create Order by SalesChannel
        switch on salesChannel {
            when E_COMMERCE {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_ECommerce);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when CSC {
                order = (status == 'OK')
                    ? CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_CSC, 'ITA')
                    : CEL_OMS_TestDataFactory.insertOrderCSC_KO(a, priceBookId, sc, salesChannel_CSC, 'ITA');
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when SEAMLESS {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_Seamless);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
        }

        // PAYMENT GATEWAY
        PaymentGateway paymentG = [
            SELECT id, ExternalReference, MerchantCredentialId, PaymentGatewayName, PaymentGatewayProviderId, Status
            FROM PaymentGateway
            WHERE ExternalReference LIKE '%CYBERSOURCE%'
        ][0];

        // PAYMENT GROUP
        PaymentGroup pGroup = CEL_OMS_TestDataFactory.insertPaymentGroupTest(order);
        System.assertNotEquals(pGroup.Id, null, 'PaymentGroup Id must not be null');

        switch on paymentMethod {
            when DIGITAL_WALLET {
                //DIGITAL WALLET
                DigitalWallet dw = CEL_OMS_TestDataFactory.insertDigitalWallet(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(dw.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    dw.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
            when CARD_PAYMENT_METHOD {
                // CARD PAYMENT METHOD
                CardPaymentMethod cpm = CEL_OMS_TestDataFactory.insertCardPaymentMethodTest(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(cpm.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    cpm.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
            when ALTERNATIVE_PAYMENT_METHOD {
                // ALTERNATIVE PAYMENT METHOD
                AlternativePaymentMethod apm = CEL_OMS_TestDataFactory.insertAlternativePaymentMethod(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(apm.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    apm.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
        }

        // ORDER DELIVERY METHOD
        OrderDeliveryMethod odm = [SELECT Id FROM orderDeliveryMethod WHERE ReferenceNumber = :orderDeliveryMethodReferenceNumber LIMIT 1];
        System.assertNotEquals(odm, null, 'OrderDeliveryMethod Id must not be null');

        // ORDER DELIVERY GROUP
        OrderDeliveryGroup odg = CEL_OMS_TestDataFactory.insertOrderDeliveryGroupPreOrderTest(order, odm);
        System.assertNotEquals(odg, null, 'OrderDeliveryGroup Id must not be null');

        // SHIPPING PRODUCT
        Product2 shippingProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = NULL AND ProductCode = :shippingProductCode
        ][0];

        // PRODUCTS
        List<Product2> listProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c IN ('2R142152D.35OB.40.test', '10B643BRU.30VL.test')
        ];
        System.assertEquals(listProduct.size(), 2, 'product list size should be 2');

        // ORDER ITEMS
        List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsPreOrderTest(order, listProduct, shippingProduct, odg);
        System.assertEquals(orderItems.size(), 3, 'order items list size should be 3 counting the shipping method');
        insertOrderItemTaxLineItems(orderItems);

        return order;
    }
    /********************************************** */

    public static Order insertOrderAdyen(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status
    ) {
        return insertOrderAdyen(a, sc, orderDeliveryMethodReferenceNumber, shippingProductCode, paymentMethod, salesChannel, status, 'EUR');
    }

    public static Order insertOrderAdyen(
        Account a,
        SalesChannel sc,
        String orderDeliveryMethodReferenceNumber,
        String shippingProductCode,
        PaymentMethod paymentMethod,
        Channel salesChannel,
        String status,
        String currencyIsoCode
    ) {
        // PRICEBOOK
        Id priceBookId = Test.getStandardPricebookId();

        // ORDER
        Order order;

        //Create Order by SalesChannel
        switch on salesChannel {
            when E_COMMERCE {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_ECommerce);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when CSC {
                order = (status == 'OK')
                    ? CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_CSC, 'ITA')
                    : CEL_OMS_TestDataFactory.insertOrderCSC_KO(a, priceBookId, sc, salesChannel_CSC, 'ITA');
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
            when SEAMLESS {
                order = CEL_OMS_TestDataFactory.insertOrderTest(a, priceBookId, sc, salesChannel_Seamless);
                System.assertNotEquals(order.Id, null, 'Order.Id must not be null');
            }
        }

        // PAYMENT GATEWAY
        PaymentGateway paymentG = [
            SELECT id, ExternalReference, MerchantCredentialId, PaymentGatewayName, PaymentGatewayProviderId, Status
            FROM PaymentGateway
            WHERE ExternalReference LIKE '%ADYEN%'
        ][0];

        // PAYMENT GROUP
        PaymentGroup pGroup = CEL_OMS_TestDataFactory.insertPaymentGroupTest(order);
        System.assertNotEquals(pGroup.Id, null, 'PaymentGroup Id must not be null');

        switch on paymentMethod {
            when DIGITAL_WALLET {
                //DIGITAL WALLET
                DigitalWallet dw = CEL_OMS_TestDataFactory.insertDigitalWallet(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(dw.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    dw.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
            when CARD_PAYMENT_METHOD {
                // CARD PAYMENT METHOD
                CardPaymentMethod cpm = CEL_OMS_TestDataFactory.insertCardPaymentMethodTest(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(cpm.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    cpm.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
            when ALTERNATIVE_PAYMENT_METHOD {
                // ALTERNATIVE PAYMENT METHOD
                AlternativePaymentMethod apm = CEL_OMS_TestDataFactory.insertAlternativePaymentMethod(a, paymentG);
                //On vérifie que le payment method a bien été créé
                System.assertNotEquals(apm.Id, null, 'PaymentMethod Id must not be null');

                // PAYMENT AUTHORIZATION
                PaymentAuthorization paymentAuth = CEL_OMS_TestDataFactory.insertPaymentAuthorizationTest(
                    a,
                    pGroup,
                    apm.Id,
                    paymentG,
                    currencyIsoCode
                );
                //On vérifie que le payment authorization n'est pas null
                System.assertNotEquals(paymentAuth.Id, null, 'Payment authorization Id must not be null');
            }
        }

        // ORDER DELIVERY METHOD
        OrderDeliveryMethod odm = [SELECT Id FROM orderDeliveryMethod WHERE ReferenceNumber = :orderDeliveryMethodReferenceNumber LIMIT 1];
        System.assertNotEquals(odm, null, 'OrderDeliveryMethod Id must not be null');

        // ORDER DELIVERY GROUP
        OrderDeliveryGroup odg = CEL_OMS_TestDataFactory.insertOrderDeliveryGroupTest(order, odm);
        System.assertNotEquals(odg, null, 'OrderDeliveryGroup Id must not be null');

        // SHIPPING PRODUCT
        Product2 shippingProduct = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c = NULL AND ProductCode = :shippingProductCode
        ][0];

        // PRODUCTS
        List<Product2> listProduct = [SELECT Id, cel_color_gen_name__c FROM Product2 WHERE cel_id_sku__c IN ('2R142152D.35OB.40.test')];

        // ORDER ITEMS
        List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odg);
        System.assertEquals(orderItems.size(), 2, 'order items list size should be 2 counting the shipping method');
        insertOrderItemTaxLineItems(orderItems);

        return order;
    }

    public static List<Account> createAccounts(Integer numAccts) {
        List<Account> accts = new List<Account>();
        String interfaceUserId = Id.valueOf(String.valueOf([SELECT ID FROM User WHERE isactive = TRUE LIMIT 1].Id).subString(0, 15));
        for (Integer i = 0; i < numAccts; i++) {
            Account a = new Account(
                FirstName = 'Test',
                LastName = 'Account' + i,
                RecordTypeID = personAccountRtID /*OwnerId = interfaceUserId,*/,
                cel_firstname_local_2__c = 'FN test',
                cel_lastname_local_2__c = 'LN test',
                PersonEmail = 'test@test.com',
                cel_total_sales_12_months__c = 1000 + i
            );
            accts.add(a);
        }
        insert accts;
        return accts;
    }

    //GETTER NEEDED FOR ORDER
    public static SalesChannel insertSalesChannel() {
        SalesChannel salesChannel = new SalesChannel(
            Description = 'saleschannel de test',
            SalesChannelName = 'CELINE_FR_Test',
            cel_ext_id__c = 'CELINE_FR_Test'
        );
        insert salesChannel;
        return salesChannel;
    }

    //GETTER NEEDED FOR ORDER
    public static List<Schema.Location> insertLocations(List<String> listLocPoints) {
        List<Schema.Location> listLoc = new List<Schema.Location>();
        for (String locPoint : listLocPoints) {
            Schema.Location loc = new Schema.Location();
            loc.Name = 'PARIS VICTOR HUGO';
            loc.LocationType = 'RETAIL';
            loc.ExternalReference = locPoint;
            loc.cel_store_status__c = 'OPEN';
            loc.cel_store_external_reference__c = locPoint.left(5);

            listLoc.add(loc);
        }

        insert listLoc;
        return listLoc;
    }
    public static Product2 insertOrderShippingProduct(String ProductCode) {
        Product2 shippingProduct = new Product2(
            Name = ProductCode,
            IsActive = true,
            ProductCode = ProductCode,
            Family = CEL_OMS_Constants.productFamily_delivery
        );
        insert shippingProduct;
        return shippingProduct;
    }
    public static PriceBookEntry insertOrderShippingPrice(Id pBook, Product2 shipProduct) {
        PriceBookEntry shippingPrice = new PriceBookEntry(Pricebook2Id = pBook, Product2Id = shipProduct.Id, IsActive = true, UnitPrice = 0);
        insert shippingPrice;
        return shippingPrice;
    }
    public static OrderDeliveryMethod insertOrderDeliveryMethod(
        Product2 shipProduct,
        String deliveryName,
        String deliveryType,
        Boolean needAllocation
    ) {
        OrderDeliveryMethod orderDeliveryMethod = new OrderDeliveryMethod(
            Name = deliveryName,
            IsActive = true,
            ReferenceNumber = deliveryName,
            ProductId = shipProduct.Id,
            cel_delivery_type__c = deliveryType,
            cel_ext_id__c = deliveryName,
            cel_need_allocation__c = needAllocation
        );
        insert orderDeliveryMethod;
        return orderDeliveryMethod;
    }

    public static Product2 insertProduct(String sku) {
        Product2 product = new Product2(
            Description = 'produit de test',
            Name = 'produit de test',
            ProductCode = sku,
            cel_id_sku__c = sku,
            IsActive = true,
            cel_color_gen_name__c = 'produit de test'
        );
        insert product;
        return product;
    }

    public static List<Product2> insertListProduct(List<String> listSku) {
        List<product2> products = new List<product2>();
        for (String sku : listSku) {
            Product2 product = new Product2(
                Description = 'produit de test',
                Name = 'produit de test',
                ProductCode = sku,
                cel_id_sku__c = sku,
                IsActive = true,
                cel_color_gen_name__c = 'produit de test'
            );
            products.add(product);
        }

        insert products;
        return products;
    }

    public static PriceBookEntry insertProductPrice(Id pBook, Product2 product) {
        PriceBookEntry productPrice = new PriceBookEntry(Pricebook2Id = pBook, Product2Id = product.Id, IsActive = true, UnitPrice = 1345);
        insert productPrice;
        return productPrice;
    }

    public static PaymentGateway getPaymentGateway() {
        NamedCredential nC = [SELECT id, MasterLabel FROM NamedCredential WHERE MasterLabel = 'Payment'][0];
        PaymentGatewayProvider pgp = [SELECT id, MasterLabel FROM PaymentGatewayProvider WHERE MasterLabel = 'Cybersource_Provider'][0];
        ApexClass pgac = [SELECT id, name FROM ApexClass WHERE Name = 'PTS_PaymentAdapter'][0];

        PaymentGateway paymentG = new PaymentGateway(
            ExternalReference = 'CYBERSOURCE_CREDIT_TESTT',
            MerchantCredentialId = nC.Id,
            PaymentGatewayName = 'CYBERSOURCE_CREDIT_TESTTTT Gateway',
            PaymentGatewayProviderId = pgp.Id,
            Status = 'Active'
        );
        insert paymentG;
        return paymentG;
    }

    public static PaymentGateway getPaymentGatewayAdyen() {
        NamedCredential nC = [SELECT id, MasterLabel FROM NamedCredential WHERE MasterLabel = 'Adyen'][0];
        PaymentGatewayProvider pgp = [SELECT id, MasterLabel FROM PaymentGatewayProvider WHERE MasterLabel = 'Adyen_Provider'][0];

        PaymentGateway paymentG = new PaymentGateway(
            ExternalReference = 'ADYEN_TESTT',
            MerchantCredentialId = nC.Id,
            PaymentGatewayName = 'ADYEN_TESTTTT Gateway',
            PaymentGatewayProviderId = pgp.Id,
            Status = 'Active'
        );
        insert paymentG;
        return paymentG;
    }

    // Insert Test account
    public static Account insertAccountTest() {
        Account a = new Account(
            FirstName = 'Antoine',
            LastName = 'Richard',
            PersonEmail = 'antoine.richard@celine.fr',
            BillingStreet = '15 rue Vivienne',
            BillingCity = 'Paris',
            BillingPostalCode = '75002',
            BillingState = '',
            BillingCountry = 'FR',
            Phone = '0658745635'
        );
        insert a;
        return a;
    }

    public static Account insertAsAccount(String mail) {
        return [SELECT Id FROM Account WHERE PersonEmail = :mail];
    }

    // Insert Test Order
    public static Order insertOrderTest(Account acc, Id priceBookId, SalesChannel sc, String salesChannel) {
        String orderUniqueNumber;
        switch on salesChannel {
            when 'CSC' {
                orderUniqueNumber = null;
            }
            when 'Seamless' {
                orderUniqueNumber = null;
            }
            when else {
                orderUniqueNumber = 'ECO333333333';
            }
        }
        Order order = new Order(
            Name = 'Antoine Richard',
            Status = 'Draft',
            EffectiveDate = System.today(),
            OrderReferenceNumber = orderUniqueNumber,
            cel_order_key__c = orderUniqueNumber,
            BillingStreet = acc.BillingStreet,
            BillingCity = acc.BillingCity,
            BillingPostalCode = acc.BillingPostalCode,
            BillingState = acc.BillingState,
            BillingCountry = acc.BillingCountry,
            BillingPhoneNumber = acc.Phone,
            OrderedDate = System.today(),
            BillingEmailAddress = acc.PersonEmail,
            AccountId = acc.Id,
            SalesChannelId = sc.Id,
            TaxLocaleType = 'Net',
            cel_fraud_check_status__c = 'FRAUDCHECK_AUTOMATIC_OK',
            cel_stockpool_Id__c = 'EUW01',
            cel_country__c = 'FRA',
            cel_sales_channel__c = salesChannel,
            cel_digital_store__c = 'Celine_FR',
            cel_purchase_sa__c = 'F.ELGUEN',
            cel_purchase_store__c = 'FR001',
            cel_external_sales_reference__c = EXTERNAL_SALES_REFERENCE
        );
        insert order;
        return order;
    }
    public static Order insertOrderTest(Account acc, Id priceBookId, SalesChannel sc, String salesChannel, String country) {
        String orderUniqueNumber;
        switch on salesChannel {
            when 'CSC' {
                orderUniqueNumber = null;
            }
            when 'Seamless' {
                orderUniqueNumber = null;
            }
            when else {
                orderUniqueNumber = 'ECO333333333';
            }
        }
        Order order = new Order(
            Name = 'Antoine Richard',
            Status = 'Draft',
            EffectiveDate = System.today(),
            OrderReferenceNumber = orderUniqueNumber,
            cel_order_key__c = orderUniqueNumber,
            BillingStreet = acc.BillingStreet,
            BillingCity = acc.BillingCity,
            BillingPostalCode = acc.BillingPostalCode,
            BillingState = acc.BillingState,
            BillingCountry = acc.BillingCountry,
            BillingPhoneNumber = acc.Phone,
            OrderedDate = System.today(),
            BillingEmailAddress = acc.PersonEmail,
            AccountId = acc.Id,
            SalesChannelId = sc.Id,
            TaxLocaleType = 'Net',
            cel_fraud_check_status__c = 'FRAUDCHECK_AUTOMATIC_OK',
            cel_stockpool_Id__c = 'EUW01',
            cel_country__c = country,
            cel_sales_channel__c = salesChannel,
            cel_digital_store__c = 'Celine_FR',
            cel_purchase_sa__c = 'F.ELGUEN',
            cel_purchase_store__c = 'FR001',           
            cel_external_sales_reference__c = EXTERNAL_SALES_REFERENCE

        );
        insert order;
        return order;
    }

    public static Order insertOrderCSC_KO(Account acc, Id priceBookId, SalesChannel sc, String salesChannel, String country) {
        String orderUniqueNumber;
        orderUniqueNumber = 'ECO333333333';

        Order order = new Order(
            Name = 'Antoine Richard',
            Status = 'Draft',
            EffectiveDate = System.today(),
            OrderReferenceNumber = orderUniqueNumber,
            cel_order_key__c = orderUniqueNumber,
            BillingStreet = acc.BillingStreet,
            BillingCity = acc.BillingCity,
            BillingPostalCode = acc.BillingPostalCode,
            BillingState = acc.BillingState,
            BillingCountry = acc.BillingCountry,
            BillingPhoneNumber = acc.Phone,
            OrderedDate = System.today(),
            BillingEmailAddress = acc.PersonEmail,
            AccountId = acc.Id,
            SalesChannelId = sc.Id,
            TaxLocaleType = 'Net',
            cel_fraud_check_status__c = 'FRAUDCHECK_AUTOMATIC_OK',
            cel_stockpool_Id__c = 'EUW01',
            cel_country__c = country,
            cel_sales_channel__c = salesChannel,
            cel_digital_store__c = 'Celine_FR',
            cel_purchase_sa__c = 'F.ELGUEN',
            cel_purchase_store__c = 'FR001'
        );
        insert order;
        return order;
    }

    public static Order insertOrderTriggerKO(Account acc, SalesChannel sc) {
        Order order = new Order(
            Name = 'Antoine Richard',
            Status = 'Draft',
            EffectiveDate = System.today(),
            OrderReferenceNumber = 'ECO333333333',
            cel_order_key__c = 'ECO333333333',
            BillingStreet = acc.BillingStreet,
            BillingCity = acc.BillingCity,
            BillingPostalCode = acc.BillingPostalCode,
            BillingState = acc.BillingState,
            BillingCountry = acc.BillingCountry,
            BillingPhoneNumber = acc.Phone,
            OrderedDate = System.today(),
            BillingEmailAddress = acc.PersonEmail,
            AccountId = acc.Id,
            SalesChannelId = sc.Id,
            cel_country__c = 'FRA',
            TaxLocaleType = 'Net',
            cel_fraud_check_status__c = 'FRAUDCHECK_AUTOMATIC_OK',
            cel_stockpool_Id__c = 'EUW01',
            cel_sales_channel__c = 'NA',
            cel_digital_store__c = 'Celine_FR',
            cel_purchase_sa__c = 'F.ELGUEN',
            cel_purchase_store__c = 'FR001',
            cel_external_sales_reference__c = EXTERNAL_SALES_REFERENCE

        );
        insert order;
        return order;
    }

    //INSERT PAIEMENT GROUP
    public static PaymentGroup insertPaymentGroupTest(Order order) {
        PaymentGroup pGroup = new PaymentGroup(SourceObjectId = order.Id, CurrencyIsoCode = order.CurrencyIsoCode);
        insert pGroup;
        return pGroup;
    }

    //INSERT Payment method
    public static CardPaymentMethod insertCardPaymentMethodTest(Account acc, PaymentGateway paymentG) {
        CardPaymentMethod cpm = new CardPaymentMethod(
            CardType = 'Visa',
            CardHolderName = 'Antoine Richard',
            ExpiryYear = 2023,
            ExpiryMonth = 12,
            CardCategory = 'CreditCard',
            Status = 'Active',
            AccountId = acc.Id,
            ProcessingMode = 'External',
            PaymentGatewayId = paymentG.Id
        );
        insert cpm;
        return cpm;
    }

    //INSERT digital wallet Payment method
    public static DigitalWallet insertDigitalWallet(Account acc, PaymentGateway paymentG) {
        DigitalWallet dw = new DigitalWallet(
            Type = 'PayPal',
            Status = 'Active',
            AccountId = acc.Id,
            ProcessingMode = 'External',
            PaymentGatewayId = paymentG.Id,
            cel_paypalPayerID__c = '7ZRDRZTFTVGUC'
        );
        insert dw;
        return dw;
    }

    //INSERT alternative Payment method
    public static AlternativePaymentMethod insertAlternativePaymentMethod(Account acc, PaymentGateway paymentG) {
        RecordType recordBankTransfer = [SELECT Id FROM RecordType WHERE SobjectType = 'AlternativePaymentMethod' AND name = 'Bank Transfer' LIMIT 1];
        AlternativePaymentMethod apm = new AlternativePaymentMethod(
            RecordTypeID = recordBankTransfer.Id,
            Status = 'Active',
            AccountId = acc.Id,
            ProcessingMode = 'External',
            PaymentGatewayId = paymentG.Id,
            Nickname = 'Bank Transfer'
        );
        insert apm;
        return apm;
    }

    //INSERT DELIVERY GROUP
    public static OrderDeliveryGroup insertOrderDeliveryGroupTest(Order order, OrderDeliveryMethod orderDeliveryM) {
        String orderId = String.valueOf(order.Id);
        Schema.location loc = new Schema.Location(
            Name = 'PARIS VICTOR HUGO',
            LocationType = 'RETAIL',
            ExternalReference = 'TEST',
            cel_store_status__c = 'OPEN',
            cel_store_external_reference__c = orderId
        );
        insert loc;

        OrderDeliveryGroup odg = new OrderDeliveryGroup(
            EmailAddress = 'antoine.richard@celine.fr',
            DeliverToCity = 'Paris',
            DeliverToCountry = 'FR',
            DeliverToName = 'Antoine Richard',
            DeliverToPostalCode = '75002',
            DeliverToState = '',
            DeliverToStreet = '15 rue Vivienne',
            PhoneNumber = '0658745635',
            OrderDeliveryMethodId = orderDeliveryM.Id,
            OrderId = order.Id,
            cel_delivery_point__c = loc.Id
        );
        insert odg;
        return odg;
    }

        //INSERT DELIVERY GROUP PreOrder
        public static OrderDeliveryGroup insertOrderDeliveryGroupPreOrderTest(Order order, OrderDeliveryMethod orderDeliveryM) {
            String orderId = String.valueOf(order.Id);
            Schema.location loc = new Schema.Location(
                Name = 'PARIS VICTOR HUGO',
                LocationType = 'RETAIL',
                ExternalReference = 'TEST',
                cel_store_status__c = 'OPEN',
                cel_store_external_reference__c = orderId
            );
            insert loc;
    
            OrderDeliveryGroup odg = new OrderDeliveryGroup(
                EmailAddress = 'antoine.richard@celine.fr',
                DeliverToCity = 'Paris',
                DeliverToCountry = 'FR',
                DeliverToName = 'Antoine Richard',
                DeliverToPostalCode = '75002',
                DeliverToState = '',
                cel_type__c = 'PREORDER',
                DeliverToStreet = '15 rue Vivienne',
                PhoneNumber = '0658745635',
                OrderDeliveryMethodId = orderDeliveryM.Id,
                OrderId = order.Id,
                cel_delivery_point__c = loc.Id
            );
            insert odg;
            return odg;
        }

    //INSERT PaymentAuthorization
    public static PaymentAuthorization insertPaymentAuthorizationTest(
        Account acc,
        PaymentGroup paymentG,
        Id paymentMethodeId,
        PaymentGateway paymentGateway,
        String currencyIsoCode
    ) {
        PaymentAuthorization paymentAuth = new PaymentAuthorization(
            Amount = 3000,
            ProcessingMode = 'External',
            Status = 'Processed',
            PaymentGroupId = paymentG.Id,
            AccountId = acc.Id,
            PaymentMethodId = paymentMethodeId,
            PaymentGatewayId = paymentGateway.Id,
            EffectiveDate = System.today(),
            CurrencyIsoCode = currencyIsoCode,
            GatewayAuthCode = 'AUTHORIZED',
            GatewayRefNumber = '6576363270216916204951'
        );
        insert paymentAuth;
        return paymentAuth;
    }

    //INSERT Payment link
    public static cel_payment_link__c insertPaymentLinkTest() {
        cel_payment_link__c paymentLink = new cel_payment_link__c(
            cel_psp_name__c = 'adyen',
            cel_psp_pbl_id__c = 'PBLTEST999999',
            cel_status__c = 'Active',
            cel_expiration_delay__c = 2,
            cel_expiration_date__c = Datetime.now().addDays(1),
            cel_merchant_account__c = 'FRC01_CSC_FR_PBL',
            cel_currency__c = 'EUR'
        );
        insert paymentLink;
        return paymentLink;
    }

    //INSERT OrderItem
    public static List<OrderItem> insertOrderItemsTest(
        Order order,
        List<Product2> ListProduct,
        Product2 shippingProduct,
        OrderDeliveryGroup orderDeliveryGroup
    ) {
        List<OrderItem> orderItems = new List<OrderItem>();

        for (Product2 product : ListProduct) {
            OrderItem orderItem1 = new OrderItem(
                Description = product.cel_color_gen_name__c,
                Type = 'Order Product',
                Quantity = 1,
                TotalLineAmount = 100,
                LineNumber = 1,
                UnitPrice = 100,
                ListPrice = 100,
                OrderId = order.Id,
                OrderDeliveryGroupId = orderDeliveryGroup.Id,
                Product2Id = product.Id
            );
            orderItems.add(orderItem1);
        }

        // insert delivery charge
        OrderItem orderItem2 = new OrderItem(
            Description = 'Shipping',
            Type = 'Delivery Charge',
            Quantity = 1,
            TotalLineAmount = 0,
            LineNumber = 1,
            UnitPrice = 0,
            ListPrice = 0,
            OrderId = order.Id,
            OrderDeliveryGroupId = orderDeliveryGroup.Id,
            Product2Id = shippingProduct.Id
        );
        orderItems.add(orderItem2);
        insert orderItems;
        return orderItems;
    }

        //INSERT OrderItem For PreOrder Test
        public static List<OrderItem> insertOrderItemsPreOrderTest(
            Order order,
            List<Product2> ListProduct,
            Product2 shippingProduct,
            OrderDeliveryGroup orderDeliveryGroup
        ) {
            List<OrderItem> orderItems = new List<OrderItem>();
    
            for (Product2 product : ListProduct) {
                OrderItem orderItem1 = new OrderItem(
                    Description = product.cel_color_gen_name__c,
                    Type = 'Order Product',
                    Quantity = 1,
                    TotalLineAmount = 100,
                    LineNumber = 1,
                    UnitPrice = 100,
                    ListPrice = 100,
                    OrderId = order.Id,
                    OrderDeliveryGroupId = orderDeliveryGroup.Id,
                    Product2Id = product.Id
                );
                orderItems.add(orderItem1);
            }
    
            // insert delivery charge
            OrderItem orderItem2 = new OrderItem(
                Description = 'Shipping',
                Type = 'Delivery Charge',
                Quantity = 1,
                TotalLineAmount = 0,
                LineNumber = 1,
                UnitPrice = 0,
                ListPrice = 0,
                OrderId = order.Id,
                OrderDeliveryGroupId = orderDeliveryGroup.Id,
                Product2Id = shippingProduct.Id
            );
            orderItems.add(orderItem2);
            insert orderItems;
            return orderItems;
        }

    //INSERT PaymentGatewayLog
    public static PaymentGatewayLog insertPaymentGatewayLogTest(PaymentAuthorization paymentAuth) {
        PaymentGatewayLog paymentGatewayLog = new PaymentGatewayLog(
            InteractionStatus = 'Success',
            InteractionType = 'Authorization',
            ReferencedEntityId = paymentAuth.Id
        );
        insert paymentGatewayLog;
        return paymentGatewayLog;
    }

    public static FulfillmentOrder insertFulfillmentOrder(
        Order orderParam,
        Account accountParam,
        OrderSummary orderSum,
        OrderDeliveryMethod deliveryMeth
    ) {
        OrderItemSummary orderItemSummary = [SELECT OrderDeliveryGroupSummaryId FROM OrderItemSummary WHERE OrderSummaryId = :orderSum.Id LIMIT 1];
        OrderItem orderItem = [SELECT Id FROM OrderItem WHERE OrderId = :orderSum.OriginalOrderId LIMIT 1];
        //FufillmentOrder
        FulfillmentOrder fulfillmentOrder = CEL_OMS_TestDataFactory.insertFulfillmentOrderTest(orderParam, accountParam, orderSum, deliveryMeth);
        System.assertNotEquals(fulfillmentOrder.Id, null, 'fulfillmentOrder.Id must not be null');

        // PRODUCTS
        List<Product2> listProducts = [
            SELECT Id, cel_color_gen_name__c
            FROM Product2
            WHERE cel_id_sku__c IN ('2R142152D.35OB.40.test', '10B643BRU.30VL.test')
        ];
        System.assertEquals(listProducts.size(), 2, 'product list size should be 2');

        //FulfillmentOrderLineItems
        List<FulfillmentOrderLineItem> fulfillmentOrderLineItems = CEL_OMS_TestDataFactory.insertFulfillmentOrderLineItemTest(
            fulfillmentOrder,
            listProducts,
            orderItemSummary,
            orderItem
        );

        System.assertEquals(fulfillmentOrderLineItems.size(), 2, 'fulfillmentOrderLineItems list size should be 2.');
        return fulfillmentOrder;
    }

    // Insert Test Order
    public static FulfillmentOrder insertFulfillmentOrderTest(
        Order orderParam,
        Account accountParam,
        OrderSummary orderSum,
        OrderDeliveryMethod deliveryMeth
    ) {
        FulfillmentOrder FO = new FulfillmentOrder(
            AccountId = accountParam.Id,
            cel_carrier_name__c = '',
            cel_excluded_stock_location_list__c = '',
            cel_exported__c = false,
            status = CEL_OMS_Constants.status_created,
            cel_expected_delivery_date__c = Date.Today().addDays(4),
            cel_expected_preparation_date__c = Date.Today().addDays(1),
            cel_retry_counter_allocation__c = 0,
            cel_retry_limit_allocation__c = 3,
            CurrencyIsoCode = 'EUR',
            DeliveryMethodId = deliveryMeth.Id,
            cel_elligible_for_realloc__c = false,
            FulfilledToStreet = '15 rue Vivienne',
            FulfilledToCity = 'Paris',
            FulfilledToPostalCode = '75002',
            FulfilledToCountry = 'FRA',
            FulfilledToPhone = '0658745635',
            FulfilledToEmailAddress = 'antoine.richard@celine.fr',
            FulfilledToName = 'Antoine Richard',
            OrderId = orderParam.Id,
            OrderSummaryId = orderSum.Id
        );
        insert FO;
        return FO;
    }

    //Insert FulfillmentOrderItem
    public static List<FulfillmentOrderLineItem> insertFulfillmentOrderLineItemTest(
        FulfillmentOrder fulfillmentOrder,
        List<Product2> listProduct,
        OrderItemSummary orderItemSummary,
        OrderItem orderItem
    ) {
        List<FulfillmentOrderLineItem> fulOrderItems = new List<FulfillmentOrderLineItem>();
        for (Product2 product : listProduct) {
            FulfillmentOrderLineItem fulOrderItem = new FulfillmentOrderLineItem(
                Description = product.cel_color_gen_name__c,
                Type = 'Order Product',
                TypeCode = 'Product',
                Quantity = 1,
                OriginalQuantity = 1,
                TotalLineAmount = 100,
                UnitPrice = 100,
                FulfillmentOrderId = fulfillmentOrder.Id,
                OrderItemSummaryId = orderItemSummary.Id,
                OrderItemId = orderItem.Id
            );
            fulOrderItems.add(fulOrderItem);
        }
        insert fulOrderItems;
        return fulOrderItems;
    }

    public static List<cel_transcodification__c> insertTranscoRecord() {
        List<cel_transcodification__c> trancoList = new List<cel_transcodification__c>();
        Id countryRecordTypeId = Schema.SObjectType.cel_transcodification__c.getRecordTypeInfosByName().get('Country').getRecordTypeId();
        cel_transcodification__c transco1 = new cel_transcodification__c(
            RecordTypeId = countryRecordTypeId,
            Name = 'Country',
            cel_transcodification_code__c = 'FRA',
            cel_transcodification_label1__c = 'FR'
        );
        cel_transcodification__c transco2 = new cel_transcodification__c(
            RecordTypeId = countryRecordTypeId,
            Name = 'Country',
            cel_transcodification_code__c = 'ITA',
            cel_transcodification_label1__c = 'IT'
        );
        trancoList.add(transco1);
        trancoList.add(transco2);
        insert trancoList;
        return trancoList;
    }

    public static void insertOrderItemTaxLineItems(List<OrderItem> orderItems) {
        List<OrderItemTaxLineItem> orderItemTaxLineItems = new List<OrderItemTaxLineItem>();
        for (OrderItem oi : orderItems) {
            OrderItemTaxLineItem orderItemTaxLineItem1 = new OrderItemTaxLineItem(
                Name = 'CA000142-Tax',
                Type = 'Estimated',
                Amount = 200,
                Rate = 0.20,
                TaxEffectiveDate = Date.today(),
                OrderItemId = oi.Id,
                cel_TaxType__c = 'Federal'
            );
            orderItemTaxLineItems.add(orderItemTaxLineItem1);
            OrderItemTaxLineItem orderItemTaxLineItem2 = new OrderItemTaxLineItem(
                Name = 'CA000142-Tax',
                Type = 'Estimated',
                Amount = 70,
                Rate = 0.20,
                TaxEffectiveDate = Date.today(),
                OrderItemId = oi.Id,
                cel_TaxType__c = 'Provincial'
            );
            orderItemTaxLineItems.add(orderItemTaxLineItem2);
            OrderItemTaxLineItem orderItemTaxLineItem3 = new OrderItemTaxLineItem(
                Name = 'CA000142-Tax',
                Type = 'Estimated',
                Amount = 20,
                Rate = 0.20,
                TaxEffectiveDate = Date.today(),
                OrderItemId = oi.Id,
                cel_TaxType__c = 'Provincial'
            );
            orderItemTaxLineItems.add(orderItemTaxLineItem3);
        }
        insert orderItemTaxLineItems;
    }
}