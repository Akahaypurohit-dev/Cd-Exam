const fs = require('fs');

const content = fs.readFileSync('swagg_init2.js', 'utf8');
const optionsStart = content.indexOf('var options = {');
const optionsEndText = '  };\n  url = options.swaggerUrl || url';
let optionsEnd = content.indexOf(optionsEndText);
if (optionsEnd === -1) {
    // try finding just the end of options
    // It's usually `  };\n  var swaggerOptions = options.swaggerOptions;`
    optionsEnd = content.indexOf('  };\n  var swaggerOptions =');
    if (optionsEnd === -1) {
        optionsEnd = content.indexOf('  };\n'); // fallback
    }
}

// Alternatively, we can use regex to pull out swaggerDoc
const match = content.match(/"swaggerDoc":\s*(\{[\s\S]*\}),\n\s*"customOptions"/);
if (match) {
    fs.writeFileSync('swagger.json', match[1]);
    console.log('Extracted successfully using regex.');
    process.exit(0);
}

// Let's just do a naive extraction
// "swaggerDoc": { ... }
const docStart = content.indexOf('"swaggerDoc": {');
if (docStart !== -1) {
    let braceCount = 0;
    let inDoc = false;
    let docStr = '';
    for (let i = docStart + 14; i < content.length; i++) {
        if (content[i] === '{') {
            braceCount++;
            inDoc = true;
        } else if (content[i] === '}') {
            braceCount--;
        }

        if (inDoc) {
            docStr += content[i];
            if (braceCount === 0) {
                break;
            }
        }
    }
    fs.writeFileSync('swagger.json', docStr);
    console.log('Extracted successfully using brace counting.');
} else {
    console.log('Could not find swaggerDoc');
}
