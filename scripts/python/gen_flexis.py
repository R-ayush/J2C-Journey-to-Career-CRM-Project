import os

objects = ['Employer__c', 'Job__c', 'Candidate__c', 'Interview__c', 'Placement__c', 'Invoice__c']
base_dir = r"c:\Users\ASUS\Desktop\Salesforce_Codes\J2C Project\force-app\main\default"

flexi_dir = os.path.join(base_dir, "flexipages")
os.makedirs(flexi_dir, exist_ok=True)

flexipage_content = """<?xml version="1.0" encoding="UTF-8"?>
<FlexiPage xmlns="http://soap.sforce.com/2006/04/metadata">
    <flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentInstanceProperties>
                    <name>collapsed</name>
                    <value>false</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>enableActionsConfiguration</name>
                    <value>false</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>enableActionsInNative</name>
                    <value>false</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>hideChatterActions</name>
                    <value>false</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>hideHeader</name>
                    <value>false</value>
                </componentInstanceProperties>
                <componentName>force:highlightsPanel</componentName>
            </componentInstance>
        </itemInstances>
        <name>header</name>
        <type>Region</type>
    </flexiPageRegions>
    <flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentName>force:detailPanel</componentName>
            </componentInstance>
        </itemInstances>
        <name>left</name>
        <type>Region</type>
    </flexiPageRegions>
    <flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentInstanceProperties>
                    <name>relatedListComponentOverride</name>
                    <value>NONE</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>rowsToDisplay</name>
                    <value>10</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>showActionBar</name>
                    <value>true</value>
                </componentInstanceProperties>
                <componentName>force:relatedListContainer</componentName>
            </componentInstance>
        </itemInstances>
        <name>right</name>
        <type>Region</type>
    </flexiPageRegions>
    <masterLabel>{obj_name} Record Page</masterLabel>
    <sobjectType>{obj}</sobjectType>
    <template>
        <name>flexipage:recordHomeTwoColEqualHeaderTemplate</name>
    </template>
    <type>RecordPage</type>
</FlexiPage>"""

for obj in objects:
    obj_name = obj.replace('__c', '')
    with open(os.path.join(flexi_dir, f"{obj}_Record_Page.flexipage-meta.xml"), 'w', encoding='utf-8') as f:
        f.write(flexipage_content.format(obj=obj, obj_name=obj_name))

print(f"Created {len(objects)} flexipages.")

objs_dir = os.path.join(base_dir, "objects")

for obj in objects:
    obj_file = os.path.join(objs_dir, obj, f"{obj}.object-meta.xml")
    if os.path.exists(obj_file):
        with open(obj_file, 'r', encoding='utf-8') as f:
            content = f.read()
            
        overrideXML = f"""
    <actionOverrides>
        <actionName>View</actionName>
        <comment>Action override created by Lightning App Builder during activation.</comment>
        <content>{obj}_Record_Page</content>
        <formFactor>Large</formFactor>
        <skipRecordTypeSelect>false</skipRecordTypeSelect>
        <type>Flexipage</type>
    </actionOverrides>
    <actionOverrides>
        <actionName>View</actionName>
        <content>{obj}_Record_Page</content>
        <formFactor>Small</formFactor>
        <skipRecordTypeSelect>false</skipRecordTypeSelect>
        <type>Flexipage</type>
    </actionOverrides>"""
        
        if "<actionOverrides>" not in content:
            content = content.replace("</CustomObject>", overrideXML + "\n</CustomObject>")
            with open(obj_file, 'w', encoding='utf-8') as f:
                f.write(content)

print("Updated Action Overrides in Custom Objects.")
