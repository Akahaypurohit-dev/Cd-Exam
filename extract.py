import json
import re

def extract():
    with open('swagg_init2.js', 'r', encoding='utf-8') as f:
        content = f.read()

    # Find "swaggerDoc": {
    # We can match from "swaggerDoc": { until the matching closing brace.
    start_idx = content.find('"swaggerDoc": {')
    if start_idx == -1:
        print("Not found")
        return

    # Move to the first brace of swaggerDoc
    brace_start = content.find('{', start_idx)
    
    brace_count = 0
    in_doc = False
    doc_str = []
    
    for i in range(brace_start, len(content)):
        char = content[i]
        if char == '{':
            brace_count += 1
            in_doc = True
        elif char == '}':
            brace_count -= 1
            
        if in_doc:
            doc_str.append(char)
            if brace_count == 0:
                break
                
    json_str = "".join(doc_str)
    
    try:
        # verify it's valid json
        parsed = json.loads(json_str)
        with open('swagger.json', 'w', encoding='utf-8') as out:
            json.dump(parsed, out, indent=2)
        print("Successfully extracted and saved swagger.json")
    except Exception as e:
        print("Error parsing extracted string as JSON:", e)
        # Write it anyway for inspection
        with open('swagger.json', 'w', encoding='utf-8') as out:
            out.write(json_str)

if __name__ == "__main__":
    extract()
