import os

files = [
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\terms_of_service\terms_of_service.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\privacy_policy\privacy_policy.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\disclaimer\disclaimer.dart'
]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Replace `\n",` with `\n\n",` to restore a blank line after each TextSpan
    content = content.replace('\\n",', '\\n\\n",')
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Restored gaps in {file}")

print("Done.")
