@isTest
public class InvoiceServiceTest {
    
    @testSetup
    static void setupData() {
        Employer__c emp = TestDataFactory.createEmployers(1, true)[0];
        Job__c job = TestDataFactory.createJobs(emp.Id, 1, true)[0];
        List<Candidate__c> cands = TestDataFactory.createCandidates(job.Id, 5, true);
    }
    
    @isTest
    static void testMissingPackageNegativeScenario() {
        Employer__c emp = [SELECT Id FROM Employer__c LIMIT 1];
        List<Candidate__c> cands = [SELECT Id FROM Candidate__c];

        List<Placement__c> placements = new List<Placement__c>();
        for (Candidate__c c : cands) {
            placements.add(new Placement__c(
                Candidate__c = c.Id,
                Employer__c = emp.Id,
                
                Invoice_Status__c = 'Pending'
            ));
        }

        Test.startTest();
        insert placements;
        Test.stopTest();

        List<Invoice__c> invoices = [SELECT Id FROM Invoice__c];
        System.assertEquals(0, invoices.size(), 'No invoices should be created without Package');
    }
    
    @isTest
    static void testDashboardServiceMetrics() {
        
        Employer__c emp = [SELECT Id FROM Employer__c LIMIT 1];
        Job__c job = [SELECT Id FROM Job__c LIMIT 1];
        
        Test.startTest();
        Map<String, Decimal> metrics = DashboardService.getDashboardMetrics();
        List<Job__c> jobs = DashboardService.getJobsWithCandidates();
        Map<String, Decimal> revMetrics = DashboardService.getRevenueMetrics();
        Test.stopTest();
        
        System.assertNotEquals(null, metrics, 'Metrics map should not be null');
        System.assertEquals(1, metrics.get('totalEmployers'), 'Should be 1 employer');
        System.assertNotEquals(null, jobs, 'Jobs list should not be null');
    }
}
