@IsTest
public class CEL_FulfillmentPunctuality_HD_Test {

    @TestSetup
    public static void setupData() {
        CEL_OMS_TestDataFactory.insertAllOrderRelatedDatas();
        
    }

    ///////////// FO Status is Created /////////////

    @IsTest
    static void HD_Created_Late(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;
            
            os.cel_client_promise_date__c = Date.today().addDays(-2);
            update os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Late!!!');
    	}
    }
    
    @IsTest
    static void HD_Created_DeliveryMayBeLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
            OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.cel_expected_delivery_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Delivery May Be Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Delivery May Be Late!!!');
        }
    }
    
    @IsTest
    static void HD_Created_PreparationLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
            OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.cel_expected_preparation_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Preparation Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Preparation Late!!!');
        }
    }

    @IsTest
    static void HD_Created_OnTime(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('On Time', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be On Time!!!');
    	}
    }
    
    ///////////// FO Status is Exported /////////////

    @IsTest
    static void HD_Exported_Late(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;
            
            os.cel_client_promise_date__c = Date.today().addDays(-2);
            update os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Validated';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Late!!!');
    	}
    }
    
    @IsTest
    static void HD_Exported_DeliveryMayBeLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
            OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Exported';
            testFO.cel_expected_delivery_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Delivery May Be Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Delivery May Be Late!!!');
        }
    }
    
    @IsTest
    static void HD_Exported_PreparationLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
            OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Exported';
            testFO.cel_expected_preparation_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Preparation Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Preparation Late!!!');
        }
    }

    @IsTest
    static void HD_Exported_OnTime(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Exported';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('On Time', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be On Time!!!');
    	}
    }

    ///////////// FO Status is Validated /////////////

    @IsTest
    static void HD_Validated_Late(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;
            
            os.cel_client_promise_date__c = Date.today().addDays(-2);
            update os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Validated';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Late!!!');
    	}
    }
    @IsTest
    static void HD_Validated_DeliveryMayBeLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Validated';
            testFO.cel_expected_delivery_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Delivery May Be Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Delivery May Be Late!!!');
    	}
    }
    
    @IsTest
    static void HD_Validated_PreparationLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Validated';
            testFO.cel_expected_preparation_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Preparation Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Preparation Late!!!');
    	}
    }

    @IsTest
    static void HD_Validated_OnTime(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Validated';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('On Time', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be On Time!!!');
    	}
    }

    ///////////// FO Status is On Hold /////////////

    @IsTest
    static void HD_OnHold_TransferLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'On Hold';
            testFO.cel_expected_preparation_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Transfer Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Transfer Late!!!');
    	}
    }
    
    @IsTest
    static void HD_OnHold_OnTime(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'On Hold';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('On Time', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be On Time!!!');
    	}
    }

    ///////////// FO Status is Ready For Pickup /////////////

    @IsTest
    static void HD_ReadyForPickup_Late(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;
            
            os.cel_client_promise_date__c = Date.today().addDays(-2);
            update os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Ready For Pickup';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Late!!!');
    	}
    }

    @IsTest
    static void HD_ReadyForPickup_DeliveryMayBeLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Ready For Pickup';
            testFO.cel_expected_delivery_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Delivery May Be Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Delivery May Be Late!!!');
    	}
    }
    
    @IsTest
    static void HD_ReadyForPickup_OnTime(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Ready For Pickup';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('On Time', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be On Time!!!');
    	}
    }

    ///////////// FO Status is Shipped /////////////

    @IsTest
    static void HD_Shipped_Late(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;
            
            os.cel_client_promise_date__c = Date.today().addDays(-2);
            update os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Shipped';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Late!!!');
    	}
    }
    
    @IsTest
    static void HD_Shipped_DeliveryMayBeLate(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Shipped';
            testFO.cel_expected_delivery_date__c = Date.today().addDays(-2);
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Delivery May Be Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Delivery May Be Late!!!');
    	}
    }
    
    @IsTest
    static void HD_Shipped_OnTime(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Shipped';
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('On Time', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be On Time!!!');
    	}
    }

    ///////////// FO Status is Delivered /////////////

    @IsTest
    static void HD_Delivered_Late(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;
            
            os.cel_client_promise_date__c = Date.today().addDays(-2);
            update os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Ready For Pickup';
            testFO.cel_delivery_datetime__c = Date.today();
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('Late', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be Late!!!');
    	}
    }
    
    @IsTest
    static void HD_Delivered_OnTime(){
        User u = [SELECT Id FROM User WHERE username = :CEL_OMS_TestDataFactory.username LIMIT 1];
        System.runAs(u) {
            // BEGIN
            Test.startTest();
            
            OrderResponse response = createNewOrder();
			OrderSummary os = response.os;
            
            os.cel_client_promise_date__c = Date.today().addDays(2);
            update os;

            FulfillmentOrder testFO = new FulfillmentOrder(
                OrderSummaryId = os.Id,
                cel_fulfillment_order_external_id__c = 'TestFO123',
                FulfilledToName = 'test name',
                Status = 'Created',
                DeliveryMethodId = response.odmId
            );
            insert testFO;
            
            //Update Fulfillment
            testFO.Status = 'Ready For Pickup';
            testFO.cel_delivery_datetime__c = Date.today();
            update testFO;
            
            Test.stopTest();
            
            FulfillmentOrder fulfillmentOrder = [
                SELECT Id, cel_fulfillment_punctuality__c
                FROM FulfillmentOrder
                WHERE orderSummaryId = :os.Id
            ];
            
            System.assertEquals('On Time', fulfillmentOrder.cel_fulfillment_punctuality__c, 'Fulfillment Punctuality should be On Time!!!');
    	}
    }

    // Create New Order
    private static OrderResponse createNewOrder() {
        // Context
        String deliveryMethode_SalesChannel = 'ExpressTestHD';
        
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
                BillingAddress,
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
        OrderSummary os = [SELECT Id, OriginalOrderId, Status FROM OrderSummary WHERE OriginalOrderId = :order.Id LIMIT 1];
            
        OrderResponse response = new OrderResponse();
        response.os = os;
        response.odmId = odm.Id;
        return response;
    }

    private class OrderResponse {
        public OrderSummary os { get; set; }
        public String odmId { get; set; }
    }
}