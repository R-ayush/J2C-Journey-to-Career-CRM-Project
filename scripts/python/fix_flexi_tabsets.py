import os
import xml.etree.ElementTree as ET

objects = ['Employer__c', 'Job__c', 'Candidate__c', 'Interview__c', 'Placement__c', 'Invoice__c']
base_dir = r"c:\Users\ASUS\Desktop\Salesforce_Codes\J2C Project\force-app\main\default"
flexi_dir = os.path.join(base_dir, "flexipages")

ET.register_namespace('', "http://soap.sforce.com/2006/04/metadata")

def indent(elem, level=0):
    i = "\n" + level*"    "
    if len(elem):
        if not elem.text or not elem.text.strip():
            elem.text = i + "    "
        if not elem.tail or not elem.tail.strip():
            elem.tail = i
        for elem in elem:
            indent(elem, level+1)
        if not elem.tail or not elem.tail.strip():
            elem.tail = i
    else:
        if level and (not elem.tail or not elem.tail.strip()):
            elem.tail = i

for obj in objects:
    clean_obj = obj.replace('__c', '')
    new_name = f"{clean_obj}_Record_Page"
    file_path = os.path.join(flexi_dir, f"{new_name}.flexipage-meta.xml")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # We are going to replace the 'main' and 'sidebar' regions with tabsets
    
    main_region_xml = """<flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentInstanceProperties>
                    <name>active</name>
                    <value>true</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>body</name>
                    <value>detailTabContent</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>title</name>
                    <value>Standard.Tab.detail</value>
                </componentInstanceProperties>
                <componentName>flexipage:tab</componentName>
                <identifier>detailTab</identifier>
            </componentInstance>
        </itemInstances>
        <name>maintabs</name>
        <type>Facet</type>
    </flexiPageRegions>
    <flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentName>force:detailPanel</componentName>
                <identifier>force_detailPanel</identifier>
            </componentInstance>
        </itemInstances>
        <name>detailTabContent</name>
        <type>Facet</type>
    </flexiPageRegions>
    <flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentInstanceProperties>
                    <name>regions</name>
                    <value>maintabs</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>tabsetConfig</name>
                    <value>{&quot;UUID&quot;:&quot;maintabsConfig&quot;,&quot;activeTab&quot;:&quot;detailTab&quot;,&quot;tabs&quot;:[{&quot;UUID&quot;:&quot;detailTab&quot;,&quot;tabName&quot;:&quot;Standard.Tab.detail&quot;,&quot;tabKey&quot;:&quot;detailTab&quot;,&quot;locked&quot;:false,&quot;allowGuestUser&quot;:false,&quot;seedComponents&quot;:[]}]}</value>
                </componentInstanceProperties>
                <componentName>flexipage:tabset</componentName>
                <identifier>flexipage_tabset_main</identifier>
            </componentInstance>
        </itemInstances>
        <name>main</name>
        <type>Region</type>
    </flexiPageRegions>"""

    sidebar_region_xml = """<flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentInstanceProperties>
                    <name>active</name>
                    <value>true</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>body</name>
                    <value>relatedTabContent</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>title</name>
                    <value>Standard.Tab.relatedLists</value>
                </componentInstanceProperties>
                <componentName>flexipage:tab</componentName>
                <identifier>relatedTab</identifier>
            </componentInstance>
        </itemInstances>
        <name>sidebartabs</name>
        <type>Facet</type>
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
        <name>relatedTabContent</name>
        <type>Facet</type>
    </flexiPageRegions>
    <flexiPageRegions>
        <itemInstances>
            <componentInstance>
                <componentInstanceProperties>
                    <name>regions</name>
                    <value>sidebartabs</value>
                </componentInstanceProperties>
                <componentInstanceProperties>
                    <name>tabsetConfig</name>
                    <value>{&quot;UUID&quot;:&quot;sidebartabsConfig&quot;,&quot;activeTab&quot;:&quot;relatedTab&quot;,&quot;tabs&quot;:[{&quot;UUID&quot;:&quot;relatedTab&quot;,&quot;tabName&quot;:&quot;Standard.Tab.relatedLists&quot;,&quot;tabKey&quot;:&quot;relatedTab&quot;,&quot;locked&quot;:false,&quot;allowGuestUser&quot;:false,&quot;seedComponents&quot;:[]}]}</value>
                </componentInstanceProperties>
                <componentName>flexipage:tabset</componentName>
                <identifier>flexipage_tabset_sidebar</identifier>
            </componentInstance>
        </itemInstances>
        <name>sidebar</name>
        <type>Region</type>
    </flexiPageRegions>"""

    header_xml = """<?xml version="1.0" encoding="UTF-8"?>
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
    </flexiPageRegions>"""
    
    footer_xml = f"""    <masterLabel>{clean_obj} Record Page</masterLabel>
    <sobjectType>{obj}</sobjectType>
    <template>
        <name>flexipage:recordHomeTemplateDesktop</name>
    </template>
    <type>RecordPage</type>
</FlexiPage>"""

    final_xml = header_xml + "\n" + main_region_xml + "\n" + sidebar_region_xml + "\n" + footer_xml

    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(final_xml)

print("FlexiPages tabs added successfully.")
