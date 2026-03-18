const fs = require('fs');
const path = require('path');

const basePath = path.join(__dirname, '..', 'force-app', 'main', 'default');

// Helper to create dir if not exists
function ensureDir(dir) {
    if (!fs.existsSync(dir)) {
        fs.mkdirSync(dir, { recursive: true });
    }
}

function writeXml(filePath, content) {
    ensureDir(path.dirname(filePath));
    fs.writeFileSync(filePath, content.trim() + '\n');
}

// ----------------------------------------------------
// PHASE 1: DATA MODEL
// ----------------------------------------------------

// Definitions
const objectsDef = [
    {
        name: 'Employer__c',
        label: 'Employer',
        pluralLabel: 'Employers',
        nameFieldType: 'Text',
        sharingModel: 'ReadWrite',
        fields: [
            { api: 'Industry__c', label: 'Industry', type: 'Picklist', values: ['IT', 'Finance', 'Healthcare', 'Manufacturing', 'Other'] },
            { api: 'Contact_Person__c', label: 'Contact Person', type: 'Text', length: 100 },
            { api: 'Email__c', label: 'Email', type: 'Email' },
            { api: 'Phone__c', label: 'Phone', type: 'Phone' },
            { api: 'Status__c', label: 'Status', type: 'Picklist', values: ['Prospect', 'Active', 'Inactive'] },
            { api: 'Address__c', label: 'Address', type: 'LongTextArea', length: 32000, visibleLines: 3 },
            { api: 'Revenue_Potential__c', label: 'Revenue Potential', type: 'Currency', scale: 2, precision: 18 }
        ]
    },
    {
        name: 'Job__c',
        label: 'Job',
        pluralLabel: 'Jobs',
        nameFieldType: 'Text',
        sharingModel: 'ControlledByParent', // Depending on lookup vs Master-Detail, prompt says "Employer (1) -> (Many) Job". Let's make it MasterDetail to enable rollups if needed, or Lookup. Prompt says "Lookup to Employer__c". We'll use ReadWrite and Lookup.
        fields: [
            { api: 'Skills_Required__c', label: 'Skills Required', type: 'LongTextArea', length: 32000, visibleLines: 3 },
            { api: 'Experience_Required__c', label: 'Experience Required (Years)', type: 'Number', scale: 0, precision: 2 },
            { api: 'Salary_Range__c', label: 'Salary Range', type: 'Currency', scale: 2, precision: 18 },
            { api: 'Open_Positions__c', label: 'Open Positions', type: 'Number', scale: 0, precision: 4 },
            { api: 'Status__c', label: 'Status', type: 'Picklist', values: ['Open', 'Closed', 'On Hold'] },
            { api: 'Employer__c', label: 'Employer', type: 'Lookup', referenceTo: 'Employer__c', relationshipName: 'Jobs' }
        ]
    },
    {
        name: 'Candidate__c',
        label: 'Candidate',
        pluralLabel: 'Candidates',
        nameFieldType: 'Text',
        sharingModel: 'ReadWrite',
        fields: [
            { api: 'Email__c', label: 'Email', type: 'Email' },
            { api: 'Phone__c', label: 'Phone', type: 'Phone' },
            { api: 'Skills__c', label: 'Skills', type: 'LongTextArea', length: 131072, visibleLines: 3 },
            { api: 'Experience__c', label: 'Experience (Years)', type: 'Number', scale: 1, precision: 4 },
            { api: 'Resume_URL__c', label: 'Resume URL', type: 'Url' },
            { api: 'Status__c', label: 'Status', type: 'Picklist', values: ['Screening', 'Interview', 'Selected', 'Rejected'] },
            { api: 'Job__c', label: 'Job', type: 'Lookup', referenceTo: 'Job__c', relationshipName: 'Candidates' }
        ]
    },
    {
        name: 'Interview__c',
        label: 'Interview',
        pluralLabel: 'Interviews',
        nameFieldType: 'AutoNumber',
        nameFieldFormat: 'INT-{0000}',
        sharingModel: 'ControlledByParent',
        fields: [
            { api: 'Candidate__c', label: 'Candidate', type: 'MasterDetail', referenceTo: 'Candidate__c', relationshipName: 'Interviews' },
            { api: 'Interview_Date__c', label: 'Interview Date', type: 'Date' },
            { api: 'Interview_Type__c', label: 'Interview Type', type: 'Picklist', values: ['HR', 'Technical', 'Final'] },
            { api: 'Feedback__c', label: 'Feedback', type: 'LongTextArea', length: 32000, visibleLines: 3 },
            { api: 'Status__c', label: 'Status', type: 'Picklist', values: ['Scheduled', 'Completed', 'Cleared', 'Failed'] }
        ]
    },
    {
        name: 'Placement__c',
        label: 'Placement',
        pluralLabel: 'Placements',
        nameFieldType: 'AutoNumber',
        nameFieldFormat: 'PLC-{0000}',
        sharingModel: 'ReadWrite',
        fields: [
            { api: 'Candidate__c', label: 'Candidate', type: 'Lookup', referenceTo: 'Candidate__c', relationshipName: 'Placements' },
            { api: 'Employer__c', label: 'Employer', type: 'Lookup', referenceTo: 'Employer__c', relationshipName: 'Placements' },
            { api: 'Job__c', label: 'Job', type: 'Lookup', referenceTo: 'Job__c', relationshipName: 'Placements' },
            { api: 'Joining_Date__c', label: 'Joining Date', type: 'Date' },
            { api: 'Package__c', label: 'Package', type: 'Currency', scale: 2, precision: 18 },
            { api: 'Invoice_Status__c', label: 'Invoice Status', type: 'Picklist', values: ['Pending', 'Paid'] }
        ]
    },
    {
        name: 'Invoice__c',
        label: 'Invoice',
        pluralLabel: 'Invoices',
        nameFieldType: 'AutoNumber',
        nameFieldFormat: 'INV-{0000}',
        sharingModel: 'ControlledByParent',
        fields: [
            { api: 'Employer__c', label: 'Employer', type: 'MasterDetail', referenceTo: 'Employer__c', relationshipName: 'Invoices' },
            { api: 'Placement__c', label: 'Placement', type: 'Lookup', referenceTo: 'Placement__c', relationshipName: 'Invoices' },
            { api: 'Invoice_Amount__c', label: 'Invoice Amount', type: 'Currency', scale: 2, precision: 18 },
            { api: 'Invoice_Date__c', label: 'Invoice Date', type: 'Date' },
            { api: 'Payment_Status__c', label: 'Payment Status', type: 'Picklist', values: ['Pending', 'Paid', 'Overdue'] }
        ]
    }
];

// Generate Custom Objects
objectsDef.forEach(obj => {
    const objDir = path.join(basePath, 'objects', obj.name);
    
    // Object meta
    let objXml = `<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">
    <deploymentStatus>Deployed</deploymentStatus>
    <enableActivities>true</enableActivities>
    <enableBulkApi>true</enableBulkApi>
    <enableReports>true</enableReports>
    <enableSearch>true</enableSearch>
    <enableSharing>true</enableSharing>
    <enableStreamingApi>true</enableStreamingApi>
    <enableHistory>true</enableHistory>
    <label>${obj.label}</label>
    <pluralLabel>${obj.pluralLabel}</pluralLabel>
    <sharingModel>${obj.sharingModel}</sharingModel>
    <nameField>
        ${obj.nameFieldFormat ? `<displayFormat>${obj.nameFieldFormat}</displayFormat>` : ''}
        <label>${obj.label} Name</label>
        <type>${obj.nameFieldType}</type>
    </nameField>
</CustomObject>`;
    writeXml(path.join(objDir, `${obj.name}.object-meta.xml`), objXml);

    // Fields
    obj.fields.forEach(f => {
        let fieldXml = `<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>${f.api}</fullName>
    <label>${f.label}</label>
    <type>${f.type}</type>
    <externalId>false</externalId>
    <required>false</required>
    <trackHistory>false</trackHistory>
    <trackTrending>false</trackTrending>
`;
        if (f.type === 'Text') {
            fieldXml += `    <length>${f.length}</length>\n    <unique>false</unique>\n`;
        } else if (f.type === 'Email') {
            fieldXml += `    <unique>false</unique>\n`;
        } else if (f.type === 'LongTextArea') {
            fieldXml += `    <length>${f.length}</length>\n    <visibleLines>${f.visibleLines}</visibleLines>\n`;
        } else if (f.type === 'Number' || f.type === 'Currency') {
            fieldXml += `    <precision>${f.precision}</precision>\n    <scale>${f.scale}</scale>\n`;
        } else if (f.type === 'Picklist') {
            let vs = f.values.map(v => `            <value>\n                <fullName>${v}</fullName>\n                <default>false</default>\n                <label>${v}</label>\n            </value>`).join('\n');
            fieldXml += `    <valueSet>\n        <valueSetDefinition>\n            <sorted>false</sorted>\n${vs}\n        </valueSetDefinition>\n    </valueSet>\n`;
        } else if (f.type === 'Lookup' || f.type === 'MasterDetail') {
            fieldXml += `    <referenceTo>${f.referenceTo}</referenceTo>\n    <relationshipLabel>${f.relationshipName || f.label}</relationshipLabel>\n    <relationshipName>${f.relationshipName || f.label}</relationshipName>\n`;
            if (f.type === 'MasterDetail') {
                fieldXml += `    <writeRequiresMasterRead>false</writeRequiresMasterRead>\n    <reparentableMasterDetail>false</reparentableMasterDetail>\n`;
            } else {
                fieldXml += `    <deleteConstraint>SetNull</deleteConstraint>\n`;
            }
        }
        fieldXml += `</CustomField>`;
        writeXml(path.join(objDir, 'fields', `${f.api}.field-meta.xml`), fieldXml);
    });

    // Custom Tab
    let tabXml = `<?xml version="1.0" encoding="UTF-8"?>
<CustomTab xmlns="http://soap.sforce.com/2006/04/metadata">
    <customObject>true</customObject>
    <motif>Custom1: Heart</motif>
</CustomTab>`;
    writeXml(path.join(basePath, 'tabs', `${obj.name}.tab-meta.xml`), tabXml);
});


// ----------------------------------------------------
// PHASE 2: SECURITY MODEL
// ----------------------------------------------------

const roles = [
    { fullName: 'CEO', name: 'CEO', parentRole: '' },
    { fullName: 'SalesManager', name: 'Sales Manager', parentRole: 'CEO' },
    { fullName: 'ServiceManager', name: 'Service Manager', parentRole: 'CEO' },
    { fullName: 'SalesExecutive', name: 'Sales Executive', parentRole: 'SalesManager' },
    { fullName: 'ServiceExecutive', name: 'Service Executive', parentRole: 'ServiceManager' }
];

roles.forEach(role => {
    let roleXml = `<?xml version="1.0" encoding="UTF-8"?>
<Role xmlns="http://soap.sforce.com/2006/04/metadata">
    <caseAccessLevel>Edit</caseAccessLevel>
    <contactAccessLevel>Edit</contactAccessLevel>
    <mayForecastManagerShare>false</mayForecastManagerShare>
    <name>${role.name}</name>
    <opportunityAccessLevel>Edit</opportunityAccessLevel>
    ${role.parentRole ? `<parentRole>${role.parentRole}</parentRole>` : ''}
</Role>`;
    writeXml(path.join(basePath, 'roles', `${role.fullName}.role-meta.xml`), roleXml);
});

const profiles = ['J2C_Sales_Profile', 'J2C_Service_Profile', 'J2C_Admin_Profile'];
profiles.forEach(prof => {
    let profXml = `<?xml version="1.0" encoding="UTF-8"?>
<Profile xmlns="http://soap.sforce.com/2006/04/metadata">
    <custom>true</custom>
    <userLicense>Salesforce</userLicense>
    <userPermissions>
        <enabled>true</enabled>
        <name>ApiEnabled</name>
    </userPermissions>
`;
    // Add object permissions based on profile
    objectsDef.forEach(obj => {
        let isRead = true, isCreate = true, isEdit = true, isDel = true, viewAll = false, modAll = false;
        if (prof === 'J2C_Sales_Profile' && (obj.name === 'Candidate__c' || obj.name === 'Interview__c')) {
            isCreate = false; isEdit = false; isDel = false;
        } else if (prof === 'J2C_Service_Profile' && (obj.name === 'Employer__c' || obj.name === 'Job__c' || obj.name === 'Invoice__c')) {
            isCreate = false; isEdit = false; isDel = false;
        }
        if (prof === 'J2C_Admin_Profile') {
            viewAll = true; modAll = true;
        }
        profXml += `    <objectPermissions>
        <allowCreate>${isCreate}</allowCreate>
        <allowDelete>${isDel}</allowDelete>
        <allowEdit>${isEdit}</allowEdit>
        <allowRead>${isRead}</allowRead>
        <modifyAllRecords>${modAll}</modifyAllRecords>
        <viewAllRecords>${viewAll}</viewAllRecords>
        <object>${obj.name}</object>
    </objectPermissions>\n`;
    });
    
    // Add field permissions
    objectsDef.forEach(obj => {
        obj.fields.forEach(f => {
            // Master Details cannot have FieldPermissions in profile API version >= some, but for simplicity let's stick to only Lookups/Text/etc or just add them.
            if(f.type !== 'MasterDetail') {
                let editable = true;
                if (prof === 'J2C_Sales_Profile' && (obj.name === 'Candidate__c' || obj.name === 'Interview__c')) editable = false;
                if (prof === 'J2C_Service_Profile' && (obj.name === 'Employer__c' || obj.name === 'Job__c' || obj.name === 'Invoice__c')) editable = false;
                
                profXml += `    <fieldPermissions>
        <editable>${editable}</editable>
        <field>${obj.name}.${f.api}</field>
        <readable>true</readable>
    </fieldPermissions>\n`;
            }
        });
    });

    profXml += `</Profile>`;
    writeXml(path.join(basePath, 'profiles', `${prof}.profile-meta.xml`), profXml);
});

// Create Application Layout & Permissions
let appXml = `<?xml version="1.0" encoding="UTF-8"?>
<CustomApplication xmlns="http://soap.sforce.com/2006/04/metadata">
    <brand>
        <headerColor>#0070D2</headerColor>
        <shouldOverrideLogo>false</shouldOverrideLogo>
    </brand>
    <description>Journey To Career CRM</description>
    <formFactors>Large</formFactors>
    <label>J2C CRM</label>
    <navType>Standard</navType>
    <tabs>Employer__c</tabs>
    <tabs>Job__c</tabs>
    <tabs>Candidate__c</tabs>
    <tabs>Interview__c</tabs>
    <tabs>Placement__c</tabs>
    <tabs>Invoice__c</tabs>
    <tabs>standard-report</tabs>
    <tabs>standard-Dashboard</tabs>
    <uiType>Lightning</uiType>
</CustomApplication>`;
writeXml(path.join(basePath, 'applications', `J2C_CRM.app-meta.xml`), appXml);

console.log('Metadata Generation Complete.');
