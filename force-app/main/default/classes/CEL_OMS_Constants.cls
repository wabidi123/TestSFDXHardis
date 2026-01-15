/**
 * @File Name          : CEL_OMS_Constants.apxc
 * @Description        :
 * @Author             : Quentin Debaudringhien
 * @Group              :
 * @Last Modified By   : Ahmed Jouini
 * @Last Modified On   : 02-06-2025
 * @Modification Log   :
 * Ver       Date            Author      		    Modification
 * 1.0    21-10-2022   Quentin Debaudringhien         Initial Version
 **/
public with sharing class CEL_OMS_Constants {
    /* Endpoint KEY */
    public static final String ALGO_ALLOCATION_HD = 'ALGO_ALLOCATION_HD';
    public static final String ALGO_ALLOCATION_CC = 'ALGO_ALLOCATION_CC';
    public static final String ALGO_INIT_STOCK = 'ALGO_INIT_STOCK';
    public static final String MULESOFT_KCP_CYB_REFUND = 'MULESOFT_KCP_CYB_REFUND';
    public static final String ALGO_QUOTA_INIT = 'ALGO_QUOTA_INIT';
    public static final String ALGO_QUOTA_DELETE = 'ALGO_QUOTA_DELETE';    
    public static final String ALGO_UPDATE_CONSUMTION = 'ALGO_UPDATE_CONSUMTION';
    public static final String TALEND_EXPORT_FO = 'TALEND_EXPORT_FO_Y2';
    public static final String TALEND_EXPORT_FO_Y2_CAPTURE_STATUS = 'TALEND_EXPORT_FO_Y2_CAPTURE_STATUS';
    public static final String TALEND_EXPORT_RESERVATION = 'TALEND_EXPORT_RESERVATION';
    public static final String TALEND_CLOSE_RESERVATION = 'TALEND_CLOSE_RESERVATION';
    public static final String CYBERSOURCE_AUTHORIZATION_REVERSAL = 'CYBERSOURCE_AUTHORIZATION_REVERSAL';
    public static final String CYBERSOURCE_RE_AUTHORIZATION = 'CYBERSOURCE_RE_AUTHORIZATION';
    public static final String ADYEN_AUTHORIZATION_REVERSAL = 'ADYEN_AUTHORIZATION_REVERSAL';
    public static final String ADYEN_RE_AUTHORIZATION = 'ADYEN_RE_AUTHORIZATION';
    public static final String ADYEN_PBL = 'ADYEN_PBL';
    public static final String CYBERSOURCE_TRANSACTION_DETAILS = 'CYBERSOURCE_TRANSACTION_DETAILS';
    public static final String CYBERSOURCE_SOAP_AUTH_REVERSAL = 'CYBERSOURCE_SOAP_AUTH_REVERSAL';
    public static final String TALEND_REGISTER_SALE = 'TALEND_REGISTER_SALE';
    public static final String TALEND_UPDATE_SALE = 'TALEND_UPDATE_SALE';
    public static final String TALEND_GENERATE_DOCUMENT = 'TALEND_GENERATE_DOCUMENT';

    public static final String algo_processException = 'Algo_allocation';
    public static final String ALGO_RESERVATION_PE = 'Algo_Reservation_Allocation';
    public static final String logger_processException = 'logger';
    public static final String productFamily_delivery = 'Delivery';
    public static final String eco_channel = 'CELINE-ONLINE-STORE';
    public static final String deliveryHD_small = 'HD';
    public static final String deliveryCC_small = 'CC';
    public static final String DELIVERY_TA_SMALL = 'TA';
    public static final String DELIVERY_MIX_BASKET = 'MU';
    public static final String fulfillmentType_classic = 'Classic';
    public static final String status_created = 'Created';
    public static final String status_allocationFailed = 'Allocation Failed';
    public static final String status_ReservationFailed = 'Reservation Failed';
    public static final String status_validated = 'Validated';
    public static final String status_exported = 'Exported';
    public static final String status_onHold = 'On hold';
    public static final String status_canceled = 'Canceled';
    public static final String status_cancelled = 'Cancelled';
    public static final String status_rejected = 'Rejected';
    public static final String STATUS_DELIVERED = 'Delivered';
    public static final String STATUS_ERROR = 'Error';
    public static final String STATUS_FRAUD_CHECK_PENDING= 'Fraud Check Pending';
    public static final String status_paymentPending = 'Payment Pending';
    public static final String payment_status_processed = 'Processed';
    public static final String status_ignored = 'Ignored';
    public static final String status_resolved = 'Resolved';
    public static final String paymentMethodType_card = 'CardPaymentMethod';
    public static final String paymentMethodName_card = 'CREDIT_CARD';
    public static final String paymentMethodType_digitalWallet = 'DigitalWallet';
    public static final String paymentMethodType_AlternativePaymentMethod= 'AlternativePaymentMethod';
    public static final String paymentMethodName_paypal = 'PAYPAL';
    public static final String paymentMethodName_bankTransfer = 'BANK_TRANSFER';
    public static final String paymentMethodType_bankTransfer = 'Bank Transfer';
    public static final String talendY2PaymentStatusOrderAction = 'UPDATE_PAYMENT';
    public static final String reason_total_cancelation = 'Order Total Cancellation';
    public static final Integer export_retry_limit = 3;
    public static final Integer EXPORT_RESERVATION_RETRY_LIMIT = 3;
    public static final String interaction_type_authorization = 'Authorization';
    public static final String interaction_type_capture = 'Capture';
    public static final String interaction_status_success = 'Success';
    public static final String interaction_status_failed = 'Failed';
    public static final String PAYMENT_AUTH_STATUS_DRAFT = 'Draft';
    public static final String PAYMENT_AUTH_STATUS_PROCESSED = 'Processed';
    public static final String PAYMENT_AUTH_STATUS_FAILED = 'Failed';
    public static final String REAUTH_ADYEN_SHOPPER_INTERACTION = 'ContAuth';
    public static final String REAUTH_ADYEN_RECURRING_PROCESSING_MODEL = 'UnscheduledCardOnFile';
    public static final String ADYEN_RETURN_URL = 'https://www.celine.com';
    public static final String ALGO_SHORTAGE_ERROR_CODE = 'ERR-201-PRODUCT_NOT_AVAILABLE_IN_STOCK';
    // Process Exception Category
    public static final String processExceptionCategory_alloc = 'Allocation';
    public static final String processExceptionCategory_splitReallocation = 're-split allocation';
    public static final String processExceptionCategory_CC_MultiShips = 'C&C multi shipment';
    // Process Exception Severity
    public static final String processExceptionSeverity_high = 'High';
    public static final String processExceptionSeverity_medium = 'Medium';
    public static final String processExceptionSeverity_low = 'Low';
    // Process Exception Priority
    public static final String processExceptionPriority_high = 'High';
    public static final String processExceptionPriority_medium = 'Medium';
    public static final String processExceptionPriority_low = 'Low';
    public static final String queue_SOM_support = 'SOM_Support';
    public static final String queue_CSC_BO_EU = 'CSC_BO_EU';
    public static final String QUEUE_ECOM_Task = 'cel_ecom_task_assignation';
    // Business Process Exception types
    public static List<String> ListOfBusinessPE = new List<String>{
        'Payment Capture Failed',
        'Global Shortage',
        'Partial Shortage',
        'Late Cancellation',
        'Fraud Check Issue at preparation step',
        'The entire sku is KO for ASQ reason',
        'This is a C&C order with multiple shipments',
        'This is a reallocated order with extra FO\'s',
        'PBL link is expired',
        'Reservation failure',
        'Technical issue identified by the store',
        'Bank Transfer - Outstanding payment since 4 days'
    };

    // Allocation Process Exception types
    public static List<String> PROCESS_EXCEPTION_ALLOCATION_TYPES = new List<String>{
        CEL_OMS_Constants.ALLOCATION_SHORTAGE_PE_TYPE,
        CEL_OMS_Constants.ALLOCATION_COLLECT_POINT_NOT_FOUND_PE_TYPE,
        CEL_OMS_Constants.GLOBAL_ALLOCATION_PE_TYPE,
        CEL_OMS_Constants.PARTIAL_ALLOCATION_PE_TYPE,
        CEL_OMS_Constants.RESERVATION_SHORTAGE_PE_TYPE 
    };
    public static final Set<String> LANGUAGES_WITH_DOCUMENT_ATTACHMENT = new Set<String>{ 'EN' };

    // Payment Process Exception types
    public static List<String> PROCESS_EXCEPTION_PAYMENT_TYPES = new List<String>{
        CEL_OMS_Constants.PAYMENT_CAPTURE_FAILED_PE_TYPE,
        CEL_OMS_Constants.PSP_INTEGRATION_PE_TYPE,
        CEL_OMS_Constants.PAYMENT_PENDING_ORDER_PE_TYPE
    };

    public static final String dateTimeFormat = 'yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'';

    public static ID personAccountRtID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();

    // Fufillment Capture Statuses
    public static final String captureStatus_captured = 'Captured';
    public static final String captureStatus_captureFailed = 'Capture Failed';
    public static final String captureStatus_needReAuth = 'Capture Failed - Need reAuth';
    // CyberSource Initiator Type and Transaction Reason
    public static final String cybersourceInitiatorTypeMerchant = 'merchant';
    public static final String cybersourceMerchantInitiatedTransactionReasonReAuth = '3';
    public static final String cybersource_pending = 'PENDING';
    public static final String cybersource_transmitted = 'TRANSMITTED';
    public static final String CYB_AUTH_REVERSED = 'AUTH_REVERSED';
    public static final String CYB_AUTH_REVERSAL_FAILED = 'FAILED';
    public static final String CYB_AUTH_REVERSAL_ACCEPT = 'ACCEPT';
    public static final String CYB_AUTH_REVERSAL_REJECT = 'REJECT';
    // Fufillment Manual Capture Recovery Statuses
    public static final String captureRecoveryStatus_KONotFound = 'KO_NOT_FOUND';
    public static final String captureRecoveryStatus_KOAmountNotEqual = 'KO_FO_AMOUNT_NOT_EQUAL';
    public static final String captureRecoveryStatus_OK = 'CAPTURE_OK';
    //Email Template Names
    public static final String OMS_MONITORING_EMAIL_CAPTURE_FAILED = 'CAPTURE_FAILED';
    public static final String OMS_MONITORING_EMAIL_INCOMING_TRANSFER_KO= 'TFO_Incoming_Transfer_KO_Cancellation';
    public static final String OMS_MONITORING_EMAIL_INCOMING_TRANSFER_BLOCK= 'TFO_Incoming_Transfer_BLOCK_Cancellation';
    public static final String OMS_MONITORING_EMAIL_TFO_CANCELLATION_CLR= 'TFO_Client_Request_Cancellation';
    public static final String OMS_MONITORING_EMAIL_STOCK_PREPARATION= 'OS_Stock_Preparation';

    //Payment Journeyc
    public static final String PAYMENT_JOURNEY_NORMAL = 'Normal';
    public static final String PAYMENT_JOURNEY_PBL = 'PBL';
    public static final String PAYMENT_JOURNEY_MOTO = 'MOTO';
    public static final String PAYMENT_JOURNEY_MULTI = 'Multi';
    //Reservation Status
    public static final String RESERVATION_CREATED = 'CREATED';
    public static final String RESERVATION_EXPORTED = 'EXPORTED';
    public static final String RESERVATION_CANCELLED = 'CANCELLED';
    public static final String RESERVATION_COMPLETED = 'COMPLETED';
    public static final String RESERVATION_ACTIVE = 'ACTIVE';
    public static final String RESERVATION_INACTIVE = 'INACTIVE';
    public static final String RESERVATION_FAILED = 'FAILED';
    //Reservation Type
    public static final String TYPE_FO = 'FO';
    public static final String TYPE_TA = 'TA';
    //Adyen Reauthorization Status
    public static final String ADYEN_RE_AUTH_STATUS_PENDING = 'RE_AUTH_PENDING';
    public static final String ADYEN_RE_AUTH_STATUS_FAILED = 'RE_AUTH_FAILED';
    public static final String ADYEN_RE_AUTH_STATUS_SUCCESSFUL = 'RE_AUTH_SUCCESSFUL';
    //Document Status
    public static final String DOCUMENT_IN_PROGRESS = 'IN PROGRESS';
    public static final String DOCUMENT_ERROR = 'ERROR';
    //PROCESS EXCEPTION TYPE
    public static final String TALEND_EXPORT_RESA_PE_TYPE = 'TER';
    public static final String TALEND_EXPORT_FULFILLMENT_PE_TYPE = 'TEF';
    public static final String TALEND_EXPORT_CLOSE_RESA_PE_TYPE = 'CRE';
    public static final String TALEND_LOG_PE_TYPE = 'LOG';
    public static final String TALEND_REGISTER_SALE_PE_TYPE = 'TRS';
    public static final String TALEND_UPDATE_SALE_PE_TYPE = 'TUS';
    public static final String TALEND_ADYEN_PBL_EXPIRATION = 'FPE';
    public static final String SPLIT_SHIPMENT_REALLOCATION_PE_TYPE = 'SSR';
    public static final String ALLOCATION_SHORTAGE_PE_TYPE = 'SHO';
    public static final String RESERVATION_SHORTAGE_PE_TYPE = 'RES';
    public static final String TALEND_GENERATE_DOCUMENT_PE_TYPE = 'TDG';
    public static final String FRAUD_CHECK_PENDING_PE_TYPE = 'FCP';
    public static final String PAYMENT_CAPTURE_FAILED_PE_TYPE = 'PCF';
    public static final String PAYMENT_RE_AUTHORIZATION_FAILED_PE_TYPE = 'RAF';
    public static final String ALLOCATION_COLLECT_POINT_NOT_FOUND_PE_TYPE = 'CNF';
    public static final String GLOBAL_ALLOCATION_PE_TYPE = 'GAF';
    public static final String PARTIAL_ALLOCATION_PE_TYPE = 'PAF';
    public static final String MULTI_SHIPMENT_CC_PE_TYPE = 'MSC';
    public static final String PSP_INTEGRATION_PE_TYPE = 'PIF';
    public static final String PAYMENT_PENDING_ORDER_PE_TYPE = 'PPO';
    public static final String TALEND_EXPORT_PAYMENT_PE_TYPE = 'TEP';
    public static final String SEND_MONITORING_EMAIL_PE_TYPE = 'SME';
    public static final String OUTSTANDING_PAYMENT_PE_TYPE = 'OOP';
    public static final String PAYMENT_REFUND_FAILED = 'PRF';
    public static final String PREORDER_CAMPAIGN_LINK_PRODUCT = 'POP';
    public static final String PREORDER_CAMPAIGN_LINK_TRACKINGLINE = 'POT';
    public static final String PREORDER_CAMPAIGN_UPDATE_ALGO_CONSUMPTION = 'POA';
    public static final String ALGO_INITIALIZATION_PREORDER_PE_TYPE = 'POI';
    public static final String ALGO_CLOSING_PREORDER_PE_TYPE = 'POC';
    //EXPORT INIT STATUS
    public static final String EXPORT_ERROR = 'ERROR';   
    public static final String EXPORT_NEW = 'NEW'; 
    public static final String EXPORT_EXPORTED = 'EXPORTED'; 
    public static final String COMPLETED = 'COMPLETED'; 
    public static final String CLOSED = 'CLOSED'; 

    //SalesChannel
    public static final String SALES_CHANNEL_ECOMMERCE = 'E-Commerce';
    public static final String SALES_CHANNEL_SEAMLESS = 'Seamless';
    public static final String SALES_CHANNEL_CSC = 'CSC';
    //ODGS TYPE
    public static final String TYPE_PREORDER = 'PREORDER';

    // Payment event type(cel_Payment_Result)
    public static final String PAYMENT_EVENT_CAPTURE_TYPE = 'CAPTURE';
    public static final String PAYMENT_EVENT_AUTHORIZATION_TYPE = 'AUTHORIZATION';
    public static final String PAYMENT_EVENT_REFUND_TYPE = 'REFUND';

    // Tracking Line :SalesChannel
    public static final String TRACKING_LIGNE_SEAMLESS_PRE_ORDER = 'SPO';
    
    // Tracking Line : Status 
    public static final String TRACKING_LINE_STATUS_ACTIVE = 'ACT';
    public static final String TRACKING_LINE_STATUS_ALERT = 'ALE';

    //REGION
    public static final String REGION_EMEA = 'EUROPE MIDDLE EAST & AFRICA';

    //Custom label 
    public static final String LABEL_ORDER = 'Label_Order';
    public static final String LABEL_FULFIIMENT = 'Label_Fulfillment';

    //Payment Gateway Provider
    public static final String PAYMENT_PROVIDER_ADYEN = 'Adyen_Provider';

    //Email
    public static final String EMAIL_SUPPORT_OMS = 'support.oms@celine.fr';
}