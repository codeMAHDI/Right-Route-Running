import os
import re

files = [
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\terms_of_service\terms_of_service.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\privacy_policy\privacy_policy.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\disclaimer\disclaimer.dart'
]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Address lines
    content = content.replace('Leavitt & Davis LLC\\n\\n', 'Leavitt & Davis LLC\\n')
    content = content.replace('7909 Lost River Road\\n\\n', '7909 Lost River Road\\n')
    content = content.replace('Horace, ND 58047\\n\\n', 'Horace, ND 58047\\n')
    # If the user removed `\n` entirely, let's also fix that by adding it back
    content = re.sub(r'text:\s*"Leavitt & Davis LLC"', 'text: "Leavitt & Davis LLC\\n"', content)
    content = re.sub(r'text:\s*"7909 Lost River Road"', 'text: "7909 Lost River Road\\n"', content)
    content = re.sub(r'text:\s*"Horace, ND 58047"', 'text: "Horace, ND 58047\\n"', content)
    
    # We leave `legal@getrightroute.app\n\n` or similar alone, or just leave it since it's the last one.
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Fixed address block in {file}")

print("Done.")
