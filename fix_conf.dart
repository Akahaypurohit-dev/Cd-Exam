import 'dart:io';

void main() {
  final file = File('lib/Screens/screen_quiz_review.dart');
  var content = file.readAsStringSync();
  
  final target1 = '''
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),''';
            
  final replace1 = '''
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Column(
              children: [
                // Header
                _buildHeader(),''';

  final target2 = '''
            // Footer
            _buildFooter(),
          ],
        ),
      ),
    );
  }''';

  final replace2 = '''
            // Footer
            _buildFooter(),
          ],
        ),
        // Confetti Overlay
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
            ],
            gravity: 0.1,
            numberOfParticles: 50,
            emissionFrequency: 0.05,
          ),
        ),
      ],
    ),
  ),
);
}''';

  content = content.replaceFirst(target1, replace1);
  content = content.replaceFirst(target2, replace2);
  
  file.writeAsStringSync(content);
  print('Done editing confetti wrapper');
}
