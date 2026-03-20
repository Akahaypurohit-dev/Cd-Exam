import 'dart:io';
import 'dart:convert';

void main() async {
  final file = File('swagger.json');
  final content = await file.readAsString();
  final spec = jsonDecode(content);

  final paths = spec['paths'] as Map<String, dynamic>?;
  if (paths == null) {
    print('No paths found');
    return;
  }

  final buffer = StringBuffer();
  buffer.writeln('--- APIs ---');
  paths.forEach((path, methods) {
    (methods as Map<String, dynamic>).forEach((method, details) {
      if (details is Map) {
        final summary = details['summary'] ?? 'No summary';
        final tags = details['tags']?.join(', ') ?? 'No tags';
        buffer.writeln('${'[' +
            tags}] ${method.toUpperCase()} $path : ' +
            summary);
      }
    });
  });

  await File('apis_out.txt').writeAsString(buffer.toString());
}
