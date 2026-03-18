public without sharing class PublicApplicationService {
    
    @AuraEnabled(cacheable=true)
    public static List<Job__c> getActiveJobs() {
        try {
            return [
                SELECT Id, Name, Employer__r.Name, Salary_Range__c, Skills_Required__c, Open_Positions__c
                FROM Job__c
                WHERE Status__c = 'Open'
                ORDER BY Name ASC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching Jobs: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Id submitApplication(
        String fullName, 
        String email, 
        String phone, 
        String skills, 
        Decimal experience,
        String resumeUrl,
        Id jobId
    ) {
        try {
            Candidate__c newCand = new Candidate__c(
                Name = fullName,
                Email__c = email,
                Phone__c = phone,
                Skills__c = skills,
                Experience__c = experience,
                Resume_URL__c = resumeUrl,
                Job__c = jobId,
                Status__c = 'Screening' 
            );
            
            insert newCand;
            return newCand.Id;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error submitting application: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getPublicStats() {
        try {
            Map<String, Integer> stats = new Map<String, Integer>();
            
            Integer activeJobs = [SELECT COUNT() FROM Job__c WHERE Status__c = 'Open' WITH SECURITY_ENFORCED];
            stats.put('activeJobs', activeJobs);
            
            Integer companies = [SELECT COUNT() FROM Employer__c WHERE Status__c = 'Active' WITH SECURITY_ENFORCED];
            stats.put('hiringCompanies', companies);
            
            return stats;
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching stats: ' + e.getMessage());
        }
    }
}
