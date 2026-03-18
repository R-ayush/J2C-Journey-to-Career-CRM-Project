# J2C CRM Architecture & Design Document

This document provides an in-depth technical overview of the **J2C (Journey To Career)** Salesforce solution. It details the data models, automation logic, UI components, and the programmatic flows that drive the application.

---

## 1. Entity-Relationship Data Model (ERD)

The foundation of the J2C CRM is built upon 6 interconnected Custom Objects. The structure revolves around Employers hiring Candidates for Jobs, which subsequently generate Placements and Invoices.

```mermaid
erDiagram
    Employer__c ||--o{ Job__c : "Hires for"
    Employer__c ||--o{ Placement__c : "Receives"
    Employer__c ||--o{ Invoice__c : "Billed via"
    Job__c ||--o{ Candidate__c : "Applied by"
    Job__c ||--o{ Placement__c : "Fulfilled by"
    Candidate__c ||--o{ Interview__c : "Participates in"
    Candidate__c ||--o| Placement__c : "Results in"
    Placement__c ||--o| Invoice__c : "Generates"

    Employer__c {
        string Name
        picklist Industry__c
        string Contact_Person__c
        currency Revenue_Potential__c
    }
    Job__c {
        string Name
        number Open_Positions__c
        currency Salary_Range__c
        picklist Status__c
    }
    Candidate__c {
        string Name
        string Email__c
        number Experience__c
        picklist Status__c
    }
    Placement__c {
        string Name
        date Joining_Date__c
        currency Package__c
    }
    Invoice__c {
        string Name
        currency Invoice_Amount__c
        picklist Payment_Status__c
    }
```

### Key Relationships:
* **Lookup (Job__c -> Employer__c)**: A standard relationship tracking which employer owns the job opening.
* **Master-Detail (Candidate__c -> Job__c)**: A candidate application is strictly tied to a job. If the Job is deleted, its respective Candidates are also purged.
* **Master-Detail (Interview__c -> Candidate__c)**: Interviews are tightly coupled to the applicant.
* **Lookup (Placement__c -> Candidate/Job/Employer)**: The Placement junctions these entities to record a successful hire.
* **Master-Detail (Invoice__c -> Placement__c)**: An invoice cannot exist without a finalized Placement. **Employer** is looked up to know who to bill.

---

## 2. Business Automation & Processes

The system uses a combination of **Salesforce Flows** and **Apex Triggers** to handle complex procedural logic seamlessly when user data changes.

### Core Automation Flow: The "Selected" Lifecycle

When a recruiter reviews a `Candidate__c` and changes their `Status__c` to **"Selected"**, the following highly automated sequence triggers backend operations instantly:

```mermaid
sequenceDiagram
    actor Recruiter
    participant Candidate__c
    participant CandidateTrigger (Apex)
    participant Placement__c
    participant PlacementTrigger (Apex)
    participant Invoice__c
    
    Recruiter->>Candidate__c: Updates Status to "Selected"
    Candidate__c->>CandidateTrigger: fires after update
    activate CandidateTrigger
    CandidateTrigger->>Placement__c: Auto-creates Placement Record
    Note right of CandidateTrigger: Maps Candidate's details & Expected Salary
    deactivate CandidateTrigger
    
    Placement__c->>PlacementTrigger: fires after insert
    activate PlacementTrigger
    PlacementTrigger->>Invoice__c: Auto-generates Invoice
    Note right of PlacementTrigger: Calculates 10% of Salary Package as Fee
    deactivate PlacementTrigger
    
    Invoice__c-->>Recruiter: Displays "Pending" Bill to Employer
```

### Technical Workflow Descriptions
1. **CandidateTriggerHandler.cls**: Processes `after update` events. If a candidate's status changes to *Selected*, it queries the corresponding `Job__c` and `Employer__c`, calculating the finalized salary, and inserts a `Placement__c`.
2. **PlacementTriggerHandler.cls**: Processes `after insert` events. For every new placement, it utilizes the `InvoiceService.cls` to generate an `Invoice__c` with a standard 10% hiring fee algorithm applied against the Placement's `Package__c`.
3. **Flows**: Standard Record-Triggered Flows manage minor state transitions (e.g. `Auto_Close_Job` automatically closing a Job if the Placement fills the last open position).

---

## 3. Lightning Web Components (LWC) Architecture

The application surfaces its intelligent data through 3 custom LWCs integrated into the `J2C_CRM` App Home Page.

```mermaid
graph TD
    A[J2C CRM App Page] --> B(j2cDashboard)
    A --> C(jobCandidateBoard)
    A --> D(revenueSummaryPanel)
    
    B -.-> |Calls @AuraEnabled| E[DashboardService.cls]
    C -.-> |Calls @AuraEnabled| F[PlacementService.cls / JobService]
    D -.-> |Calls @AuraEnabled| E
    
    E -.-> |Queries| G[(SOQL: AggregateResult)]
    F -.-> |Queries| H[(SOQL: Parent-Child Jobs & Candidates)]
```

### Component Breakdown
* **`j2cDashboard`**: 
  - **Function**: The executive summary. Displays aggregate counters (Total Employers, Open Jobs, Placements).
  - **Design**: Built with modern SLDS cards and minimalist multi-colored metric boxes (Theme Blue, Purple, Orange, Green).
* **`jobCandidateBoard`**: 
  - **Function**: The Recruiter Hub. Displays a dynamic accordion of all `Open` Jobs. Expands to reveal a custom SLDS Data Table of all `Candidate__c` applications for that job.
  - **Design**: Incorporates SLDS pill badges for Candidate statuses, stripped table rows, and interactive expand/collapse mechanics.
* **`revenueSummaryPanel`**: 
  - **Function**: Financial Snapshot. Pulls the sum of all `Invoice__c` records where the `Payment_Status__c` is "Paid".
  - **Design**: Designed as a large, premium slate-blue gradient card with giant typography to emphasize business value realization.

### Apex Controllers
These components strictly enforce security logic:
* They utilize `WITH SECURITY_ENFORCED` on SOQL queries to ensure the running user has explicit FLS (Field-Level Security).
* Aggregation queries specifically map results back to `@AuraEnabled` wrapper objects so the Javascript client cleanly parses standard decimals and integers.

---

## 4. Security Framework

Access to the J2C objects is completely locked down by default to comply with Salesforce best practices. 

* **OWD (Organization-Wide Defaults)**: Set to `Read/Write` for public recruiting collaboration.
* **Profiles**: The standard `System Administrator` has native access.
* **Permission Set (`J2C_Admin_PermSet`)**: Required for any Recruiter/Manager to view or edit the application. Grants full Object CRUD and explicit Field-Level permissions to every custom field. This must be assigned via CLI or Setup. 
