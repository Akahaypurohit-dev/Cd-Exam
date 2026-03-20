import 'dart:io';

void main() async {
  final process = await Process.start('dart', ['analyze', '--format=machine']);

  // Create output file
  final file = File('dart_errors.txt');
  final sink = file.openWrite();

  process.stdout.listen((var data) {
    final str = String.fromCharCodes(data);
    for (var line in str.split('\n')) {
      if (line.contains('ERROR|') || line.contains('error ')) {
        sink.writeln(line);
      }
    }
  });

  process.stderr.listen((var data) {
    // Read stderr if any
  });

  await process.exitCode;
  await sink.close();
  print('Done parsing errors.');
}
