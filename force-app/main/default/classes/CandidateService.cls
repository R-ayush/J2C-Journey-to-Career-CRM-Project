public with sharing class CandidateService {
    
    public static Boolean isPlacementCreated = false;

    public static void handleAfterInsert(Map<Id, Candidate__c> newCandidates) {
        sendWelcomeEmails(newCandidates.values());
    }

    public static void handleAfterUpdate(Map<Id, Candidate__c> newCandidates, Map<Id, Candidate__c> oldCandidates) {
        if (isPlacementCreated) {
            return;
        }
        
        List<Candidate__c> selectedCandidates = new List<Candidate__c>();
        Set<Id> jobIds = new Set<Id>();
        
        for (Candidate__c candidate : newCandidates.values()) {
            Candidate__c oldCandidate = oldCandidates.get(candidate.Id);
            if (candidate.Status__c == 'Selected' && oldCandidate.Status__c != 'Selected') {
                selectedCandidates.add(candidate);
                if (candidate.Job__c != null) {
                    jobIds.add(candidate.Job__c);
                }
            }
        }
        
        if (!selectedCandidates.isEmpty()) {
            createPlacements(selectedCandidates, jobIds);
            sendSelectionEmails(selectedCandidates, jobIds);
        }
    }

    private static void createPlacements(List<Candidate__c> selectedCandidates, Set<Id> jobIds) {
        isPlacementCreated = true;
        
        Map<Id, Job__c> jobMap = new Map<Id, Job__c>();
        if (!jobIds.isEmpty()) {
            
            for (Job__c job : [SELECT Id, Employer__c, Salary_Range__c FROM Job__c WHERE Id IN :jobIds WITH SECURITY_ENFORCED]) {
                jobMap.put(job.Id, job);
            }
        }
        
        List<Placement__c> placementsToInsert = new List<Placement__c>();
        
        for (Candidate__c candidate : selectedCandidates) {
            Job__c relatedJob = jobMap.get(candidate.Job__c);
            
            Placement__c placement = new Placement__c();
            placement.Candidate__c = candidate.Id;
            placement.Job__c = candidate.Job__c;
            placement.Joining_Date__c = Date.today().addDays(30); 
            placement.Invoice_Status__c = 'Pending';
            
            if (relatedJob != null) {
                placement.Employer__c = relatedJob.Employer__c;
                placement.Package__c = relatedJob.Salary_Range__c != null ? relatedJob.Salary_Range__c : 0;
            }
            
            placementsToInsert.add(placement);
        }
        
        if (!placementsToInsert.isEmpty() && Schema.sObjectType.Placement__c.isCreateable()) {
            insert placementsToInsert;
        }
    }

    private static void sendWelcomeEmails(List<Candidate__c> newCandidates) {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        
        Set<Id> jobIds = new Set<Id>();
        for (Candidate__c cand : newCandidates) {
             if (cand.Job__c != null && String.isNotBlank(cand.Email__c)) {
                 jobIds.add(cand.Job__c);
             }
        }
        
        Map<Id, Job__c> jobMap = new Map<Id, Job__c>();
        if (!jobIds.isEmpty()) {
            for (Job__c job : [SELECT Id, Name, Employer__r.Name FROM Job__c WHERE Id IN :jobIds]) {
                jobMap.put(job.Id, job);
            }
        }

        for (Candidate__c cand : newCandidates) {
            if (String.isBlank(cand.Email__c)) {
                continue; 
            }
            
            String jobName = 'an open position';
            String employerName = 'our network';
            if (cand.Job__c != null && jobMap.containsKey(cand.Job__c)) {
                Job__c relatedJob = jobMap.get(cand.Job__c);
                jobName = relatedJob.Name;
                if (relatedJob.Employer__r != null) {
                    employerName = relatedJob.Employer__r.Name;
                }
            }

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { cand.Email__c });
            mail.setSubject('Application Received: ' + jobName + ' at ' + employerName);
            
            String htmlBody = '<h3>Hello ' + cand.Name + ',</h3>'
                + '<p>Thank you for submitting your application for the <b>' + jobName + '</b> position at <b>' + employerName + '</b>.</p>'
                + '<p>Our recruitment team has received your details and is currently reviewing your profile. '
                + 'If your skills and experience match the requirements, we will reach out to schedule an interview.</p>'
                + '<br/>'
                + '<p>Best Regards,</p>'
                + '<p><b>The J2C Recruitment Team</b></p>';
                
            mail.setHtmlBody(htmlBody);
            
            mail.setPlainTextBody(htmlBody.stripHtmlTags());
            
            emailsToSend.add(mail);
        }
        
        if (!emailsToSend.isEmpty()) {
            try {
                
                Messaging.sendEmail(emailsToSend, false);
            } catch (Exception e) {
                System.debug('Error sending welcome emails: ' + e.getMessage());
            }
        }
    }

    private static void sendSelectionEmails(List<Candidate__c> selectedCandidates, Set<Id> jobIds) {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        
        Map<Id, Job__c> jobMap = new Map<Id, Job__c>();
        if (!jobIds.isEmpty()) {
            for (Job__c job : [SELECT Id, Name, Employer__r.Name FROM Job__c WHERE Id IN :jobIds]) {
                jobMap.put(job.Id, job);
            }
        }

        for (Candidate__c cand : selectedCandidates) {
            if (String.isBlank(cand.Email__c)) {
                continue; 
            }
            
            String jobName = 'the open position';
            String employerName = 'our network';
            if (cand.Job__c != null && jobMap.containsKey(cand.Job__c)) {
                Job__c relatedJob = jobMap.get(cand.Job__c);
                jobName = relatedJob.Name;
                if (relatedJob.Employer__r != null) {
                    employerName = relatedJob.Employer__r.Name;
                }
            }

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { cand.Email__c });
            mail.setSubject('Congratulations! You have been selected for ' + jobName + ' at ' + employerName);
            
            String htmlBody = '<h3>Congratulations ' + cand.Name + '!</h3>'
                + '<p>We are thrilled to inform you that you have been exclusively selected for the <b>' + jobName + '</b> position at <b>' + employerName + '</b>.</p>'
                + '<p>Your skills and experience were exactly what the employer was looking for. A member of our recruitment team will be calling you shortly to discuss your offer letter, joining date, and next steps.</p>'
                + '<br/>'
                + '<p>Welcome to the next step in your career journey!</p>'
                + '<p>Best Regards,</p>'
                + '<p><b>The J2C Recruitment Team</b></p>';
                
            mail.setHtmlBody(htmlBody);
            mail.setPlainTextBody(htmlBody.stripHtmlTags());
            
            emailsToSend.add(mail);
        }
        
        if (!emailsToSend.isEmpty()) {
            try {
                Messaging.sendEmail(emailsToSend, false);
            } catch (Exception e) {
                System.debug('Error sending selection emails: ' + e.getMessage());
            }
        }
    }
}
