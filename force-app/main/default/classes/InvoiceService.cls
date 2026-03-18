public with sharing class InvoiceService {
    
    public static Boolean isInvoiceCreated = false;

    public static void handleAfterInsert(Map<Id, Placement__c> newPlacements) {
        if (isInvoiceCreated) return;
        
        List<Invoice__c> invoicesToInsert = new List<Invoice__c>();
        
        for (Placement__c placement : newPlacements.values()) {
            if (placement.Employer__c != null && placement.Package__c != null) {
                Invoice__c inv = new Invoice__c();
                inv.Employer__c = placement.Employer__c;
                inv.Placement__c = placement.Id;
                inv.Invoice_Amount__c = placement.Package__c * 0.10; 
                inv.Invoice_Date__c = Date.today();
                inv.Payment_Status__c = 'Pending';
                
                invoicesToInsert.add(inv);
            }
        }
        
        if (!invoicesToInsert.isEmpty() && Schema.sObjectType.Invoice__c.isCreateable()) {
            isInvoiceCreated = true;
            insert invoicesToInsert;
        }
    }
}
