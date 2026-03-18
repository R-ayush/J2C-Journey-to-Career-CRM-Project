import os
import re

objects = ['Employer__c', 'Job__c', 'Candidate__c', 'Interview__c', 'Placement__c', 'Invoice__c']
base_dir = r"c:\Users\ASUS\Desktop\Salesforce_Codes\J2C Project\force-app\main\default"
flexi_dir = os.path.join(base_dir, "flexipages")

for obj in objects:
    clean_obj = obj.replace('__c', '')
    new_name = f"{clean_obj}_Record_Page"
    file_path = os.path.join(flexi_dir, f"{new_name}.flexipage-meta.xml")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # regex to strip the hideHeader component property block
    pattern = r"<componentInstanceProperties>\s*<name>hideHeader</name>\s*<value>false</value>\s*</componentInstanceProperties>"
    content = re.sub(pattern, "", content)
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)

print("Removed hideHeader property.")
