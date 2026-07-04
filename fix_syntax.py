import os

files = [
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\terms_of_service\terms_of_service.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\privacy_policy\privacy_policy.dart',
    r'c:\Users\adnan\Downloads\right_route_app\right_route_app\lib\views\authentication\disclaimer\disclaimer.dart'
]

for file in files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # The issue is an extra `),` left over because the regex didn't capture the closing parenthesis of the Text() widget.
    # The RichText widget is already properly closed with `)`.
    # Let's replace the string `),\n                            ),` with `),` but we need to be precise.
    # We know the context is right before `SizedBox(height: context.h(40)),`
    
    # Let's find:
    #                             ),
    #                             ),
    #
    #                             SizedBox(height: context.h(40)),
    
    # We can just use string replace for the specific block:
    search_str = """                            ),
                            ),

                            SizedBox(height: context.h(40)),"""
                            
    replace_str = """                            ),

                            SizedBox(height: context.h(40)),"""
                            
    if search_str in content:
        content = content.replace(search_str, replace_str)
        with open(file, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Fixed {file}")
    else:
        # Maybe indentation differs, let's use regex
        import re
        content = re.sub(r'\),\s*\),\s*SizedBox\(height: context\.h\(40\)\)', r'),\n\n                            SizedBox(height: context.h(40))', content)
        with open(file, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Fixed (regex) {file}")

print("Done fixing syntax.")
