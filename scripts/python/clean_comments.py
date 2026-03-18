import os
import re

def clean_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    ext = os.path.splitext(filepath)[1]
    original_content = content
    
    if ext in ['.cls', '.trigger', '.js', '.css']:
        # Remove block comments
        content = re.sub(r'/\*[\s\S]*?\*/', '', content)
        # Remove line comments, avoiding URLs like https://
        content = re.sub(r'(?<!:)//.*', '', content)
    elif ext == '.html':
        # Remove HTML comments
        content = re.sub(r'<!--[\s\S]*?-->', '', content)
        
    # Remove excessive blank lines
    lines = content.split('\n')
    cleaned_lines = []
    
    for line in lines:
        if line.strip() != '' or (len(cleaned_lines) > 0 and cleaned_lines[-1].strip() != ''):
            cleaned_lines.append(line)
            
    content = '\n'.join(cleaned_lines)
    
    # Optional: compact trailing blank lines
    content = re.sub(r'\n{3,}', '\n\n', content)
    
    if content != original_content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content.strip() + '\n')
        print(f"Cleaned: {os.path.basename(filepath)}")

base_dir = r"c:\Users\ASUS\Desktop\Salesforce_Codes\J2C Project\force-app\main\default"

for root, _, files in os.walk(base_dir):
    for file in files:
        if file.endswith(('.cls', '.trigger', '.js', '.html', '.css')):
            filepath = os.path.join(root, file)
            if '__tests__' in filepath or 'lwc' not in filepath and 'classes' not in filepath and 'triggers' not in filepath:
                # only target apex classes, triggers, and lwcs
                continue
                
            clean_file(filepath)

print("Done removing comments and minifying files.")
