System.debug('Starting Database Wipe...');

delete [SELECT Id FROM Invoice__c];
delete [SELECT Id FROM Placement__c];
delete [SELECT Id FROM Interview__c];
delete [SELECT Id FROM Candidate__c];
delete [SELECT Id FROM Job__c];
delete [SELECT Id FROM Employer__c];

System.debug('Database Wiped. Generating Realistic Indian Data...');

List<Employer__c> employers = new List<Employer__c>{
    new Employer__c(Name = 'Tata Consultancy Services', Industry__c = 'IT/Software', Contact_Person__c = 'Rajesh Kumar', Email__c = 'rkumar@tcs.demo.in', Phone__c = '9876543210'),
    new Employer__c(Name = 'Infosys', Industry__c = 'IT/Software', Contact_Person__c = 'Priya Sharma', Email__c = 'psharma@infosys.demo.in', Phone__c = '9876543211'),
    new Employer__c(Name = 'Reliance Industries', Industry__c = 'Conglomerate', Contact_Person__c = 'Amit Singh', Email__c = 'asingh@ril.demo.in', Phone__c = '9876543212'),
    new Employer__c(Name = 'Wipro', Industry__c = 'IT/Software', Contact_Person__c = 'Neha Gupta', Email__c = 'ngupta@wipro.demo.in', Phone__c = '9876543213')
};
insert employers;

List<Job__c> jobs = new List<Job__c>{
    new Job__c(Name = 'Senior Salesforce Developer', Employer__c = employers[0].Id, Status__c = 'Open', Open_Positions__c = 5, Skills_Required__c = 'LWC, Apex, Integration', Experience_Required__c = 4, Salary_Range__c = '₹12L - ₹18L'),
    new Job__c(Name = 'Cloud Architect', Employer__c = employers[1].Id, Status__c = 'Open', Open_Positions__c = 2, Skills_Required__c = 'AWS, Azure, System Design', Experience_Required__c = 8, Salary_Range__c = '₹25L - ₹35L'),
    new Job__c(Name = 'Financial Analyst', Employer__c = employers[2].Id, Status__c = 'Open', Open_Positions__c = 3, Skills_Required__c = 'Excel, Financial Modeling, SQL', Experience_Required__c = 3, Salary_Range__c = '₹8L - ₹12L'),
    new Job__c(Name = 'Data Scientist', Employer__c = employers[3].Id, Status__c = 'Open', Open_Positions__c = 4, Skills_Required__c = 'Python, Machine Learning, R', Experience_Required__c = 5, Salary_Range__c = '₹15L - ₹22L'),
    new Job__c(Name = 'Operations Manager', Employer__c = employers[2].Id, Status__c = 'Open', Open_Positions__c = 1, Skills_Required__c = 'Supply Chain, Logistics', Experience_Required__c = 7, Salary_Range__c = '₹18L - ₹24L')
};
insert jobs;

List<Candidate__c> candidates = new List<Candidate__c>{
    new Candidate__c(Name = 'Rahul Verma', Job__c = jobs[0].Id, Email__c = 'rahul.v@demo.in', Phone__c = '9998887701', Experience__c = 5, Skills__c = 'Apex, LWC', Status__c = 'Applied'),
    new Candidate__c(Name = 'Sneha Patel', Job__c = jobs[1].Id, Email__c = 'sneha.p@demo.in', Phone__c = '9998887702', Experience__c = 9, Skills__c = 'AWS, Architecture', Status__c = 'Interview'),
    new Candidate__c(Name = 'Aditya Desai', Job__c = jobs[2].Id, Email__c = 'adesai@demo.in', Phone__c = '9998887703', Experience__c = 4, Skills__c = 'Excel, SQL', Status__c = 'Selected'),
    new Candidate__c(Name = 'Kavita Reddy', Job__c = jobs[3].Id, Email__c = 'kreddy@demo.in', Phone__c = '9998887704', Experience__c = 6, Skills__c = 'Python, NLP', Status__c = 'Screening'),
    new Candidate__c(Name = 'Vikram Singh', Job__c = jobs[0].Id, Email__c = 'vikram.s@demo.in', Phone__c = '9998887705', Experience__c = 3, Skills__c = 'Java, JS', Status__c = 'Rejected'),
    new Candidate__c(Name = 'Pooja Iyer', Job__c = jobs[4].Id, Email__c = 'piyer@demo.in', Phone__c = '9998887706', Experience__c = 8, Skills__c = 'Logistics, Planning', Status__c = 'Interview'),
    new Candidate__c(Name = 'Siddharth Joshi', Job__c = jobs[1].Id, Email__c = 'sjoshi@demo.in', Phone__c = '9998887707', Experience__c = 10, Skills__c = 'Azure, Cloud', Status__c = 'Selected'),
    new Candidate__c(Name = 'Divya Nair', Job__c = jobs[2].Id, Email__c = 'dnair@demo.in', Phone__c = '9998887708', Experience__c = 2, Skills__c = 'Finance, Excel', Status__c = 'Screening'),
    new Candidate__c(Name = 'Rohan Mehta', Job__c = jobs[3].Id, Email__c = 'rmehta@demo.in', Phone__c = '9998887709', Experience__c = 5, Skills__c = 'R, Machine Learning', Status__c = 'Interview'),
    new Candidate__c(Name = 'Anjali Kapoor', Job__c = jobs[4].Id, Email__c = 'akapoor@demo.in', Phone__c = '9998887710', Experience__c = 6, Skills__c = 'Operations, SAP', Status__c = 'Applied')
};
insert candidates;

List<Interview__c> interviews = new List<Interview__c>{
    new Interview__c(Candidate__c = candidates[4].Id, Interview_Date__c = System.today().addDays(-2), Interview_Type__c = 'Phone', Status__c = 'Failed', Feedback__c = 'Needs more Java experience'),
    new Interview__c(Candidate__c = candidates[2].Id, Interview_Date__c = System.today().addDays(-5), Interview_Type__c = 'In-Person', Status__c = 'Passed', Feedback__c = 'Excellent financial modeling'),
    new Interview__c(Candidate__c = candidates[1].Id, Interview_Date__c = System.today(), Interview_Type__c = 'Video Call', Status__c = 'Scheduled'),
    new Interview__c(Candidate__c = candidates[8].Id, Interview_Date__c = System.today(), Interview_Type__c = 'In-Person', Status__c = 'Scheduled'),
    new Interview__c(Candidate__c = candidates[5].Id, Interview_Date__c = System.today().addDays(1), Interview_Type__c = 'Video Call', Status__c = 'Scheduled'),
    new Interview__c(Candidate__c = candidates[7].Id, Interview_Date__c = System.today().addDays(3), Interview_Type__c = 'Phone', Status__c = 'Scheduled')
};
insert interviews;

// Manually insert Placements and Invoices to ensure Dashboards populate perfectly
List<Placement__c> placements = new List<Placement__c>{
    new Placement__c(Candidate__c = candidates[2].Id, Employer__c = jobs[2].Employer__c, Job__c = jobs[2].Id, Joining_Date__c = System.today().addDays(10)),
    new Placement__c(Candidate__c = candidates[6].Id, Employer__c = jobs[1].Employer__c, Job__c = jobs[1].Id, Joining_Date__c = System.today().addDays(15))
};
insert placements;

List<Invoice__c> invoices = new List<Invoice__c>{
    new Invoice__c(Placement__c = placements[0].Id, Employer__c = jobs[2].Employer__c, Invoice_Amount__c = 12000, Invoice_Date__c = System.today(), Payment_Status__c = 'Paid'),
    new Invoice__c(Placement__c = placements[1].Id, Employer__c = jobs[1].Employer__c, Invoice_Amount__c = 25000, Invoice_Date__c = System.today(), Payment_Status__c = 'Paid')
};
insert invoices;

System.debug('Realistic Indian Sandbox Data Generated Successfully!');
