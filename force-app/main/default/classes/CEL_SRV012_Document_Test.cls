/**
 * @description       :
 * @author            : Ismail Mallek
 * @group             :
 * @last modified on  : 31-10-2024
 * @last modified by  : Ahmed Jouini
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0   25-03-2024   Ismail Mallek   Initial Version
 * Ticket : CELOMS-1488 [DOCUMENT] Retry document generation
 **/
@IsTest
public class CEL_SRV012_Document_Test {
    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();

        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // Context
            String deliveryMethode_SalesChannel = 'ExpressTestCC';
            String store_external_reference = '101010101010';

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

            //Account Store
            Account store = new Account(
                cel_store_code_Y2__c = store_external_reference,
                Name = 'HAVANA',
                RecordTypeId = CEL_Constants.storeRtID,
                cel_store_email__c = 'test@test.test',
                cel_store_type_yext__c = 'B2_MALL_BOUTIQUE'
            );
            insert store;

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

            // Create OrderSummary
            order.status = 'Created';
            update order;

            //OrderSummary
            OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id];
            System.assertEquals('Validated', os.status, 'Order summary status should be Validated');

            // OrderSummary Datas
            OrderSummary orderSum = CEL_DM001_OrderSummary.getById(os.Id);

            //insert FO
            FulfillmentOrder fo = CEL_OMS_TestDataFactory.insertFulfillmentOrder(order, a, orderSum, odm);
            //On vérifie que le FO existe
            System.assertNotEquals(null, fo.Id, 'Fulfillment Order should exist');

            os.cel_allocation_done__c = true;
            os.cel_is_order_with_deposit__c = true;
            os.cel_purchase_store__c = store_external_reference;
            update os;
            fo.status = 'Exported';
            update fo;
        }
    }

    /**
     * @description
     * @author Ismail Mallek | 07-03-2024
     **/
    @IsTest
    private static void testGenerateDocument_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // API MOCK
            Test.setMock(HttpCalloutMock.class, createMockOK());

            // get the document created
            cel_document__c document = [
                SELECT
                    Id,
                    CreatedDate,
                    Name,
                    cel_parent_email_tracking__r.cel_order_summary__c,
                    cel_status__c,
                    cel_document_type__c,
                    cel_retry_number__c
                FROM cel_document__c
                LIMIT 1
            ];

           CEL_SRV012_Document.generateDocument(document.Id);
            //END
            Test.stopTest();

            List<cel_document__c> documents = [
                SELECT Id, CreatedDate, cel_status__c, Name, cel_document_type__c, cel_parent_email_tracking__c, cel_retry_number__c, RecordType.Name
                FROM cel_document__c
            ];
            cel_email_tracking__c emailTracking = [
                SELECT Id, CreatedDate, cel_status__c
                FROM cel_email_tracking__c
                WHERE Id = :documents[0].cel_parent_email_tracking__c
                LIMIT 1
            ];

            System.assertEquals(1, documents.size(), 'a Document should be created');
            System.assertEquals(CEL_OMS_Constants.DOCUMENT_IN_PROGRESS, documents[0].cel_status__c, 'a Document Status should be IN PROGRESS');
            System.assertEquals('NEW', emailTracking.cel_status__c, 'related EmailTracking Status should be NEW');
            System.assertEquals('Document OMS', documents[0].RecordType.Name, 'a Document recordType should be Document OMS');
        }
    }

    /**
     * @description
     * @author Ismail Mallek | 07-03-2024
     **/
    @IsTest
    private static void testGenerateDocument_KO() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // API MOCK
            Test.setMock(HttpCalloutMock.class, createMockKO());

            // get the document created
            cel_document__c document = [
                SELECT
                    Id,
                    CreatedDate,
                    Name,
                    cel_status__c,
                    cel_document_type__c,
                    cel_retry_number__c,
                    cel_parent_email_tracking__r.cel_order_summary__c
                FROM cel_document__c
                LIMIT 1
            ];
            CEL_SRV012_Document.generateDocument(document.Id);

            //END
            Test.stopTest();

            List<cel_document__c> documents = [
                SELECT
                    Id,
                    CreatedDate,
                    cel_status__c,
                    Name,
                    cel_document_type__c,
                    cel_error_description__c,
                    cel_retry_number__c,
                    cel_parent_email_tracking__r.cel_order_summary__c
                FROM cel_document__c
            ];
            List<OrderSummary> osList = [SELECT Id, OriginalOrderId, Status FROM OrderSummary];
            System.assertEquals(1, osList.size(), 'The OrderSummary list must contain 1 element.');

            List<ProcessException> pe = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                osList[0].Id,
                CEL_OMS_Constants.TALEND_GENERATE_DOCUMENT_PE_TYPE
            );

            System.assertEquals(1, documents.size(), 'a Document should be created');
            System.assertEquals(CEL_OMS_Constants.DOCUMENT_ERROR, documents[0].cel_status__c, 'a Document Status should be ERROR');
            System.assertNotEquals(null, documents[0].cel_error_description__c, 'a Document error description should not be Empty');
            System.assertEquals(1, pe.size(), 'a Prcess Exception should be created');
        }
    }

    @IsTest
    private static void testDocumentGenerated_OK() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();

            // API MOCK
            Test.setMock(HttpCalloutMock.class, createMockOK());

            // get the document created
            cel_document__c document = [
                SELECT
                    Id,
                    CreatedDate,
                    Name,
                    cel_status__c,
                    cel_document_type__c,
                    cel_retry_number__c,
                    cel_parent_email_tracking__r.cel_order_summary__c
                FROM cel_document__c
                LIMIT 1
            ];
            CEL_SRV012_Document.generateDocument(document.Id);

            document.cel_status__c = 'GENERATED';
            update document;
            //END
            Test.stopTest();

            List<cel_document__c> documents = [
                SELECT
                    Id,
                    CreatedDate,
                    cel_status__c,
                    Name,
                    cel_document_type__c,
                    cel_retry_number__c,
                    cel_parent_email_tracking__c,
                    cel_parent_email_tracking__r.cel_order_summary__c,
                    RecordType.Name
                FROM cel_document__c
            ];
            cel_email_tracking__c emailTracking = [
                SELECT Id, CreatedDate, cel_status__c
                FROM cel_email_tracking__c
                WHERE Id = :documents[0].cel_parent_email_tracking__c
                LIMIT 1
            ];

            System.assertEquals(1, documents.size(), 'a Document should be created');
            System.assertEquals('GENERATED', documents[0].cel_status__c, 'a Document Status should be GENERATED');
            System.assertEquals('READY TO SEND', emailTracking.cel_status__c, 'related EmailTracking Status should be READY TO SEND');
            System.assertEquals('Document OMS', documents[0].RecordType.Name, 'a Document recordType should be Document OMS');
        }
    }
    @IsTest
    private static void testDocumentGenerated_KO_Generate_PE() {
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];

        System.runAs(u) {
            // BEGIN
            Test.startTest();
            // API MOCK
            Test.setMock(HttpCalloutMock.class, createMockOK());
            // // get the document created
            cel_document__c document = [
                SELECT
                    Id,
                    CreatedDate,
                    Name,
                    cel_parent_email_tracking__r.cel_order_summary__c,
                    cel_status__c,
                    cel_retry_number__c,
                    cel_document_type__c,
                    (
                        SELECT
                            Id,
                            OwnerId,
                            AttachedToId,
                            CaseId,
                            Message,
                            Category,
                            ExternalReference,
                            OrderSummaryId,
                            Priority,
                            Severity,
                            Status,
                            cel_type__c
                        FROM ProcessExceptions
                    )
                FROM cel_document__c
                LIMIT 1
            ];

            CEL_SRV012_Document.generateDocument(document.Id);
            document.cel_status__c = 'ERROR';
            update document;
            //END
            Test.stopTest();

            List<cel_document__c> documents = [
                SELECT
                    Id,
                    CreatedDate,
                    cel_status__c,
                    Name,
                    cel_parent_email_tracking__r.cel_order_summary__c,
                    cel_document_type__c,
                    cel_retry_number__c,
                    cel_parent_email_tracking__c,
                    RecordType.Name
                FROM cel_document__c
            ];
            List<OrderSummary> osList = [SELECT Id, OriginalOrderId, Status FROM OrderSummary];
            System.assertEquals(1, osList.size(), 'The OrderSummary list must contain 1 element.');
            List<ProcessException> pe = CEL_DM009_ProcessExcept.getPE_ByOrderSummaryIdAndType(
                osList[0].Id,
                CEL_OMS_Constants.TALEND_GENERATE_DOCUMENT_PE_TYPE
            );
            System.assertEquals(1, pe.size(), 'a Prcess Exception should be created');
        }
    }

    /**
     * @description
     * @author Ismail Mallek | 25-03-2024
     * @return MultiStaticResourceCalloutMock
     **/
    public static MultiStaticResourceCalloutMock createMockOK() {
        // API MOCK
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource('callout:CEL_Algo/algo/api/v3/allocations/calculate-clickandcollect', 'CEL_CALLOUT_ALGO_ALLOCATION_CC_OK');
        multimock.setStaticResource('callout:Cel_Talend/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/document/oms/create', 'CEL_CALLOUT_TALEND_EMPTY_BODY_RESPONSE');

        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/order/oms/create', 'CEL_CALLOUT_EXPORT_OK');
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/document/oms/create', 'CEL_CALLOUT_TALEND_EMPTY_BODY_RESPONSE');
        multimock.setStatusCode(CEL_HTTP_Utils.StatusCode_OK);
        multimock.setHeader('Content-Type', 'application/json');
        return multimock;
    }

    /**
     * @description
     * @author Ismail Mallek | 25-03-2024
     * @return MultiStaticResourceCalloutMock
     **/
    public static MultiStaticResourceCalloutMock createMockKO() {
        // API MOCK
        MultiStaticResourceCalloutMock multimock = new MultiStaticResourceCalloutMock();
        multimock.setStaticResource('callout:Cel_Talend/services/rest/v2/document/oms/create', 'CEL_CALLOUT_EXPORT_KO_BIS');
        multimock.setStaticResource('callout:Cel_Talend/document/oms/create', 'CEL_CALLOUT_EXPORT_KO_BIS');
        multimock.setStatusCode(CEL_HTTP_Utils.StatusCode_BAD_REQUEST);
        multimock.setHeader('Content-Type', 'application/json');
        return multimock;
    }
}