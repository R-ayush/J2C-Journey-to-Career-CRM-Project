@isTest
public class PlacementTriggerTest {

    @testSetup
    static void setupData() {
        Employer__c emp = TestDataFactory.createEmployers(1, true)[0];
        Job__c job = TestDataFactory.createJobs(emp.Id, 1, true)[0];
        List<Candidate__c> cands = TestDataFactory.createCandidates(job.Id, 200, true);
    }

    @isTest
    static void testPlacementAfterInsertCreatesInvoice() {
        Employer__c emp = [SELECT Id FROM Employer__c LIMIT 1];
        Job__c job = [SELECT Id FROM Job__c LIMIT 1];
        List<Candidate__c> cands = [SELECT Id FROM Candidate__c];

        List<Placement__c> placements = new List<Placement__c>();
        for (Candidate__c c : cands) {
            placements.add(new Placement__c(
                Candidate__c = c.Id,
                Employer__c = emp.Id,
                Job__c = job.Id,
                Package__c = 150000,
                Invoice_Status__c = 'Pending'
            ));
        }

        Test.startTest();
        insert placements;
        Test.stopTest();

        List<Invoice__c> invoices = [SELECT Id, Invoice_Amount__c, Payment_Status__c FROM Invoice__c];
        System.assertEquals(200, invoices.size(), 'Invoice should be created for each Placement');
        System.assertEquals(15000, invoices[0].Invoice_Amount__c, 'Invoice should be 10% of Package');
    }
}
