import 'dart:io';

void main() {
  final file = File('lib/Screens/screen_quizzes.dart');
  var content = file.readAsStringSync();
  
  if (!content.contains('bouncing_wrapper.dart')) {
    content = content.replaceFirst(
      "import '../utils/error_handler.dart';",
      "import '../utils/error_handler.dart';\nimport '../widgets/bouncing_wrapper.dart';"
    );
  }

  content = content.replaceAll(
    'child: GestureDetector(\n        onTap: () {',
    'child: BouncingWrapper(\n        onTap: () {'
  );
  
  file.writeAsStringSync(content);
  print('Done quizzes replacement');
}
