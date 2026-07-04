import re
import os

files = [
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\terms_of_service\terms_of_service.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\privacy_policy\privacy_policy.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\disclaimer\disclaimer.dart'
]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Find the Text block
    # Using a non-greedy dotall for the whole text and style block
    match = re.search(r'Text\(\s*\"\"\"(.*?)\"\"\",\s*style:\s*TextStyle\([\s\S]*?\),\s*\)', content, re.DOTALL)
    if not match:
        print(f"Could not find Text block in {file}")
        continue

    text_content = match.group(1)
    
    # Process the text
    lines = text_content.split('\n')
    spans = []
    
    for i, line in enumerate(lines):
        line = line.strip()
        if not line:
            spans.append('TextSpan(text: "\\n"),')
            continue
            
        is_heading = False
        if re.match(r'^\d+(\.\d+)?\.\s+', line):
            is_heading = True
        elif line == 'Important Notice':
            is_heading = True
        elif 'Terms of Service' in line or 'Privacy Policy' in line or 'Legal Disclaimer' in line:
            if i == 0:
                is_heading = True
        
        is_bullet = False
        if line.endswith(';') or line.endswith('; or') or line.endswith('; and') or line.startswith('A guarantee that') or line.startswith('A legal opinion') or line.startswith('A substitute for') or line.startswith('Verifying that') or line.startswith('Obtaining all') or line.startswith('Ensuring compliance') or line.startswith('Maintaining all') or line.startswith('Verifying actual') or line.startswith('Complying with') or line.startswith('Any Route Output') or line.startswith('Any inaccuracy') or line.startswith('Any failure') or line.startswith('Any accident') or line.startswith('Any interruption') or line.startswith('Provide, operate') or line.startswith('Authenticate your') or line.startswith('Communicate with') or line.startswith('Send marketing') or line.startswith('Comply with legal') or line.startswith('Protect our') or line.startswith('Generate route') or line.startswith('Improve the') or line.startswith('Train, validate') or line.startswith('Create aggregated') or re.match(r'^(Access|Correction|Deletion|Restriction and Objection|Portability|Marketing opt-out|U\.S\. State Rights):', line):
            is_bullet = True

        # fix $ variables
        text_to_print = line.replace('"', '\\"').replace('$', '\\$')
        
        if is_heading:
            spans.append(f'TextSpan(text: "{text_to_print}\\n\\n", style: TextStyle(fontWeight: FontWeight.bold, fontSize: context.sp(19))),')
        elif is_bullet:
            spans.append(f'TextSpan(text: "•  {text_to_print}\\n\\n", style: TextStyle(fontWeight: FontWeight.w300, fontSize: context.sp(17))),')
        else:
            spans.append(f'TextSpan(text: "{text_to_print}\\n\\n", style: TextStyle(fontWeight: FontWeight.w300, fontSize: context.sp(17))),')

    dart_code = f'''RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Lato',
                                  height: context.h(1.44),
                                ),
                                children: [
                                  {'\\n                                  '.join(spans)}
                                ],
                              ),
                            )'''

    new_content = content[:match.start()] + dart_code + content[match.end():]
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(new_content)

print("Done formatting.")
