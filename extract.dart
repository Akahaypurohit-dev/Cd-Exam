import 'dart:io';
import 'dart:convert';

void main() {
  final content = File('swagger-ui-init.js').readAsStringSync();
  final searchStr = '"swaggerDoc": ';
  final startIndex = content.indexOf(searchStr);
  
  if (startIndex != -1) {
    // Determine where the JSON actually starts
    final jsonStart = startIndex + searchStr.length;
    final customOptionsIndex = content.indexOf(',\n  "customOptions"', jsonStart);
    
    // Fallback if formatting differs
    final endIdx = customOptionsIndex != -1 
        ? customOptionsIndex 
        : content.lastIndexOf('};') - 1;
        
    final jsonStr = content.substring(jsonStart, endIdx).trim();
    
    try {
      final decoded = jsonDecode(jsonStr);
      final paths = decoded['paths'] as Map<String, dynamic>;
      final summaryFile = File('swagger_summary.md');
      var summary = '# API Endpoints\n\n';
      
      paths.forEach((path, methods) {
        summary += '## ' + path + '\n';
        (methods as Map<String, dynamic>).forEach((method, details) {
          summary += '- **' + method.toUpperCase() + '**: ' + (details["summary"] ?? "") + '\n';
        });
        summary += '\n';
      });
      
      summaryFile.writeAsStringSync(summary);
      print('Saved swagger_summary.md');
      
    } catch (e) {
      print('JSON Parse Error');
    }
  } else {
    print('Not found "swaggerDoc":');
  }
}
