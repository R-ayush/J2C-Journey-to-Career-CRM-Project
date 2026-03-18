import os

classes_dir = r"c:\Users\ASUS\Desktop\Salesforce_Codes\J2C Project\force-app\main\default\classes"

prefixes_to_delete = [
    "ChangePasswordController",
    "CommunitiesLandingController",
    "CommunitiesLoginController",
    "CommunitiesSelfRegConfirm",
    "CommunitiesSelfRegController",
    "ForgotPasswordController",
    "LightningForgotPasswordController",
    "LightningLoginFormController",
    "LightningSelfRegisterController",
    "MicrobatchSelfRegController",
    "MyProfilePageController",
    "SiteLoginController",
    "SiteRegisterController"
]

files_deleted = 0

for filename in os.listdir(classes_dir):
    clean_name = filename.strip()
    for prefix in prefixes_to_delete:
        if clean_name.startswith(prefix):
            file_path = os.path.join(classes_dir, filename)
            try:
                os.remove(file_path)
                print(f"Deleted: {filename}")
                files_deleted += 1
            except Exception as e:
                print(f"Error deleting {filename}: {e}")
                
print(f"Total files deleted: {files_deleted}")
