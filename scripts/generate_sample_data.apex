// 1. Create an Employer
Employer__c emp = new Employer__c(
    Name = 'Acme Corp',
    Industry__c = 'Technology',
    Contact_Person__c = 'John Doe',
    Email__c = 'john@acme.com',
    Status__c = 'Active',
    Revenue_Potential__c = 500000
);
insert emp;

// 2. Create a Job
Job__c job = new Job__c(
    Name = 'Senior Salesforce Developer',
    Employer__c = emp.Id,
    Skills_Required__c = 'Apex, LWC, Integration',
    Experience_Required__c = 5,
    Salary_Range__c = 150000,
    Open_Positions__c = 2,
    Status__c = 'Open'
);
insert job;

// 3. Create a Candidate
Candidate__c cand = new Candidate__c(
    Name = 'Alice Smith',
    Job__c = job.Id,
    Email__c = 'alice.smith@example.com',
    Phone__c = '555-1234',
    Skills__c = 'Apex, LWC',
    Experience__c = 6,
    Status__c = 'Screening'
);
insert cand;

// 4. Create an Interview
Interview__c interview = new Interview__c(
    Candidate__c = cand.Id,
    Interview_Date__c = Date.today().addDays(2),
    Interview_Type__c = 'Technical',
    Status__c = 'Scheduled'
);
insert interview;

// 5. Update Candidate to 'Selected' to fire the automation
// This will trigger the Auto Create Placement flow/trigger 
// Which in turn triggers the Auto Generate Invoice flow/trigger
cand.Status__c = 'Selected';
update cand;

// 6. Mark the generated Invoice as 'Paid' to show Revenue on the board
// Need to query it first since it was auto-generated
Invoice__c generatedInvoice = [SELECT Id, Payment_Status__c FROM Invoice__c WHERE Employer__c = :emp.Id LIMIT 1];
generatedInvoice.Payment_Status__c = 'Paid';
update generatedInvoice;
