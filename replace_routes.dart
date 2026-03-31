import 'dart:io';

void main() {
  final dir = Directory('lib');
  for (var file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      var content = file.readAsStringSync();
      if (content.contains('MaterialPageRoute')) {
        content = content.replaceAll('MaterialPageRoute', 'CupertinoPageRoute');
        if (!content.contains('package:flutter/cupertino.dart') && !content.contains("import 'package:flutter/cupertino.dart';")) {
          final importLine = "import 'package:flutter/cupertino.dart';\n";
          content = importLine + content;
        }
        file.writeAsStringSync(content);
        print('Updated \${file.path}');
      }
    }
  }
}
