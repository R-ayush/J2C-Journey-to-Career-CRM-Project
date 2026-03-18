public with sharing class DashboardService {
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Decimal> getDashboardMetrics() {
        Map<String, Decimal> metrics = new Map<String, Decimal>();
        try {
            metrics.put('totalEmployers', [SELECT count() FROM Employer__c]);
            metrics.put('activeJobs', [SELECT count() FROM Job__c WHERE Status__c = 'Open']);
            metrics.put('candidatesInInterview', [SELECT count() FROM Candidate__c WHERE Status__c = 'Interview']);
            metrics.put('totalPlacements', [SELECT count() FROM Placement__c]);
            
            List<AggregateResult> revAgg = [SELECT SUM(Invoice_Amount__c) totalRev FROM Invoice__c WHERE Payment_Status__c = 'Paid'];
            Decimal totalRevenue = 0;
            if(!revAgg.isEmpty() && revAgg[0].get('totalRev') != null) {
                totalRevenue = (Decimal)revAgg[0].get('totalRev');
            }
            metrics.put('totalRevenue', totalRevenue);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        
        return metrics;
    }

    @AuraEnabled(cacheable=true)
    public static List<Job__c> getJobsWithCandidates() {
        try {
            return [SELECT Id, Name, Skills_Required__c, Experience_Required__c, Salary_Range__c, Open_Positions__c, Status__c,
                    (SELECT Id, Name, Email__c, Status__c, Experience__c FROM Candidates__r)
                    FROM Job__c
                    WHERE Status__c = 'Open'
                    ORDER BY CreatedDate DESC LIMIT 20];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Decimal> getRevenueMetrics() {
        return getDashboardMetrics(); 
    }

    @AuraEnabled(cacheable=true)
    public static List<Interview__c> getUpcomingInterviews() {
        try {
            return [
                SELECT Id, Name, Interview_Date__c, Status__c,
                       Candidate__r.Name, Candidate__r.Job__r.Name, Candidate__r.Job__r.Employer__r.Name
                FROM Interview__c
                WHERE Status__c = 'Scheduled' OR Interview_Date__c >= TODAY
                ORDER BY Interview_Date__c ASC
                LIMIT 15
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching upcoming interviews: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Candidate__c> getCandidatesForKanban() {
        try {
            return [
                SELECT Id, Name, Email__c, Experience__c, Status__c, Job__r.Name
                FROM Candidate__c
                WHERE Status__c IN ('Applied', 'Screening', 'Interviewing', 'Selected', 'Rejected')
                ORDER BY LastModifiedDate DESC LIMIT 50
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching candidate pipeline: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void updateCandidateStatus(Id candidateId, String newStatus) {
        try {
            Candidate__c cand = new Candidate__c(Id = candidateId, Status__c = newStatus);
            update cand;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating status: ' + e.getMessage());
        }
    }
}
