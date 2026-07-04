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

    # Fix height multiplier
    content = content.replace('height: context.h(1.44)', 'height: 1.4')
    
    # Fix triple newlines. We have `\n\n",` inside TextSpan, and sometimes `TextSpan(text: "\n"),`
    # Let's just replace `\\n\\n",` with `\\n",` in the literal string.
    # Wait, in dart code it's actually `\n\n",` (literal backslash, n, backslash, n) because we escaped it, 
    # but the file contains literal `\n\n` inside the string.
    # Let's replace `\\n\\n",` with `\\n",`
    content = content.replace('\\n\\n",', '\\n",')
    
    # Let's remove the extra `TextSpan(text: "\\n"),` if there are too many gaps.
    # We can just replace `TextSpan(text: "\\n"),` with ``.
    # Wait, dart format might have formatted it as:
    # TextSpan(text: "\n"),
    # Let's remove it using regex:
    content = re.sub(r'TextSpan\(\s*text:\s*"\\n"\s*\),?', '', content)

    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Fixed spacing in {file}")

print("Done.")
