@isTest
public class CandidateTriggerTest {
    
    @testSetup
    static void setupData() {
        Employer__c emp = TestDataFactory.createEmployers(1, true)[0];
        Job__c job = TestDataFactory.createJobs(emp.Id, 1, true)[0];
        TestDataFactory.createCandidates(job.Id, 200, true);
    }

    @isTest
    static void testCandidateStatusSelectedPositive() {
        List<Candidate__c> candidates = [SELECT Id, Status__c FROM Candidate__c];
        for (Candidate__c c : candidates) {
            c.Status__c = 'Selected';
        }

        Test.startTest();
        update candidates;
        Test.stopTest();

        List<Placement__c> placements = [SELECT Id, Candidate__c, Employer__c, Package__c FROM Placement__c];
        System.assertEquals(200, placements.size(), '200 Placements should be created');
        System.assertEquals(100000, placements[0].Package__c, 'Package should carry over from Job');
    }

    @isTest
    static void testCandidateStatusRejectedNegative() {
        List<Candidate__c> candidates = [SELECT Id, Status__c FROM Candidate__c];
        for (Candidate__c c : candidates) {
            c.Status__c = 'Rejected';
        }

        Test.startTest();
        update candidates;
        Test.stopTest();

        List<Placement__c> placements = [SELECT Id FROM Placement__c];
        System.assertEquals(0, placements.size(), 'No Placements should be created for Rejected status');
    }
}
