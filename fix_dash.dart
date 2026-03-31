import 'dart:io';

void main() {
  final file = File('lib/Screens/screen_dashboard_home.dart');
  var content = file.readAsStringSync();
  content = content.replaceAll(
    'child: GestureDetector(\n                              onTap: () {',
    'child: BouncingWrapper(\n                              onTap: () {'
  );
  content = content.replaceAll(
    'return GestureDetector(\n      onTap: () {',
    'return BouncingWrapper(\n      onTap: () {'
  );
  file.writeAsStringSync(content);
  print('Done');
}
