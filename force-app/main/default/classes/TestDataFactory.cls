@isTest
public class TestDataFactory {
    public static List<Employer__c> createEmployers(Integer count, Boolean doInsert) {
        List<Employer__c> employers = new List<Employer__c>();
        for (Integer i = 0; i < count; i++) {
            employers.add(new Employer__c(
                Name = 'Test Employer ' + i,
                Industry__c = 'IT',
                Status__c = 'Active',
                Contact_Person__c = 'Contact ' + i,
                Email__c = 'test' + i + '@employer.com',
                Revenue_Potential__c = 1000000
            ));
        }
        if (doInsert) insert employers;
        return employers;
    }

    public static List<Job__c> createJobs(Id employerId, Integer count, Boolean doInsert) {
        List<Job__c> jobs = new List<Job__c>();
        for (Integer i = 0; i < count; i++) {
            jobs.add(new Job__c(
                Name = 'Test Job ' + i,
                Employer__c = employerId,
                Open_Positions__c = 5,
                Salary_Range__c = 100000,
                Status__c = 'Open'
            ));
        }
        if (doInsert) insert jobs;
        return jobs;
    }

    public static List<Candidate__c> createCandidates(Id jobId, Integer count, Boolean doInsert) {
        List<Candidate__c> candidates = new List<Candidate__c>();
        for (Integer i = 0; i < count; i++) {
            candidates.add(new Candidate__c(
                Name = 'Test Candidate ' + i,
                Job__c = jobId,
                Email__c = 'candidate' + i + '@test.com',
                Status__c = 'Screening'
            ));
        }
        if (doInsert) insert candidates;
        return candidates;
    }
}
