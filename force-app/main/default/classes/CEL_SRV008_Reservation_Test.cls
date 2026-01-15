/**
 * @description       :
 * @author            : Quentin Debauaudringhien
 * @group             :
 * @Last Modified By   : Ismail Mallek
 * @Last Modified On   : 17-05-2024
 **/
@IsTest
public class CEL_SRV008_Reservation_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
        // The following code runs as user 'u'
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestHD';
            // API MOCK
            StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
            mock.setStaticResource('CEL_CALLOUT_ALGO_ALLOCATION_ONE_OK');
            mock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
            mock.setHeader('Content-Type', 'application/json');
            Test.setMock(HttpCalloutMock.class, mock);

            CEL_OMS_CustomSettings__c setting = new CEL_OMS_CustomSettings__c();
            setting.cel_enable_reservation__c = true;
            insert setting;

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
                CEL_OMS_TestDataFactory.Channel.E_COMMERCE,
                CEL_OMS_TestDataFactory.status_OK
            );

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            OrderDeliveryGroupSummary odgs = [
                SELECT Id, cel_delivery_point__c, OrderSummaryId
                FROM OrderDeliveryGroupSummary
                WHERE OrderSummaryId = :os.Id
                LIMIT 1
            ];

            Schema.Location loc = [SELECT Id, ExternalReference FROM Location WHERE ExternalReference = 'YOUPI' LIMIT 1];
            odgs.cel_delivery_point__c = loc.Id;
            update odgs;

            List<OrderItemSummary> ois = [SELECT Id FROM OrderItemSummary WHERE cel_sku_id__c = '2R142152D.35OB.40.test'];
            delete ois;

            orderSum.Status = CEL_OMS_Constants.status_paymentPending;
            orderSum.cel_payment_journey__c = 'PBL';
            update orderSum;
        }
    }
    @IsTest
    private static void testExport_Reservation_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        // get reservation
        cel_reservation__c reservation = [SELECT ID FROM cel_reservation__c WHERE cel_order_summary__c = :os.Id LIMIT 1];
        //Create Process Exception
        ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
            CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE,
            'Test',
            reservation.Id,
            os.Id
        );
        insert processE;
        //API MOCK CEGID
        CEL_OMS_Reservation_Mock multiMock = createMock();
        Test.setMock(HttpCalloutMock.class, multiMock);

        //Starting Export CEGID
        ID jobID = System.enqueueJob(new CEL_SRV008_Reservation(os.Id));
        //END
        Test.stopTest();

        //CEGID Response OK
        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_TALEND_EXPORT_RESERVATION_OK'];
        CEL_WRP010_TalendExportReservationResp responseWrpOK = CEL_WRP010_TalendExportReservationResp.parse(sr.Body.toString());

        ProcessException pe = CEL_DM009_ProcessExcept.getByReservations(new List<cel_reservation__c>{ reservation })[0];

        List<cel_reservation__c> reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        //Verifier que le status du reservation est EXPORTED
        System.assertEquals(1, reservationList.size(), 'Reservations must be created');
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_EXPORTED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status is EXPORTED'
        );
        //Verifier que la reponse Y2
        System.assertEquals(responseWrpOK.nbr, reservationList.get(0).cel_y2_reservation_number__c, 'Should have Y2 reservation Number');
        System.assertEquals(responseWrpOK.stump, reservationList.get(0).cel_y2_reservation_stump__c, 'Should have Y2 reservation Stump');
        System.assertEquals(responseWrpOK.type, reservationList.get(0).cel_y2_reservation_type__c, 'Should have Y2 reservation Type');
        System.assertNotEquals(null, reservationList.get(0).cel_algo_reservation_id__c, 'Algo reservation Id should not be null');
        System.assertEquals('ACTIVE', reservationList.get(0).cel_reservation_status_algo__c, 'Reservation status Algo should be ACTIVE');
        System.assertEquals('ACTIVE', reservationList.get(0).cel_reservation_status_Y2__c, 'Reservation status Y2 should be ACTIVE');
        //verifier qu'un Process Exception est Resolved
        System.assertEquals('Resolved', pe.Status, 'Process Exception should be Resolved');
    }

    @IsTest
    private static void testExport_Reservation_KO_ALGO() {
        // BEGIN
        //Test.startTest();
        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        //API MOCK CEGID
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('CEL_CALLOUT_TALEND_EXPORT_RESERVATION_KO_ALGO');
        mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_SERVER_ERROR);
        mock2.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock2);
        //Starting Export CEGID
        ID jobID = System.enqueueJob(new CEL_SRV008_Reservation(os.Id));
        //END
        Test.stopTest();

        //Algo Response KO
        StaticResource sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'CEL_CALLOUT_TALEND_EXPORT_RESERVATION_KO_ALGO'];
        CEL_WRP010_TalendExportReservationResp responseWrpKO = CEL_WRP010_TalendExportReservationResp.parse(sr.Body.toString());

        List<cel_reservation__c> reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);
        String resolved = CEL_OMS_Constants.status_resolved;

        Integer peCount = CEL_DM009_ProcessExcept.countByOrderSummaryIdAndTypes(os.Id, new List<String>{CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE});

        //verifier qu'un Process Exception est créé
        System.assertEquals(1, peCount, 'Process Exception should be Created');
        //Verifier que le status du reservation est CREATED
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_CREATED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should still CREATED'
        );
        //Verifier la reponse Y2
        System.assertEquals(responseWrpKO.nbr, reservationList.get(0).cel_y2_reservation_number__c, 'Should have Y2 reservation Number');
        System.assertEquals(responseWrpKO.stump, reservationList.get(0).cel_y2_reservation_stump__c, 'Should have Y2 reservation Stump');
        System.assertEquals(responseWrpKO.type, reservationList.get(0).cel_y2_reservation_type__c, 'Should have Y2 reservation Type');
        System.assertEquals('ACTIVE', reservationList.get(0).cel_reservation_status_Y2__c, 'Reservation status Y2 should be ACTIVE');
        //Verifier la reponse ALGO
        System.assertEquals(null, reservationList.get(0).cel_algo_reservation_id__c, 'Algo reservation Id should be empty');
        System.assertEquals(1, reservationList.get(0).cel_retry_counter_export__c, 'retry counter should be incremented');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_algo__c, 'Reservation status Algo should be INACTIVE');
    }

    @IsTest
    private static void testExport_Reservation_KO() {
        // BEGIN
        //Test.startTest();
        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        //API MOCK CEGID
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('CEL_CALLOUT_TALEND_EXPORT_RESERVATION_KO');
        mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_SERVER_ERROR);
        mock2.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock2);
        //Starting Export CEGID
        ID jobID = System.enqueueJob(new CEL_SRV008_Reservation(os.Id));
        //END
        Test.stopTest();
        String resolved = CEL_OMS_Constants.status_resolved;

        // Process Exception List
        Integer peCount = CEL_DM009_ProcessExcept.countByOrderSummaryIdAndTypes(os.Id, new List<String>{CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE});

        List<cel_reservation__c> reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        //verifier qu'un Process Exception est créé
        System.assertEquals(1, peCount, 'Process Exception should be Created');
        //Verifier que le status du reservation est CREATED
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_CREATED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should still CREATED'
        );
        //Verifier la reponse Y2 an ALGO
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_number__c, 'Y2 reservation Number should be empty');
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_stump__c, 'Y2 reservation Stump should be empty');
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_type__c, 'Y2 reservation Type should be empty');
        System.assertEquals(null, reservationList.get(0).cel_algo_reservation_id__c, 'Algo reservation Id should be empty');
        System.assertEquals(1, reservationList.get(0).cel_retry_counter_export__c, 'retry counter should be incremented');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_algo__c, 'Reservation status Algo should be INACTIVE');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_Y2__c, 'Reservation status Y2 should be INACTIVE');
    }

    @IsTest
    private static void testClose_Reservation_OK() {
        // BEGIN

        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        os.status = 'Canceled';
        update os;

        //API MOCK CEGID
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('CEL_CALLOUT_TALEND_EXPORT_CLOSE_RESERVATION');
        mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        mock2.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock2);
        //Starting Export CEGID

        //END
        Test.stopTest();

        List<cel_reservation__c> reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        System.assertEquals(1, reservationList.size(), 'Reservations must be created');
        //Verifier que le status du reservation est CREATED
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_CANCELLED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should still CREATED'
        );
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_INACTIVE,
            reservationList.get(0).cel_reservation_status_ALGO__c,
            'Reservation status Algo should be INACTIVE'
        );
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_INACTIVE,
            reservationList.get(0).cel_reservation_status_Y2__c,
            'Reservation status Y2 should be INACTIVE'
        );
    }

    @IsTest
    private static void testClose_Reservation_KO() {
        // BEGIN

        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        os.status = 'Canceled';
        update os;

        List<cel_reservation__c> reservationList = [SELECT Id FROM cel_reservation__c WHERE cel_order_summary__c = :os.Id];

        for (cel_reservation__c resa : reservationList) {
            resa.cel_reservation_status_algo__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
            resa.cel_reservation_status_Y2__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
            update resa;
        }

        //API MOCK CEGID
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('CEL_CALLOUT_EXPORT_KO');
        mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_BAD_REQUEST);
        mock2.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock2);
        //Starting Export CEGID

        //END
        Test.stopTest();

        reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        System.assertEquals(1, reservationList.size(), 'Reservations must be created');
        //Verifier que le status du reservation est CREATED
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_CANCELLED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should be Canceled'
        );
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_ACTIVE,
            reservationList.get(0).cel_reservation_status_algo__c,
            'Reservation status Algo should be ACTIVE'
        );
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_ACTIVE,
            reservationList.get(0).cel_reservation_status_Y2__c,
            'Reservation status Y2 should be ACTIVE'
        );
    }

    @IsTest
    private static void testClose_Reservation_BATCH_OK() {
        // BEGIN

        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        os.status = 'Canceled';
        update os;

        List<cel_reservation__c> reservationList = [SELECT Id FROM cel_reservation__c WHERE cel_order_summary__c = :os.Id];

        for (cel_reservation__c resa : reservationList) {
            resa.cel_reservation_status_ALGO__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
            resa.cel_reservation_status_Y2__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
            update resa;
        }

        //API MOCK CEGID
        StaticResourceCalloutMock mock2 = new StaticResourceCalloutMock();
        mock2.setStaticResource('CEL_CALLOUT_TALEND_EXPORT_CLOSE_RESERVATION');
        mock2.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        mock2.setHeader('Content-Type', 'application/json');
        Test.setMock(HttpCalloutMock.class, mock2);

        //BATCH LAUNCH
        Database.executeBatch(new CEL_OMS_BAT005_ClosingResaRetry());
        //END
        Test.stopTest();

        reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        System.assertEquals(1, reservationList.size(), 'Reservations must be created');
        //Verifier que le status du reservation est CREATED
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_CANCELLED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should be Cancelled'
        );
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_INACTIVE,
            reservationList.get(0).cel_reservation_status_ALGO__c,
            'Reservation status Algo should be INACTIVE'
        );
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_INACTIVE,
            reservationList.get(0).cel_reservation_status_Y2__c,
            'Reservation status Y2 should be INACTIVE'
        );
    }

    @IsTest
    private static void test_CompleteResa_afterFO_OK() {
        // BEGIN
        //Test.startTest();
        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        List<cel_reservation__c> reservationList = [SELECT Id FROM cel_reservation__c WHERE cel_order_summary__c = :os.Id];

        for (cel_reservation__c resa : reservationList) {
            resa.cel_reservation_status_Y2__c = CEL_OMS_Constants.RESERVATION_ACTIVE;
            update resa;
        }

        os.status = 'Validated';
        update os;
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
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
        // Get Created OrderDeliveryMethod
        String deliveryMethode_SalesChannel = 'ExpressTestHD';
        OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];
        Order order = [SELECT Id, Status FROM Order ORDER BY createdDate DESC LIMIT 1];

        FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
        fo.status = CEL_OMS_Constants.status_exported;
        update fo;
        Test.setMock(HttpCalloutMock.class, createMock());

        Test.stopTest();

        //Algo Response KO
        List<FulfillmentOrder> FOList = [
            SELECT
                Id,
                Status,
                FulfillmentOrderNumber,
                cel_y2_number__c,
                cel_y2_stump__c,
                cel_y2_type__c,
                cel_y2_number_deposit__c,
                cel_y2_stump_deposit__c,
                cel_capture_status_exported__c,
                cel_retry_counter_Paiement_export__c
            FROM FulfillmentOrder
            WHERE OrderSummaryId = :os.Id
        ];

        reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(os.Id, CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE);

        System.assertEquals(1, reservationList.size(), 'Reservations must be created');
        //Verifier que le status du reservation est Completed
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_COMPLETED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should be COMPLETED '
        );

        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_Y2__c, 'Reservation status Y2 should be ACTIVE');
        //Verifier la reponse ALGO
        System.assertEquals(null, reservationList.get(0).cel_algo_reservation_id__c, 'Algo reservation Id should be empty');
        System.assertEquals(0, reservationList.get(0).cel_retry_counter_export__c, 'retry counter should be 0');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_algo__c, 'Reservation status Algo should be INACTIVE');
    }

    @IsTest
    private static void test_Failed_status_reservation() {
        // BEGIN
        //Test.startTest();
        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        List<cel_reservation__c> reservationList = [SELECT Id FROM cel_reservation__c WHERE cel_order_summary__c = :os.Id];

        os.status = 'Validated';
        update os;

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
        OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);
        // Get Created OrderDeliveryMethod
        String deliveryMethode_SalesChannel = 'ExpressTestHD';
        OrderDeliveryMethod odm = [SELECT Id FROM OrderDeliveryMethod WHERE ReferenceNumber = :deliveryMethode_SalesChannel LIMIT 1];
        Order order = [SELECT Id, Status FROM Order ORDER BY createdDate DESC LIMIT 1];

        FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
        fo.status = CEL_OMS_Constants.status_exported;
        update fo;
        Test.setMock(HttpCalloutMock.class, createMock());

        Test.stopTest();

        //Algo Response KO
        List<FulfillmentOrder> FOList = [
            SELECT
                Id,
                Status,
                FulfillmentOrderNumber,
                cel_y2_number__c,
                cel_y2_stump__c,
                cel_y2_type__c,
                cel_y2_number_deposit__c,
                cel_y2_stump_deposit__c,
                cel_capture_status_exported__c,
                cel_retry_counter_Paiement_export__c
            FROM FulfillmentOrder
            WHERE OrderSummaryId = :os.Id
        ];

        // Process Exception List
        list<ProcessException> peNewList = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(os.Id, CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE);

        reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        System.assertEquals(1, reservationList.size(), 'Reservations must be created');
        //Verifier que le status du reservation est FAILED
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_FAILED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status should be failed'
        );
        //Verifier la reponse Y2 an ALGO
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_number__c, 'Y2 reservation Number should be empty');
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_stump__c, 'Y2 reservation Stump should be empty');
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_type__c, 'Y2 reservation Type should be empty');
        System.assertEquals(null, reservationList.get(0).cel_algo_reservation_id__c, 'Algo reservation Id should be empty');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_algo__c, 'Reservation status Algo should be INACTIVE');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_Y2__c, 'Reservation status Y2 should be INACTIVE');
    }

    @IsTest
    private static void test_not_export_close_reservation_when_reservation_Canceled_and_close_pe_related() {
        // BEGIN
        //Test.startTest();
        Test.startTest();
        OrderSummary os = [SELECT Id, Status FROM OrderSummary ORDER BY createdDate DESC LIMIT 1];

        // get reservation
        cel_reservation__c reservation = [SELECT ID FROM cel_reservation__c WHERE cel_order_summary__c = :os.Id LIMIT 1];
        //Create Process Exception
        ProcessException processE = CEL_OMS_Utils.createProcessExceptionFromType(
            CEL_OMS_Constants.TALEND_EXPORT_RESA_PE_TYPE,
            'Test',
            reservation.Id,
            os.Id
        );
        insert processE;
        reservation.cel_algo_reservation_id__c = null;
        reservation.cel_y2_reservation_number__c = null;
        reservation.cel_y2_reservation_stump__c = null;
        reservation.cel_y2_reservation_type__c = null;
        reservation.cel_reservation_status__c = 'CANCELLED';
        update reservation;
        Test.stopTest();
        ProcessException pe = CEL_DM009_ProcessExcept.getByReservations(new List<cel_reservation__c>{ reservation })[0];
        List<cel_reservation__c> reservationList = CEL_DM016_Reservation.getByOrderSummaryId(os.Id);

        //Verifier que le status du reservation est CANCELLED
        System.assertEquals(
            CEL_OMS_Constants.RESERVATION_CANCELLED,
            reservationList.get(0).cel_reservation_status__c,
            'Reservation status is Canceled'
        );
        //verifier qu'un Process Exception est Resolved
        System.assertEquals('Resolved', pe.Status, 'Process Exception should be Resolved');
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_number__c, 'Y2 reservation Number should be empty');
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_stump__c, 'Y2 reservation Stump should be empty');
        System.assertEquals(null, reservationList.get(0).cel_y2_reservation_type__c, 'Y2 reservation Type should be empty');
        System.assertEquals(null, reservationList.get(0).cel_algo_reservation_id__c, 'Algo reservation Id should be empty');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_algo__c, 'Reservation status Algo should be INACTIVE');
        System.assertEquals('INACTIVE', reservationList.get(0).cel_reservation_status_Y2__c, 'Reservation status Y2 should be INACTIVE');
    }

    public static CEL_OMS_Reservation_Mock createMock() {
        // API MOCK
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource('callout:CEL_Algo/algo/api/v3/allocations/calculate-homedelivery', 'CEL_CALLOUT_ALGO_ALLOCATION_OK');
        multimock.setStaticResource('callout:Cel_Talend/reservation/oms/create', 'CEL_CALLOUT_TALEND_EXPORT_RESERVATION_OK');
        multimock.setStaticResource('callout:Cel_Talend/reservation/oms/close', 'CEL_CALLOUT_TALEND_EXPORT_CLOSE_RESERVATION');
        multimock.setStaticResource('callout:Cel_Talend/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/order/oms/update', 'CEL_CALLOUT_EXPORT_OK');

        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/reservation/oms/create', 'CEL_CALLOUT_TALEND_EXPORT_RESERVATION_OK');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/reservation/oms/close', 'CEL_CALLOUT_TALEND_EXPORT_CLOSE_RESERVATION');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/order/oms/update', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        multimock.setHeader('Content-Type', 'application/json');

        CEL_OMS_Reservation_Mock rsMock = new CEL_OMS_Reservation_Mock();
        rsMock.setMultiStaticResourceCalloutMock(multimock);
        return rsMock;
    }
}