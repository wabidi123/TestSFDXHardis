/**
 * @description       : this test used for the case of Global Delivery Type is MU
 * @author            : Ismail Mallek
 * @group             :
 * @Last Modified By   : Quentin Debauaudringhien
 * @Last Modified On   : 16-07-2024
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   06-02-2024   Ismail Mallek   Initial Version
 **/
@IsTest
public class CEL_SRV011_Sale_Test {
    static List<String> templateValues = new List<String>{ '032_PBL_ORDER_SALE_CONFIRMATION', '032_PBL_ORDER_SALE_CONFIRMATION_HARM' };
    /**
     * @description
     * @author Ismail Mallek | 06-02-2024
     **/
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
            Account acc = new Account(
            FirstName = 'Antoine',
            LastName = 'Richard',
            PersonEmail = 'antoine.richard@celine.fr',
            BillingStreet = '15 rue Vivienne',
            BillingCity = 'Paris',
            BillingPostalCode = '75002',
            BillingState = '',
            BillingCountry = 'FR',
            Phone = '0658745635',
            cel_store_code_Y2__c='FR001',
            cel_store_email__c='ahmed@test.com'
        );
        insert acc;
        // The following code runs as user 'u'
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            String deliveryMethode_SalesChannelTA = 'ExpressTestTA';

            //TEST CASE
            Account a = [
                SELECT
                    id,
                    FirstName,
                    LastName,
                    RecordTypeID,
                    OwnerId,
                    cel_firstname_local_2__c,
                    cel_lastname_local_2__c,
                    PersonEmail,
                    cel_total_sales_12_months__c,
                    BillingStreet,
                    BillingCity,
                    BillingPostalCode,
                    BillingState,
                    BillingCountry,
                    Phone
                FROM Account
                LIMIT 1
            ];
            // Get Created OrderDeliveryMethod
            OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];

            // Get inserted SalesChannel
            SalesChannel sc = [SELECT Id FROM SalesChannel WHERE cel_ext_id__c = 'CELINE_FR_Test' LIMIT 1];

            // Create Order
            Order order = CEL_OMS_TestDataFactory.insertOrder(
                a,
                sc,
                deliveryMethode_SalesChannel,
                deliveryMethode_SalesChannel,
                CEL_OMS_TestDataFactory.PaymentMethod.CARD_PAYMENT_METHOD,
                CEL_OMS_TestDataFactory.Channel.SEAMLESS,
                CEL_OMS_TestDataFactory.status_OK
            );

            cel_payment_link__c pLink = CEL_OMS_TestDataFactory.insertPaymentLinkTest();

            // Get Created OrderDeliveryMethod
            OrderDeliveryMethod odmTA = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannelTA LIMIT 1];

            // PRODUCTS
            List<Product2> listProduct = [SELECT Id, cel_color_gen_name__c FROM Product2 WHERE cel_id_sku__c = 'A254FG874.40ZS.test'];

            String orderId = String.valueOf(order.Id);
            Schema.location loc = new Schema.Location(
                Name = 'PARIS VICTOR HUGO X',
                LocationType = 'RETAIL',
                ExternalReference = 'TEST2',
                cel_store_status__c = 'OPEN',
                cel_store_external_reference__c = 'TEST2'
            );
            insert loc;

            OrderDeliveryGroup odgTA = new OrderDeliveryGroup(
                EmailAddress = 'antoine.richard@celine.fr',
                DeliverToCity = 'Paris',
                DeliverToCountry = 'FR',
                DeliverToName = 'Antoine Richard',
                DeliverToPostalCode = '75002',
                DeliverToState = '',
                DeliverToStreet = '10 rue Charls',
                PhoneNumber = '0658745635',
                OrderDeliveryMethodId = odmTA.Id,
                OrderId = orderId,
                cel_delivery_point__c = loc.Id,
                cel_send_sales__c = false
            );
            insert odgTA;

            // SHIPPING PRODUCT
            Product2 shippingProduct = [
                SELECT Id, cel_color_gen_name__c
                FROM Product2
                WHERE cel_id_sku__c = NULL AND ProductCode = :deliveryMethode_SalesChannelTA
            ][0];

            //INSERT OrderItem
            List<OrderItem> orderItems = CEL_OMS_TestDataFactory.insertOrderItemsTest(order, listProduct, shippingProduct, odgTA);
        }
    }

    /**
     * @description Test if Sale registration is succeeded
     * @author Ismail Mallek | 06-02-2024
     **/
    @IsTest
    private static void test_Export_Sale_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();

        //API MOCK TALED
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
        mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        mock.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock);

        // Create OrderSummary
        Order ord = [SELECT Id FROM Order LIMIT 1];
        ord.status = 'Created';
        update ord;

        //OrderSummary
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :ord.Id];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
        os.cel_payment_journey__c = 'PBL';
        update os;

        //OrderDeliveryGroupSummary Datas
        Integer nbrOdgs = [SELECT COUNT() FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :os.Id];
        System.assertEquals(2, nbrOdgs, 'Number of OrderDeliveryGroupSummaries should be 2');

        //END
        Test.stopTest();

        // OrderDeliveryGroupSummary Datas
        OrderDeliveryGroupSummary odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsTakeAwayByOS(os.Id);
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
        // Order Datas
        Order order = CEL_DM011_Order.getByIds(new Set<Id>{ odgs.OrderSummary.OriginalOrderId })[0];

        // Request Body
        List<OrderItemSummary> orderProductSummaries = CEL_DM012_OrderItemSummary.getByOrderDeliveryGroupSummaryIds(new Set<Id>{ odgs.Id });

        CEL_WRP013_TalendRegisterSaleReq registerSaleRequestWR = CEL_EM006_Sale.buildRegisterSaleRequest(odgs, orderProductSummaries);

        //Talend Response OK
        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_TALEND_REGISTER_SALE_OK'];
        CEL_WRP013_TalendRegisterSaleResp responseWrpOK = CEL_WRP013_TalendRegisterSaleResp.parse(sr.Body.toString());

        cel_email_tracking__c emailTrack = [
            SELECT Id
            FROM cel_email_tracking__c
            WHERE cel_order_summary__c = :os.Id AND cel_template__c IN :templateValues
        ];
        System.assertEquals(responseWrpOK.stump, odgs.cel_y2_sales_stump__c, 'cel_y2_sales_stump__c should be filled');
        System.assertEquals(responseWrpOK.cel_number, odgs.cel_y2_sales_number__c, 'cel_y2_sales_number__c should be filled');

        System.assertNotEquals(null, emailTrack, 'email tracking should exist');
        System.assertNotEquals(null, registerSaleRequestWR, 'request wrapper should not be null');
        System.assertNotEquals(null, registerSaleRequestWR.salePayment, 'salePayment should not be null');
        System.assertNotEquals(null, registerSaleRequestWR.saleLine, 'saleLine should not be null');
        System.assertEquals('CREDIT_CARD', registerSaleRequestWR.salePayment[0].methodName, 'saleLine should be CREDIT_CARD');
        System.assertEquals('Visa', registerSaleRequestWR.salePayment[0].cardType, 'cardType should be VISA');
        System.assertEquals(1, registerSaleRequestWR.saleLine.size(), 'saleLine size should be 1');
        System.assertEquals(false, registerSaleRequestWR.sendSale, 'send sales should be false');
        System.assertNotEquals(CEL_OMS_Constants.STATUS_DELIVERED, orderSum.Status, 'OrderSummary Status should not be Delivered');
        System.assertNotEquals(CEL_OMS_Constants.STATUS_DELIVERED, order.Status, 'Original Order Status should not be Delivered');
        System.assertEquals(CEL_OMS_Constants.status_exported, odgs.cel_export_sale_registration__c, 'odgs Status should be exported');
    }

    /**
     * @description Test if Sale registration batch is succeeded
     * @author Quentin Debaudringhien | 15-04-2024
     **/
    @IsTest
    private static void test_Export_Sale_Batch_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();

        //API MOCK TALED
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
        mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        mock.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock);

        // Create OrderSummary
        Order ord = [SELECT Id FROM Order LIMIT 1];
        ord.status = 'Created';
        update ord;

        //OrderSummary
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :ord.Id];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');
        os.cel_payment_journey__c = 'PBL';
        update os;
        //OrderDeliveryGroupSummary Datas
        Integer nbrOdgs = [SELECT COUNT() FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :os.Id];
        System.assertEquals(2, nbrOdgs, 'Number of OrderDeliveryGroupSummaries should be 2');

        // OrderDeliveryGroupSummary Datas
        OrderDeliveryGroupSummary odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsTakeAwayByOS(os.Id);
        odgs.cel_export_sale_registration__c = CEL_OMS_Constants.STATUS_ERROR;
        update odgs;
        System.assertEquals(CEL_OMS_Constants.STATUS_ERROR, odgs.cel_export_sale_registration__c, 'ODGS Export sales status = Error');
        //END

        //BATCH LAUNCH
        Database.executeBatch(new CEL_OMS_BAT008_ReExport_Sales());

        Test.stopTest();

        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
        // Order Datas
        Order order = CEL_DM011_Order.getByIds(new Set<Id>{ odgs.OrderSummary.OriginalOrderId })[0];

        // Request Body
        List<OrderItemSummary> orderProductSummaries = CEL_DM012_OrderItemSummary.getByOrderDeliveryGroupSummaryIds(new Set<Id>{ odgs.Id });

        CEL_WRP013_TalendRegisterSaleReq registerSaleRequestWR = CEL_EM006_Sale.buildRegisterSaleRequest(odgs, orderProductSummaries);

        //Talend Response OK
        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_TALEND_REGISTER_SALE_OK'];
        CEL_WRP013_TalendRegisterSaleResp responseWrpOK = CEL_WRP013_TalendRegisterSaleResp.parse(sr.Body.toString());

        odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsTakeAwayByOS(os.Id);

        cel_email_tracking__c emailTrack = [
            SELECT Id
            FROM cel_email_tracking__c
            WHERE cel_order_summary__c = :os.Id AND cel_template__c IN :templateValues
        ];

        System.assertNotEquals(null, emailTrack, 'email tracking should exist');
        System.assertEquals(CEL_OMS_Constants.status_exported, odgs.cel_export_sale_registration__c, 'odgs Status should be exported');
    }

    /**
     * @description Test if Sale registration is failed
     * @author Ismail Mallek | 06-02-2024
     **/
    @IsTest
    private static void test_Export_Sale_KO() {
        // BEGIN
        //Test.startTest();
        Test.startTest();

        //API MOCK TALED
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CEL_CALLOUT_TALEND_REGISTER_SALE_OK');
        mock.setStatusCode(CEL_HTTP_Utils.StatusCode_SERVER_ERROR);
        mock.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock);

        // Create OrderSummary
        Order order = [SELECT Id, status FROM Order LIMIT 1];
        order.status = 'Created';
        update order;

        //OrderSummary
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

        //OrderDeliveryGroupSummary Datas
        Integer nbrOdgs = [SELECT COUNT() FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :os.Id];
        System.assertEquals(2, nbrOdgs, 'Number of OrderDeliveryGroupSummaries should be 2');

        //END
        Test.stopTest();
        List<ProcessException> pe = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(os.Id, CEL_OMS_Constants.TALEND_REGISTER_SALE_PE_TYPE);

        System.assertEquals(1, pe.size(), 'a Prcess Exception should be created');
    }

    @IsTest
    private static void test_Update_Sale_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();

        //API MOCK TALED
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CEL_CALLOUT_TALEND_EMPTY_BODY_RESPONSE');
        mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        mock.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock);

        // get TakeAway ODG
        OrderDeliveryGroup odg = [SELECT Id FROM OrderDeliveryGroup WHERE OrderDeliveryMethod.cel_need_allocation__c = FALSE LIMIT 1];
        // update ODG
        odg.cel_y2_sales_number__c = '8520';
        odg.cel_y2_sales_stump__c = 'FR852';
        update odg;

        // Create OrderSummary
        Order ord = [SELECT Id FROM Order LIMIT 1];
        ord.status = 'Created';
        update ord;

        //OrderSummary
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :ord.Id];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

        //OrderDeliveryGroupSummary Datas
        Integer nbrOdgs = [SELECT COUNT() FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :os.Id];
        System.assertEquals(2, nbrOdgs, 'Number of OrderDeliveryGroupSummaries should be 2');

        //END
        Test.stopTest();

        Boolean infoLogExist = false;
        Boolean errorLogExist = false;
        // OrderDeliveryGroupSummary Datas
        OrderDeliveryGroupSummary odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsTakeAwayByOS(os.Id);
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
        // request
        CEL_WRP015_TalendUpdateSaleReq updateSaleRequestWR = CEL_EM006_Sale.buildUpdateSaleRequest(odgs);
        // Nebula logger
        List<Nebula__LogEntry__c> logEntries = [SELECT Id, Nebula__Message__c, Nebula__LoggingLevel__c FROM Nebula__LogEntry__c];

        for (Nebula__LogEntry__c logEntrie : logEntries) {
            if (logEntrie.Nebula__Message__c != null && logEntrie.Nebula__Message__c.startsWith('Finishing update sale successfully'))
                infoLogExist = true;
            if (logEntrie.Nebula__Message__c != null && logEntrie.Nebula__Message__c.startsWith('Sale update failed'))
                errorLogExist = true;
        }

        //Talend Response OK

        System.assertEquals(
            orderSum.OrderNumber,
            updateSaleRequestWR.saleExternalReference,
            'saleExternalReference should be ' + orderSum.OrderNumber
        );
        System.assertEquals(infoLogExist, true, 'Nebula log for Update Sale should be created');
        System.assertEquals(errorLogExist, false, 'ERROR log shouldn\'t be created');
    }

    @IsTest
    private static void test_Update_Sale_KO() {
        // BEGIN
        //Test.startTest();
        Test.startTest();

        //API MOCK TALED
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CEL_CALLOUT_EXPORT_KO_BIS');
        mock.setStatusCode(CEL_HTTP_Utils.StatusCode_BAD_REQUEST);
        mock.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock);

        // get TakeAway ODG
        OrderDeliveryGroup odg = [SELECT Id FROM OrderDeliveryGroup WHERE OrderDeliveryMethod.cel_need_allocation__c = FALSE LIMIT 1];
        // update ODG
        odg.cel_y2_sales_number__c = '8520';
        odg.cel_y2_sales_stump__c = 'FR852';
        update odg;

        // Create OrderSummary
        Order ord = [SELECT Id FROM Order LIMIT 1];
        ord.status = 'Created';
        update ord;

        //OrderSummary
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :ord.Id];
        System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

        //OrderDeliveryGroupSummary Datas
        Integer nbrOdgs = [SELECT COUNT() FROM OrderDeliveryGroupSummary WHERE OrderSummaryId = :os.Id];
        System.assertEquals(2, nbrOdgs, 'Number of OrderDeliveryGroupSummaries should be 2');

        //END
        Test.stopTest();

        Boolean infoLogExist = false;
        Boolean errorLogExist = false;
        // OrderDeliveryGroupSummary Datas
        OrderDeliveryGroupSummary odgs = CEL_DM005_OrderDeliveryGroupSummary.getOdgsTakeAwayByOS(os.Id);
        // OrderSummary Datas
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
        // request
        CEL_WRP015_TalendUpdateSaleReq updateSaleRequestWR = CEL_EM006_Sale.buildUpdateSaleRequest(odgs);
        // Nebula logger
        List<Nebula__LogEntry__c> logEntries = [SELECT Id, Nebula__Message__c, Nebula__LoggingLevel__c FROM Nebula__LogEntry__c];

        for (Nebula__LogEntry__c logEntrie : logEntries) {
            if (logEntrie.Nebula__Message__c != null && logEntrie.Nebula__Message__c.startsWith('Finishing update sale successfully'))
                infoLogExist = true;
            if (logEntrie.Nebula__Message__c != null && logEntrie.Nebula__Message__c.startsWith('Sale update failed'))
                errorLogExist = true;
        }

        //Talend Response KO

        System.assertEquals(
            orderSum.OrderNumber,
            updateSaleRequestWR.saleExternalReference,
            'saleExternalReference should be ' + orderSum.OrderNumber
        );
        System.assertEquals(infoLogExist, false, 'Nebula log for Update Sale should be created');
        System.assertEquals(errorLogExist, true, 'ERROR log shouldn\'t be created');
    }
}