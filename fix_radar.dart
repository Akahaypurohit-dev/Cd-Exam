import 'dart:io';

void main() {
  final file = File('lib/Screens/screen_stats.dart');
  var content = file.readAsStringSync();
  
  final target = 'final data = subjects.toList(); // Fixed: Show all subjects (e.g. 4) instead of just 3';
  
  final replacement = '''
    final List<String> coreSubjects = [
      'Project Management Fundamentals and Core Concepts',
      'Predictive, Plan-Based Methodologies',
      'Agile Frameworks/Methodologies',
      'Business Analysis Frameworks',
    ];

    final List<SubjectPerformance> paddedData = [];
    for (final core in coreSubjects) {
      final matchIndex = subjects.indexWhere((s) {
        final sLower = s.subject.toLowerCase();
        final cLower = core.toLowerCase();
        // Match exact or prefix if names are cut off in the API
        return sLower == cLower || 
               cLower.contains(sLower.length > 10 ? sLower.substring(0, 10) : sLower) ||
               sLower.contains(cLower.length > 10 ? cLower.substring(0, 10) : cLower);
      });
      
      if (matchIndex != -1) {
        paddedData.add(subjects[matchIndex]);
      } else {
        paddedData.add(SubjectPerformance(
          subject: core,
          accuracy: 0.0,
          total: 0,
        ));
      }
    }
    
    final data = paddedData;''';

  if (content.contains(target)) {
    content = content.replaceFirst(target, replacement);
    file.writeAsStringSync(content);
    print('Radar chart fixed with 4 static axes padding.');
  } else {
    print('Target not found!');
  }
}
