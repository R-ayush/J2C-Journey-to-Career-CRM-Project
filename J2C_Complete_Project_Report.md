# Complete Project Report: Journey To Career (J2C) CRM

**Date**: February 2026
**Platform**: Salesforce CRM
**Architecture**: Custom App, Automated Triggers, Custom Lightning Web Components (LWC), Digital Experience Site

---

## 1. Executive Summary
The **Journey To Career (J2C)** CRM is a fully custom-built Salesforce application designed to serve as an end-to-end recruitment and candidate management platform. It streamlines the entire hiring lifecycle, from collecting public candidate applications and scheduling interviews to tracking successful placements and generating employer invoices. 

This project was built using standard Salesforce Best Practices, ensuring high scalability, data security, and an ultra-modern user interface utilizing Glassmorphism and the Lightning Design System (SLDS).

---

## 2. Core Architecture & Data Model

The backbone of J2C is a customized relational data schema connecting Candidates to Jobs and Employers.

### Custom Objects Created:
1. **Employer__c**: Represents the companies hiring talent. (Fields: Revenue Potential, Industry, Status).
2. **Job__c**: Represent the open positions. Lookups to Employer. (Fields: Salary Range, Skills Required, Status).
3. **Candidate__c**: The applicant. Lookups to Job. (Fields: Resume URL, Experience, Status).
4. **Interview__c**: Tracks interview rounds. Lookups to Candidate. (Fields: Interview Date, Feedback, Status).
5. **Placement__c**: The successful hire record. Lookups to Candidate, Job, and Employer. (Fields: Joining Date, Package, Invoice Status).
6. **Invoice__c**: Financial tracking for services rendered. Lookups to Placement and Employer. (Fields: Invoice Amount, Payment Status).

### Why this Model?
We used a relational approach utilizing mostly standard **Lookups** instead of Master-Detail to maintain flexibility (e.g., if a Job is deleted, we don't necessarily want to delete the historical Candidate data). This ensures robust reporting and historical data retention.

---

## 3. Automation & Data Flow

J2C employs a combination of native Salesforce Flow Builder and advanced Apex Triggers to eliminate manual data entry.

### Flow of Data Diagram
```mermaid
graph TD
    A[Public Candidate Applies via Website] -->|Creates| B(Candidate Record in CRM)
    B -->|Triggers| C[Apex: Sends Auto Welcome Email]
    D[Recruiter Creates Interview] -->|Creates| E(Interview Record)
    E -->|Triggers| F[Apex: Auto-Updates Candidate Status to 'Interviewing']
    G[Recruiter Changes Candidate Status to 'Selected'] -->|Triggers| H(Apex: Auto-Creates Placement Record)
    H -->|Triggers| I(Flow: Auto-Generates Employer Invoice)
    J[Dashboard] -->|Reads| H
    J -->|Reads| I
```

### Automation Details:
- **Trigger Framework**: We built an enterprise-grade `TriggerDispatcher` and `ITriggerHandler` architecture. This ensures that as J2C grows, the code remains modular and bulk-safe, avoiding standard Salesforce governor limits.
- **CandidateTrigger**: Senses when a candidate is updated to "Selected" and instantly issues instructions to the `CandidateService` to spin up a Placement.
- **InterviewTrigger**: Senses when an interview is logged and retroactively updates the parent Candidate's status to "Interviewing".
- **Email Dispatching**: Uses native `Messaging.SingleEmailMessage` classes to instantly email applicants upon form submission without relying on complex, slower Flow email alerts.

---

## 4. Security & Access Control

To ensure private data (like Invoices) belongs only to management, while allowing public users to submit resumes safely, a robust security model is enforced.

- **Profiles & Roles**: Built 3 custom profiles (`J2C_Admin_Profile`, `J2C_Sales_Profile`, `J2C_Service_Profile`) mirroring a standard corporate hierarchy.
- **Public Guest Access**: Bypassed standard external website Cross-Origin Resource Sharing (CORS) limits by hosting the frontend directly on Salesforce Digital Experiences, granting the Guest User profile explicit `Create` access to Candidates and `Read` access to active Jobs.
- **"Without Sharing" Apex**: The `PublicApplicationService.cls` is explicitly executed *without sharing* to temporarily elevate privileges just enough so unauthenticated users can submit their applications without encountering permission errors.

---

## 5. User Interface (UI) & Custom Components

We heavily leaned into Lightning Web Components (LWC) to bypass the limitations of standard Salesforce layouts.

### Internal CRM Components:
1. **j2cDashboard**: A unified metrics ribbon displaying total revenue, placements, active jobs, and candidates in a single eyeline.
2. **jobCandidateBoard**: A complex, multi-accordion HTML table that dynamically maps Candidates directly underneath the Jobs they applied for, granting recruiters instant comparative views.
3. **upcomingInterviewsPanel**: A sleek timeframe view deployed on the Home Page showing recruiters their immediate interview schedule.
4. **Two-Column Layouts**: Overrode the default Salesforce XML Metadata to force all Custom Object record pages into a clean, modern `TwoColumnsTopToBottom` aesthetic.

### Public Experience Portal:
We transformed the standard Salesforce Community into a standalone "**J2C Careers**" website. 
- **Glassmorphism Aesthetic**: Implemented CSS styling utilizing translucent white backgrounds (`rgba`) with heavy background blurring (`backdrop-filter`) over soft colored gradients.
- **publicJobBoard LWC**: Displays active jobs as hovering cards.
- **publicCandidateForm LWC**: The structured, stylized application intake form.
- **publicHeader / publicFooter LWCs**: Custom framing components featuring SVG geometric logos and minimalist navigation links mapping to the premium branding.

---

## 6. Advanced Analytics

We abandoned simple List Views in favor of comprehensive visual tracking.

- **Reports**: Configured custom Summary reports (e.g., `Monthly_Placement_Report`). We utilized `CUST_CREATED_DATE` filtering over static dates to accurately capture Year-To-Date (YTD) automated placements.
- **Executive Sales Dashboard**: 
  - *Funnel Chart*: Visual pipeline of Candidate conversion rates (Applied -> Screening -> Interviewing -> Selected).
  - *Donut Chart*: Financial revenue distribution mapped clearly by Employer origin.
  - *Bar Chart*: Placements booked per individual client.

---

## 7. Development & DevOps Pipeline

- **Source Driven**: The entire architecture (Objects, XML Page Layouts, Apex Classes, LWCs, Reports) lives identically matched in local SFDX source code.
- **Local Sandbox**: An anonymous Apex script (`PopulateRealData.apex`) was utilized to cleanly wipe dummy data and seed the environment with realistic Indian names, local employers, and accurate INR salary bands.
- **Deployment**: All elements were validated and deployed sequentially using `sf project deploy start` ensuring clean metadata synchronization between the local IDE and the cloud environment.

---
### Conclusion
The Journey To Career (J2C) CRM represents a complete, scalable, and highly aesthetic modern Salesforce implementation. By utilizing custom object architecture bound together by strict Apex/Flow automation and visualized through premium LWC design, it creates a seamless experience for both the external applicant and the internal recruiter.
