/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 21-01-2025
 * @last modified by  : Quentin Debauaudringhien
**/
public with sharing class NAVERRefundResponseWrapper {
    //Replay Message Infos
    public String code { get; set; }
    public String message { get; set; }
    public String dyuYv { get; set; }
    public NAVERRefundReplyWrapper body { get; set; }

    public class NAVERRefundReplyWrapper {
        public String paymentId { get; set; }
        public String payHistId { get; set; }
        public String primaryPayMeans { get; set; }
        public Integer primaryPayCancelAmount { get; set; }
        public Integer primaryPayRestAmount { get; set; }
        public Integer npointCancelAmount { get; set; }
        public Integer npointRestAmount { get; set; }
        public Integer giftCardCancelAmount { get; set; }
        public Integer giftCardRestAmount { get; set; }
        public Integer discountCancelAmount { get; set; }
        public Integer discountRestAmount { get; set; }
        public Integer taxScopeAmount { get; set; }
        public Integer taxExScopeAmount { get; set; }
        public Integer taxScopeRestAmount { get; set; }
        public Integer taxExScopeRestAmount { get; set; }
        public Integer environmentDepositAmount { get; set; }
        public Integer environmentDepositRestAmount { get; set; }
        public String  cancelYmdt { get; set; }
        public Integer totalRestAmount { get; set; }
        public Integer applyRestAmount { get; set; }  
    }
    
     public static NAVERRefundResponseWrapper parse(String json) {
        return (NAVERRefundResponseWrapper) System.JSON.deserialize(json, NAVERRefundResponseWrapper.class);
    }
}