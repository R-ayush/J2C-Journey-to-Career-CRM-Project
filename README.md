# J2C (Journey To Career) CRM

The **J2C CRM** is a fully customized end-to-end Salesforce recruitment and placement tracking application. It is designed to help recruitment agencies or internal HR teams seamlessly manage the lifecycle of employers, job postings, candidate applications, interview tracking, and automated revenue generation.

---

## 🏗️ Architecture & Data Model

The application revolves around 6 core Custom Objects:

1. **Employer (`Employer__c`)**: Represents the companies hiring candidates. Contains details like Industry, Status, and Revenue Potential.
2. **Job (`Job__c`)**: Represents specific job openings at an Employer. Tracks Required Skills, Salary Range, Open Positions, and Job Status (Open, Closed, On Hold).
3. **Candidate (`Candidate__c`)**: Represents external applicants applying for Jobs. Tracks their Experience, Skills, contact info, and current Status in the hiring pipeline.
4. **Interview (`Interview__c`)**: A tracking record for scheduled interviews between a Candidate and an Employer.
5. **Placement (`Placement__c`)**: Generated automatically when a Candidate is selected. Links the Candidate to the actual Job and tracks their joining date and finalized salary package.
6. **Invoice (`Invoice__c`)**: Generated automatically from a Placement. Tracks the billable amount charged to the Employer.

---

## ⚡ Automation & Business Logic

The J2C CRM relies on lightning-fast custom Apex Triggers and Services to eliminate manual data entry:

- **Auto Create Placement (`CandidateTrigger`)**: When a Recruiter updates a Candidate's status to **"Selected"**, the trigger automatically queries the job details and generates a `Placement__c` record.
- **Auto Generate Invoice (`PlacementTrigger`)**: The moment a Placement is inserted, the system calculates a standard 10% fee against the candidate's salary package and generates a "Pending" `Invoice__c` against the Employer.
- **Auto Sync Status (`InterviewTrigger`)**: Creating a new interview automatically shifts the related candidate's Status to "Interviewing".
- **Automated Messaging (`CandidateService` / `InterviewTrigger`)**: Leveraging native `Messaging.SingleEmailMessage` payloads to dispatch Welcome Emails when Candidates apply, Interview Invitations when scheduled, and Congratulatory Emails upon selection.

*(Note: Legacy Record-Triggered Flows from early phases have been deactivated in favor of bulkified Apex handlers).*

---

## 💻 Custom Lightning Web Components (LWCs)

The application utilizes a massive suite of completely custom, "glassmorphism" themed Lightning Web Components tailored for both internal Recruiters and external public Guest Users:

### 🏠 Internal CRM Components
- **Candidate Pipeline Kanban (`candidatePipelineKanban`)**: A real-time, interactive drag-and-drop board allowing recruiters to drag candidate cards across 5 columns (Applied, Screening, Interviewing, Selected, Rejected) to seamlessly update their `Status__c` without editing page records.
- **Executive Dashboard (`j2cDashboard`)**: A high-level metric board utilizing standard SLDS grids to display real-time aggregated metrics via the `DashboardService`.
- **Job & Candidate Board (`jobCandidateBoard`)**: An interactive accordion component displaying all Active Jobs, expandable to reveal a sleek data table of all applicants for that specific role.
- **Upcoming Interviews (`upcomingInterviewsPanel`)**: A modern feed panel showcasing a chronological timeline of pending interviews.
- **Revenue Summary (`revenueSummaryPanel`)**: A modern gradient metric card showcasing total processed revenue.

### 🌐 Public Experience Components (Digital Experience Site)
- **Public Application Form (`publicCandidateForm`)**: A secure web-to-candidate form allowing external users to select open jobs and submit applications (with Resume URLs) directly into the database without encountering CORS restrictions.
- **Public Job Board (`publicJobBoard`)**: An aesthetic, responsive grid of "Job Cards" showcasing active salaries, skills, and employers to the public web.
- **Stats Dashboard (`publicStatsBoard`)**: A public-facing banner showcasing impressive CRM metrics (Total Openings, Total Employers) to attract applicants.
- **Header & Footer (`publicHeader` / `publicFooter`)**: Custom navigation wrappers for the public portal.

---

## 📊 Advanced Analytics

A custom **Sales Performance Dashboard** (`Sales_Performance_Dashboard.dashboard-meta.xml`) is included, showcasing a comprehensive 12-column grid of metrics:
- **Funnel Chart**: Candidate Pipeline Conversion (Screening -> Interview -> Selected)
- **Donut Chart**: Revenue distribution by Employer
- **Bar Chart**: Placements booked per Employer

---

## 🚀 Setup & Execution Guide

### 1. Deploy Metadata
Use the Salesforce CLI (`sf`) to deploy the source code to your Org.
```bash
sf project deploy start
```

### 2. Assign User Permissions
Assign the Permission Set to your Admin user to grant full CRUD access to the Custom Objects.
```bash
sf org assign permset -n J2C_Admin_PermSet
```

### 3. Generate Realistic Sandbox Data
Instead of creating dummy data manually, run the sophisticated seeder script. This script wipes all existing records and injects 3 realistic Employers, 6+ Jobs with localized Salary formatting, 15+ Candidates, and scatters Interviews across past/future dates to perfectly simulate an active CRM pipeline.
```bash
sf apex run -f scripts\PopulateRealData.apex
```

### 4. Activate Custom Home Page
We have engineered a custom `J2C_Home_Page.flexipage-meta.xml` that houses the Dashboard and Upcoming Interviews timeline.
1. In Salesforce, open the **J2C CRM** app and click the **Home** tab.
2. Click the Gear Icon ⚙️ in the top right -> **Edit Page**.
3. In the top right corner, click **Activation...**
4. Click the **App Default** tab.
5. Click **Assign to Apps**, check the box next to **J2C CRM**, and click **Next** -> **Save**.

### 5. Configure Two-Column Layouts
All page layouts are optimized for `TwoColumnsTopToBottom`. Verify these in the Lightning App Builder.

### 5. Experience the App
1. Log into your Salesforce Org.
2. Search for and open **J2C CRM**.
3. Open the **Dashboard**, **Candidate Pipeline**, and **Home** tabs to see the LWCs fed by the automated data generator!
