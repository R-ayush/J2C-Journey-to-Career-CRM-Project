import os
import re

base_dir = r"c:\Users\ASUS\Desktop\Salesforce_Codes\J2C Project\force-app\main\default"
layouts_dir = os.path.join(base_dir, "layouts")

# Correct relationship names with __r suffix
relations_map = {
    'Employer__c': ['Jobs__r', 'Placements__r', 'Invoices__r'],
    'Job__c': ['Candidates__r', 'Placements__r'],
    'Candidate__c': ['Interviews__r', 'Placements__r'],
    'Placement__c': ['Invoices__r']
}

for parent_obj, children in relations_map.items():
    clean_parent = parent_obj.replace('__c', '')
    layout_file = os.path.join(layouts_dir, f"{parent_obj}-{clean_parent} Layout.layout-meta.xml")
    
    if os.path.exists(layout_file):
        with open(layout_file, 'r', encoding='utf-8') as f:
            content = f.read()

        for child in children:
            if f"<relatedList>{child}</relatedList>" not in content:
                # Add it before the first <showEmailCheckbox> standard tag
                new_list = f"""    <relatedLists>
        <fields>NAME</fields>
        <relatedList>{child}</relatedList>
    </relatedLists>
    <showEmailCheckbox>"""
                content = content.replace("    <showEmailCheckbox>", new_list)
        
        with open(layout_file, 'w', encoding='utf-8') as f:
            f.write(content)

print("Injected correct Relationship Related Lists safely.")
