import 'dart:io'; void main() { final file = File('assets/images/m1.jpeg'); final bytes = file.readAsBytesSync(); print('Bytes length: '); }
