import 'dart:io';
import 'dart:convert';

void main() async {
  final file = File('swagger.json');
  final content = await file.readAsString();
  final spec = jsonDecode(content);

  final schemas = spec['components']?['schemas'] as Map<String, dynamic>?;
  if (schemas == null) {
    print('No schemas found');
    return;
  }

  final buffer = StringBuffer();
  schemas.forEach((name, details) {
    buffer.writeln('--- $name ---');
    final props = details['properties'] as Map<String, dynamic>?;
    if (props != null) {
      props.forEach((prop, propDetails) {
        String type = propDetails['type'] ?? 'dynamic';
        if (type == 'array') {
          final items = propDetails['items'] as Map?;
          if (items != null && items['\$ref'] != null) {
            type = 'array of ${items['\$ref']}';
          } else if (items != null && items['type'] != null) {
            type = 'array of ${items['type']}';
          }
        }
        buffer.writeln('  $prop: $type');
      });
    }
  });

  await File('schemas_out.txt').writeAsString(buffer.toString());
}
