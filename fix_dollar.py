import os

files = [
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\terms_of_service\terms_of_service.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\privacy_policy\privacy_policy.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\disclaimer\disclaimer.dart'
]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # In Dart string, we just want `\$` instead of `\\$`
    # The literal file content has `\\$`
    content = content.replace('\\\\$', '\\$')
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Fixed dollar signs in {file}")

print("Done.")
