// 1. Generate 10 Employers
List<Employer__c> employers = new List<Employer__c>();
List<String> industries = new List<String>{'IT', 'Finance', 'Healthcare', 'Manufacturing', 'Other'};
for(Integer i=1; i<=10; i++) {
    employers.add(new Employer__c(
        Name = 'Enterprise ' + i,
        Industry__c = industries[Math.mod(i, 5)],
        Contact_Person__c = 'Manager ' + i,
        Email__c = 'manager' + i + '@enterprise' + i + '.com',
        Status__c = 'Active',
        Revenue_Potential__c = 150000 * i
    ));
}
insert employers;

// 2. Generate 15 Jobs
List<Job__c> jobs = new List<Job__c>();
List<String> statuses = new List<String>{'Open', 'Closed', 'On Hold', 'Open', 'Open'};
for(Integer i=1; i<=15; i++) {
    jobs.add(new Job__c(
        Name = 'Job Position ' + i,
        Employer__c = employers[Math.mod(i, 10)].Id,
        Skills_Required__c = 'Salesforce, Apex, LWC, Integration',
        Experience_Required__c = Math.mod(i, 5) + 1,
        Salary_Range__c = 60000 + (i * 10000),
        Open_Positions__c = Math.mod(i, 3) + 1,
        Status__c = statuses[Math.mod(i, 5)]
    ));
}
insert jobs;

// 3. Generate 25 Candidates
List<Candidate__c> candidates = new List<Candidate__c>();
// We initially insert them as 'Screening' so we can update them and trigger the flow for 'Selected'
for(Integer i=1; i<=25; i++) {
    candidates.add(new Candidate__c(
        Name = 'Applicant ' + i,
        Job__c = jobs[Math.mod(i, 15)].Id,
        Email__c = 'applicant' + i + '@demo.com',
        Phone__c = '555-010' + i,
        Skills__c = 'Development, Admin, Architecture',
        Experience__c = Math.mod(i, 7) + 1,
        Status__c = 'Screening'
    ));
}
insert candidates;

// 4. Create Interviews for everyone
List<Interview__c> interviews = new List<Interview__c>();
List<String> intTypes = new List<String>{'HR', 'Technical', 'Final'};
List<String> intStatuses = new List<String>{'Scheduled', 'Completed', 'Cleared', 'Failed'};
for(Integer i=0; i<candidates.size(); i++) {
    Candidate__c c = candidates[i];
    interviews.add(new Interview__c(
        Candidate__c = c.Id,
        Interview_Date__c = Date.today().addDays(Math.mod(i, 10)),
        Interview_Type__c = intTypes[Math.mod(i, 3)],
        Status__c = intStatuses[Math.mod(i, 4)]
    ));
}
insert interviews;

// 5. Update Candidate Statuses to trigger workflows
List<Candidate__c> candidatesToUpdate = new List<Candidate__c>();
List<String> candStatuses = new List<String>{'Screening', 'Interview', 'Selected', 'Rejected', 'Interview'};
for(Integer i=0; i<candidates.size(); i++) {
    candidatesToUpdate.add(new Candidate__c(
        Id = candidates[i].Id,
        Status__c = candStatuses[Math.mod(i, 5)] // 1 in 5 will be 'Selected'
    ));
}
update candidatesToUpdate;

// 6. Mark Invoices as 'Paid' so revenue displays on the Dashboard
// The selected candidates just generated invoices via Flows & Triggers
List<Invoice__c> invoices = [SELECT Id, Payment_Status__c FROM Invoice__c WHERE Payment_Status__c = 'Pending'];
for(Invoice__c inv : invoices) {
    inv.Payment_Status__c = 'Paid';
}
update invoices;
