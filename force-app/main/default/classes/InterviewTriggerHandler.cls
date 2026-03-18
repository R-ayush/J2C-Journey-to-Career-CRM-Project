public with sharing class InterviewTriggerHandler implements ITriggerHandler {
    
    public static Boolean disabled = false;
    
    public Boolean isDisabled() {
        return disabled;
    }

    public void beforeInsert(List<SObject> newItems) {}
    public void beforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {}
    public void beforeDelete(Map<Id, SObject> oldItems) {}
    
    public void afterInsert(Map<Id, SObject> newItems) {
        handleInterviewSync((Map<Id, Interview__c>)newItems);
        sendInterviewScheduledEmails(((Map<Id, Interview__c>)newItems).values());
    }
    
    public void afterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        handleInterviewSync((Map<Id, Interview__c>)newItems);
    }
    
    public void afterDelete(Map<Id, SObject> oldItems) {}
    public void afterUndelete(Map<Id, SObject> newItems) {}

    private void handleInterviewSync(Map<Id, Interview__c> interviews) {
        Set<Id> candidateIds = new Set<Id>();
        
        for (Interview__c interview : interviews.values()) {
            if (interview.Candidate__c != null) {
                candidateIds.add(interview.Candidate__c);
            }
        }
        
        if (!candidateIds.isEmpty()) {
            List<Candidate__c> candidatesToUpdate = new List<Candidate__c>();
            
            for (Candidate__c candidate : [
                SELECT Id, Status__c 
                FROM Candidate__c 
                WHERE Id IN :candidateIds 
                AND Status__c IN ('Applied', 'Screening')
            ]) {
                candidate.Status__c = 'Interviewing';
                candidatesToUpdate.add(candidate);
            }
            
            if (!candidatesToUpdate.isEmpty()) {
                update candidatesToUpdate;
            }
        }
    }

    private void sendInterviewScheduledEmails(List<Interview__c> newInterviews) {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        Set<Id> candidateIds = new Set<Id>();
        
        for (Interview__c interview : newInterviews) {
            if (interview.Candidate__c != null) {
                candidateIds.add(interview.Candidate__c);
            }
        }
        
        if (candidateIds.isEmpty()) {
            return;
        }
        
        Map<Id, Candidate__c> candMap = new Map<Id, Candidate__c>([
            SELECT Id, Name, Email__c, Job__r.Name, Job__r.Employer__r.Name
            FROM Candidate__c 
            WHERE Id IN :candidateIds
        ]);

        for (Interview__c interview : newInterviews) {
            Candidate__c cand = candMap.get(interview.Candidate__c);
            
            if (cand == null || String.isBlank(cand.Email__c)) {
                continue;
            }
            
            String jobName = cand.Job__r != null ? cand.Job__r.Name : 'the open position';
            String employerName = cand.Job__r != null && cand.Job__r.Employer__r != null ? cand.Job__r.Employer__r.Name : 'our network';
            
            String interviewTimeStr = 'to be determined';
            if (interview.Interview_Date__c != null) {
                
                Datetime dt = Datetime.newInstance(interview.Interview_Date__c.year(), interview.Interview_Date__c.month(), interview.Interview_Date__c.day());
                interviewTimeStr = dt.format('MMMM d, yyyy');
            }

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { cand.Email__c });
            mail.setSubject('Interview Scheduled: ' + jobName + ' at ' + employerName);
            
            String htmlBody = '<h3>Hello ' + cand.Name + ',</h3>'
                + '<p>Great news! An interview has been scheduled for your application to the <b>' + jobName + '</b> position at <b>' + employerName + '</b>.</p>'
                + '<p><b>Scheduled Time:</b> ' + interviewTimeStr + '</p>'
                + '<p>Please ensure you are prepared and available at the scheduled time. Your recruiter will contact you with specific meeting links or location details.</p>'
                + '<br/>'
                + '<p>Best of luck!</p>'
                + '<p><b>The J2C Recruitment Team</b></p>';
                
            mail.setHtmlBody(htmlBody);
            mail.setPlainTextBody(htmlBody.stripHtmlTags());
            
            emailsToSend.add(mail);
        }
        
        if (!emailsToSend.isEmpty()) {
            try {
                Messaging.sendEmail(emailsToSend, false);
            } catch (Exception e) {
                System.debug('Error sending interview emails: ' + e.getMessage());
            }
        }
    }
}
