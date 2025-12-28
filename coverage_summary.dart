// ignore_for_file: avoid_print
import 'dart:io';

void main() {
  final file = File('coverage/lcov.info');
  if (!file.existsSync()) {
    print('coverage/lcov.info not found');
    return;
  }

  final lines = file.readAsLinesSync();
  int totalLF = 0;
  int totalLH = 0;

  for (var line in lines) {
    if (line.startsWith('LF:')) {
      totalLF += int.parse(line.split(':')[1]);
    } else if (line.startsWith('LH:')) {
      totalLH += int.parse(line.split(':')[1]);
    }
  }

  if (totalLF == 0) {
    print('No lines found in lcov.info');
  } else {
    final percentage = (totalLH / totalLF) * 100;
    print('Total Coverage: ${percentage.toStringAsFixed(2)}% ($totalLH/$totalLF lines)');
  }
}
