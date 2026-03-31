import 'dart:io';

void main() {
  // 1. Fix Quiz Quit Popup
  final quizFile = File('lib/Screens/screen_cbt_assessment.dart');
  var quizContent = quizFile.readAsStringSync();
  
  if (quizContent.contains("title: const Text('Quit Exam'),")) {
    quizContent = quizContent.replaceFirst('''  Future<bool> _onWillPop() async {
    bool? shouldQuit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quit Exam'),
        content: const Text(
            'Are you sure you want to exit? Your progress is saved locally, but the timer will continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Quit'),
          ),
        ],
      ),
    );
    return shouldQuit ?? false;
  }''', '''  Future<bool> _onWillPop() async {
    return true; // Exit instantly as requested
  }''');
    quizFile.writeAsStringSync(quizContent);
    print('Updated screen_cbt_assessment.dart');
  } else {
    print('screen_cbt_assessment.dart: Could not find exact popup string.');
  }

  // 2. Fix Radar Chart
  final statsFile = File('lib/Screens/screen_stats.dart');
  var statsContent = statsFile.readAsStringSync();
  
  if (statsContent.contains('final data = subjects.take(3).toList();')) {
    statsContent = statsContent.replaceFirst(
      'final data = subjects.take(3).toList();',
      'final data = subjects.toList(); // Fixed: Show all subjects (e.g. 4) instead of just 3'
    );
    statsFile.writeAsStringSync(statsContent);
    print('Updated screen_stats.dart');
  } else {
    print('screen_stats.dart: Could not find take(3) string.');
  }
}
