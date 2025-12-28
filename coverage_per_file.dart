// ignore_for_file: avoid_print
import 'dart:io';

void main() {
  final file = File('coverage/lcov.info');
  if (!file.existsSync()) return;

  final lines = file.readAsLinesSync();
  String? currentFile;
  int lf = 0;
  int lh = 0;

  print('Coverage per file:');
  for (var line in lines) {
    if (line.startsWith('SF:')) {
      currentFile = line.substring(3);
      lf = 0;
      lh = 0;
    } else if (line.startsWith('LF:')) {
      lf = int.parse(line.split(':')[1]);
    } else if (line.startsWith('LH:')) {
      lh = int.parse(line.split(':')[1]);
    } else if (line == 'end_of_record') {
      final percentage = lf == 0 ? 0 : (lh / lf) * 100;
      print('${percentage.toStringAsFixed(2).padLeft(6)}% | $lh/$lf | $currentFile');
    }
  }
}
