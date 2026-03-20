import 'dart:io'; import 'dart:convert'; void main() { final s = jsonDecode(File('swagger.json').readAsStringSync()); print(jsonEncode(s['components']['schemas']['SaveProfileBody'])); }
