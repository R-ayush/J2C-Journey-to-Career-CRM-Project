import os
import xml.etree.ElementTree as ET

objects = ['Employer__c', 'Job__c', 'Candidate__c', 'Interview__c', 'Placement__c', 'Invoice__c']
base_dir = r"c:\Users\ASUS\Desktop\Salesforce_Codes\J2C Project\force-app\main\default"
flexi_dir = os.path.join(base_dir, "flexipages")

# 1. Revert Flexipages back to previous working state without complex buggy tabsets
for obj in objects:
    clean_obj = obj.replace('__c', '')
    new_name = f"{clean_obj}_Record_Page"
    file_path = os.path.join(flexi_dir, f"{new_name}.flexipage-meta.xml")
    
    simple_flexi = f"""<?xml version="1.0" encoding="UTF-8"?>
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
                <componentName>force:highlightsPanel</componentName>
                <identifier>force_highlightsPanel</identifier>
            </componentInstance>
        </itemInstances>
        <name>header</name>
        <type>Region</type>
    </flexiPageRegions>
    <flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentName>force:detailPanel</componentName>
                <identifier>force_detailPanel</identifier>
            </componentInstance>
        </itemInstances>
        <name>main</name>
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
                <identifier>force_relatedListContainer</identifier>
            </componentInstance>
        </itemInstances>
        <name>sidebar</name>
        <type>Region</type>
    </flexiPageRegions>
    <masterLabel>{clean_obj} Record Page</masterLabel>
    <sobjectType>{obj}</sobjectType>
    <template>
        <name>flexipage:recordHomeTemplateDesktop</name>
    </template>
    <type>RecordPage</type>
</FlexiPage>"""

    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(simple_flexi)

print("FlexiPages reverted to working non-tab layout.")

# 2. Inject Related Lists into Layouts
layouts_dir = os.path.join(base_dir, "layouts")

relations_map = {
    'Employer__c': ['Job__c', 'Placement__c', 'Invoice__c'],
    'Job__c': ['Candidate__c', 'Placement__c'],
    'Candidate__c': ['Interview__c', 'Placement__c'],
    'Placement__c': ['Invoice__c']
}

ET.register_namespace('', 'http://soap.sforce.com/2006/04/metadata')
namespace = '{http://soap.sforce.com/2006/04/metadata}'

for parent_obj, children in relations_map.items():
    clean_parent = parent_obj.replace('__c', '')
    layout_file = os.path.join(layouts_dir, f"{parent_obj}-{clean_parent} Layout.layout-meta.xml")
    
    if os.path.exists(layout_file):
        tree = ET.parse(layout_file)
        root = tree.getroot()
        
        # Check existing to prevent dupes
        existing_lists = [rl.find(f'{namespace}relatedList').text for rl in root.findall(f'{namespace}relatedLists') if rl.find(f'{namespace}relatedList') is not None]
        
        for child in children:
            if child not in existing_lists:
                rl = ET.SubElement(root, f'{namespace}relatedLists')
                f1 = ET.SubElement(rl, f'{namespace}fields')
                f1.text = 'NAME'
                rname = ET.SubElement(rl, f'{namespace}relatedList')
                rname.text = child
                
        tree.write(layout_file, encoding='utf-8', xml_declaration=True)

print("Injected Related Lists into Layout XMLs.")
