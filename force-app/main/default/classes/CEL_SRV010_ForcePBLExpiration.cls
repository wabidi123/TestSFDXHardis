/**
 * @description       : 
 * @author            : Quentin Debauaudringhien
 * @group             : 
 * @last modified on  : 31-01-2024
 * @last modified by  : Quentin Debauaudringhien
**/
public class CEL_SRV010_ForcePBLExpiration implements Queueable, Database.AllowsCallouts {

    // Attributes
    private Id orderSumId;

    // Constructors
    public CEL_SRV010_ForcePBLExpiration(Id ordSumId) {
        orderSumId = ordSumId;
    }

    // Execute Method Queable
    public void execute(QueueableContext context) {        
        CEL_SRV007_AdyenPSP.forcePBLExpiration(orderSumId);
    }

}